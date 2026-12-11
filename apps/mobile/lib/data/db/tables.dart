import 'package:drift/drift.dart';

/// Columns every synced record carries (Phase 0 §5.1), so sync can be added
/// in Phase 6 without migrating user data.
mixin SyncedRecord on Table {
  /// UUIDv7 created on the device.
  TextColumn get id => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  /// Hybrid logical clock of the last change.
  TextColumn get hlc => text()();
  TextColumn get deviceId => text()();

  /// Soft delete: set when moved to the trash.
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Cash, bank accounts, wallets and cards (PRD §5).
@DataClassName('AccountRow')
class Accounts extends Table with SyncedRecord {
  TextColumn get name => text().withLength(min: 1, max: 60)();

  /// One of `AccountType` names.
  TextColumn get type => text()();
  TextColumn get currency => text().withLength(min: 3, max: 3)();

  /// Opening balance in minor units (never floating point).
  IntColumn get openingBalanceMinor => integer().withDefault(const Constant(0))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

/// Device-local preferences (language, theme, lock...). Not synced.
@DataClassName('SettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Order and visibility of dashboard cards (PRD §4). Not synced.
@DataClassName('DashboardCardRow')
class DashboardCards extends Table {
  TextColumn get cardId => text()();
  IntColumn get position => integer()();
  BoolColumn get visible => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {cardId};
}

/// Outbox of local changes waiting to be encrypted and uploaded (Phase 6).
/// Written in the same transaction as the change itself.
@DataClassName('OutboxRow')
class SyncOutbox extends Table {
  TextColumn get opId => text()();
  TextColumn get entity => text()();
  TextColumn get entityId => text()();
  TextColumn get hlc => text()();

  /// JSON snapshot of the record after the change.
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get sentAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {opId};
}

// ---------------------------------------------------------------------------
// Phase 2 – financial engine (schema v2)
// ---------------------------------------------------------------------------

/// Income and expense categories with optional sub-categories (PRD §6).
@DataClassName('CategoryRow')
class Categories extends Table with SyncedRecord {
  /// `expense` or `income`.
  TextColumn get kind => text()();
  TextColumn get parentId => text().nullable()();
  TextColumn get nameAr => text().withLength(min: 1, max: 60)();
  TextColumn get nameEn => text().withLength(min: 1, max: 60)();

  /// Stable key of a built-in category (null for user categories).
  TextColumn get systemKey => text().nullable()();
  TextColumn get icon => text().withDefault(const Constant('category'))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

/// One financial event: expense, income, transfer, refund or adjustment.
/// Its effect on accounts lives in [Postings]; its categories in [Splits].
@DataClassName('TxRow')
class Transactions extends Table with SyncedRecord {
  TextColumn get kind => text()();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get currency => text().withLength(min: 3, max: 3)();

  /// Total in [currency] minor units (signed only for adjustments).
  IntColumn get amountMinor => integer()();
  TextColumn get baseCurrency => text().withLength(min: 3, max: 3)();

  /// Absolute value in the base currency at the saved rate. Never recomputed.
  IntColumn get baseAmountMinor => integer()();

  /// Rate to the base currency as a decimal string, its source and date.
  TextColumn get rate => text().nullable()();
  TextColumn get rateSource => text().nullable()();
  DateTimeColumn get rateAsOf => dateTime().nullable()();
  TextColumn get description => text().nullable()();
  TextColumn get note => text().nullable()();

  /// `essential`, `important` or `luxury` (expenses only).
  TextColumn get necessity => text().nullable()();

  /// Expense a refund or tip belongs to.
  TextColumn get parentId => text().nullable()();

  /// `tip` for a tip linked to [parentId]; `bill`, `installment`,
  /// `recurring` or `goal` when created by those features.
  TextColumn get origin => text().nullable()();
}

/// Effect of a transaction on one account (PRD §26.3). The single source of
/// truth for balances: balance = opening + sum(delta) of live transactions.
@DataClassName('PostingRow')
class Postings extends Table {
  TextColumn get id => text()();
  TextColumn get transactionId => text().references(Transactions, #id, onDelete: KeyAction.cascade)();
  TextColumn get accountId => text().references(Accounts, #id)();

  /// Part of the transaction amount, in the transaction currency.
  IntColumn get shareMinor => integer()();

  /// Signed balance change in the account currency.
  IntColumn get deltaMinor => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Category lines of a transaction. They always add up to its amount.
@DataClassName('SplitRow')
class Splits extends Table {
  TextColumn get id => text()();
  TextColumn get transactionId => text().references(Transactions, #id, onDelete: KeyAction.cascade)();
  TextColumn get categoryId => text().references(Categories, #id)();
  IntColumn get amountMinor => integer()();
  IntColumn get baseMinor => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Exchange rates entered by the user or fetched online (PRD §13).
@DataClassName('RateRow')
class ExchangeRates extends Table with SyncedRecord {
  TextColumn get fromCurrency => text()();
  TextColumn get toCurrency => text()();
  TextColumn get rate => text()();
  TextColumn get source => text()();
  DateTimeColumn get asOf => dateTime()();
}

/// Who changed what and when, with old and new values (PRD §20).
@DataClassName('ActivityRow')
class ActivityLog extends Table {
  TextColumn get id => text()();
  DateTimeColumn get at => dateTime()();

  /// create, update, delete, restore, purge, adjust, pay, close, reopen...
  TextColumn get action => text()();
  TextColumn get entity => text()();
  TextColumn get entityId => text()();
  TextColumn get before => text().nullable()();
  TextColumn get after => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// ---------------------------------------------------------------------------
// Phase 3 – planning and commitments (schema v2)
// ---------------------------------------------------------------------------

/// The monthly plan: an overall budget (categoryId null) and per-category
/// budgets, plus daily and weekly spending limits (PRD §10).
@DataClassName('BudgetRow')
class Budgets extends Table with SyncedRecord {
  /// `month`, `day` or `week`.
  TextColumn get scope => text()();
  TextColumn get categoryId => text().nullable()();
  IntColumn get amountMinor => integer()();
  TextColumn get currency => text()();
}

/// Budget alerts already shown, so each threshold fires once per period.
@DataClassName('BudgetAlertRow')
class BudgetAlerts extends Table {
  TextColumn get budgetId => text()();
  DateTimeColumn get periodStart => dateTime()();
  IntColumn get threshold => integer()();

  @override
  Set<Column> get primaryKey => {budgetId, periodStart, threshold};
}

/// Savings goals and the emergency fund (D5: money earmarked inside
/// existing accounts, not separate accounts).
@DataClassName('GoalRow')
class Goals extends Table with SyncedRecord {
  TextColumn get name => text().withLength(min: 1, max: 60)();
  IntColumn get targetMinor => integer()();
  TextColumn get currency => text()();
  DateTimeColumn get deadline => dateTime().nullable()();
  BoolColumn get isEmergencyFund => boolean().withDefault(const Constant(false))();

  /// 3, 6 or 12 months of essential spending, when the target is automatic.
  IntColumn get emergencyMonths => integer().nullable()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}

/// Deposits (+) and withdrawals (−) earmarked for a goal.
@DataClassName('GoalMoveRow')
class GoalMoves extends Table with SyncedRecord {
  TextColumn get goalId => text().references(Goals, #id)();
  IntColumn get amountMinor => integer()();
  DateTimeColumn get at => dateTime()();
  TextColumn get note => text().nullable()();
}

/// Money I owe (`payable`) or money owed to me (`receivable`) (PRD §8).
@DataClassName('DebtRow')
class Debts extends Table with SyncedRecord {
  TextColumn get direction => text()();
  TextColumn get counterparty => text().withLength(min: 1, max: 80)();
  IntColumn get totalMinor => integer()();
  TextColumn get currency => text()();
  TextColumn get note => text().nullable()();
  BoolColumn get closed => boolean().withDefault(const Constant(false))();
}

/// Scheduled payments of a debt. A debt without installments has one.
@DataClassName('InstallmentRow')
class Installments extends Table with SyncedRecord {
  TextColumn get debtId => text().references(Debts, #id)();
  IntColumn get seq => integer()();
  DateTimeColumn get dueDate => dateTime().nullable()();
  IntColumn get amountMinor => integer()();
}

/// Payments made or collected against a debt, each with its transaction.
@DataClassName('DebtPaymentRow')
class DebtPayments extends Table with SyncedRecord {
  TextColumn get debtId => text().references(Debts, #id)();
  TextColumn get installmentId => text().nullable()();
  IntColumn get amountMinor => integer()();
  DateTimeColumn get paidAt => dateTime()();
  TextColumn get transactionId => text().nullable()();
}

/// Bills and subscriptions (PRD §9).
@DataClassName('BillRow')
class Bills extends Table with SyncedRecord {
  TextColumn get name => text().withLength(min: 1, max: 60)();

  /// electricity, water, gas, internet, mobile, rent, digital, annual, other.
  TextColumn get type => text()();
  IntColumn get amountMinor => integer()();
  TextColumn get currency => text()();

  /// `monthly`, `quarterly`, `yearly` or `once`.
  TextColumn get frequency => text()();
  DateTimeColumn get nextDue => dateTime()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get accountId => text().nullable()();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
}

/// One due date of a bill. Unique per (bill, due date); paid at most once.
@DataClassName('BillDueRow')
class BillDues extends Table with SyncedRecord {
  TextColumn get billId => text().references(Bills, #id)();
  DateTimeColumn get dueDate => dateTime()();
  IntColumn get amountMinor => integer()();

  /// `due`, `paid` or `cancelled`.
  TextColumn get status => text()();
  DateTimeColumn get paidAt => dateTime().nullable()();
  TextColumn get transactionId => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {billId, dueDate},
      ];
}

/// Recurring income and expenses (PRD §7).
@DataClassName('RecurrenceRow')
class Recurrences extends Table with SyncedRecord {
  /// `expense` or `income`.
  TextColumn get kind => text()();
  IntColumn get amountMinor => integer()();
  TextColumn get currency => text()();
  TextColumn get accountId => text()();
  TextColumn get categoryId => text()();
  TextColumn get description => text().nullable()();

  /// daily, weekly, monthly, quarterly, semiannual, yearly, custom.
  TextColumn get frequency => text()();
  IntColumn get customDays => integer().nullable()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime().nullable()();
  DateTimeColumn get nextDate => dateTime()();
  BoolColumn get paused => boolean().withDefault(const Constant(false))();
  IntColumn get remindDaysBefore => integer().withDefault(const Constant(1))();
}

/// Occurrences already created, so the same date never runs twice.
@DataClassName('RecurrenceRunRow')
class RecurrenceRuns extends Table {
  TextColumn get recurrenceId => text()();
  DateTimeColumn get dueDate => dateTime()();
  TextColumn get transactionId => text()();

  @override
  Set<Column> get primaryKey => {recurrenceId, dueDate};
}

/// Closed financial months with their final summary (PRD §20).
@DataClassName('PeriodCloseRow')
class PeriodCloses extends Table with SyncedRecord {
  DateTimeColumn get periodStart => dateTime()();
  DateTimeColumn get periodEnd => dateTime()();

  /// JSON summary (income, expenses, net, per category) kept forever.
  TextColumn get summary => text()();
  DateTimeColumn get reopenedAt => dateTime().nullable()();
}
