import 'package:drift/drift.dart';

import 'seed.dart';
import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(tables: [
  Accounts,
  AppSettings,
  DashboardCards,
  SyncOutbox,
  Categories,
  Transactions,
  Postings,
  Splits,
  ExchangeRates,
  Budgets,
  BudgetAlerts,
  Goals,
  GoalMoves,
  Debts,
  Installments,
  DebtPayments,
  Bills,
  BillDues,
  Recurrences,
  RecurrenceRuns,
])
class MizanDatabase extends _$MizanDatabase {
  MizanDatabase(super.e);

  @override
  int get schemaVersion => 4;

  /// Tables added in schema v2 (financial engine + planning).
  List<TableInfo<Table, Object?>> get _v2Tables => [
        categories,
        transactions,
        postings,
        splits,
        exchangeRates,
        budgets,
        budgetAlerts,
        goals,
        goalMoves,
        debts,
        installments,
        debtPayments,
        bills,
        billDues,
        recurrences,
        recurrenceRuns,
      ];

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await customStatement(
            'CREATE INDEX idx_accounts_active ON accounts (archived, deleted_at, sort_order)',
          );
          await customStatement(
            'CREATE INDEX idx_outbox_pending ON sync_outbox (sent_at, created_at)',
          );
          await _createV2Indexes();
          await seedDefaultCategories();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            for (final table in _v2Tables) {
              await m.createTable(table);
            }
            await _createV2Indexes();
            await seedDefaultCategories();
          }
          if (from < 3) {
            // The activity log was removed (ADR 0004); its rows held old and
            // new values, so they are deleted, not kept.
            await customStatement('DROP TABLE IF EXISTS activity_log');
          }
          if (from < 4) {
            // Period closing was removed (ADR 0007): every month is open again.
            await customStatement('DROP TABLE IF EXISTS period_closes');
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> _createV2Indexes() async {
    const statements = [
      'CREATE INDEX idx_tx_date ON transactions (deleted_at, occurred_at)',
      'CREATE INDEX idx_tx_parent ON transactions (parent_id)',
      'CREATE INDEX idx_postings_account ON postings (account_id)',
      'CREATE INDEX idx_postings_tx ON postings (transaction_id)',
      'CREATE INDEX idx_splits_tx ON splits (transaction_id)',
      'CREATE INDEX idx_splits_category ON splits (category_id)',
      'CREATE INDEX idx_installments_debt ON installments (debt_id, seq)',
      'CREATE INDEX idx_bill_dues_date ON bill_dues (status, due_date)',
      'CREATE UNIQUE INDEX idx_bill_dues_tx ON bill_dues (transaction_id) WHERE transaction_id IS NOT NULL',
      'CREATE UNIQUE INDEX idx_debt_payments_tx ON debt_payments (transaction_id) WHERE transaction_id IS NOT NULL',
    ];
    for (final s in statements) {
      await customStatement(s);
    }
  }

  /// Inserts the built-in categories that are missing. Safe to run twice.
  Future<void> seedDefaultCategories() async {
    final epoch = DateTime.utc(2026);
    var order = 0;
    for (final c in seedCategories) {
      await into(categories).insert(
        CategoriesCompanion.insert(
          id: c.id,
          createdAt: epoch,
          updatedAt: epoch,
          hlc: '000000000000000-0000-system',
          deviceId: 'system',
          kind: c.kind,
          parentId: Value(c.parent == null ? null : seedId(c.parent!)),
          nameAr: c.ar,
          nameEn: c.en,
          systemKey: Value(c.key),
          icon: Value(c.icon),
          sortOrder: Value(order++),
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }
  }
}
