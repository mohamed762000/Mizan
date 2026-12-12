import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/data/journal.dart';
import 'package:mizan/data/models.dart';
import 'package:mizan/data/repositories/accounts_repository.dart';
import 'package:mizan/data/repositories/planning_repository.dart';
import 'package:mizan/data/repositories/transactions_repository.dart';
import 'package:mizan/data/sync_stamp.dart';
import 'package:mizan_core/mizan_core.dart';

import 'helpers.dart';

const egp = Currencies.egp;
Money e(int m) => Money(m, egp);

/// Fake data only (PRD §32.13).
void main() {
  late MizanDatabase db;
  late TransactionsRepository txs;
  late PlanningRepository plan;
  late String cash;

  setUp(() async {
    db = memoryDatabase();
    final journal = Journal(db, SyncStamp(db, 'dev'), clock: () => DateTime.utc(2026, 6, 15));
    txs = TransactionsRepository(db, journal);
    plan = PlanningRepository(db, journal, txs);
    cash = (await AccountsRepository(db, journal).create(name: 'Cash', type: AccountType.cash, openingBalance: e(1000000))).id;
  });
  tearDown(() => db.close());

  Future<Money> cashBalance() async => e(1000000 + ((await txs.watchPostingTotals().first)[cash] ?? 0));
  Future<PeriodTotals> june() => txs.watchTotals(DateTime(2026, 6), DateTime(2026, 7), egp).first;

  group('bills (PRD §9, §29)', () {
    test('unpaid bill is not an expense; paying creates exactly one; paying twice is refused', () async {
      await plan.saveBill(name: 'Electricity', type: 'electricity', amount: e(45000), frequency: Frequency.monthly, nextDue: DateTime(2026, 6, 20));
      expect((await june()).expenses, e(0));

      final due = (await plan.watchDues().first).single;
      await plan.payBill(dueId: due.id, accountId: cash, baseCurrency: egp, at: DateTime(2026, 6, 18));
      expect((await june()).expenses, e(45000));
      expect(await cashBalance(), e(955000));
      await expectLater(
        plan.payBill(dueId: due.id, accountId: cash, baseCurrency: egp),
        throwsA(isA<PlanException>().having((x) => x.error, 'error', PlanError.alreadyPaid)),
      );
      expect((await june()).expenses, e(45000));

      // The next month is scheduled once.
      final dues = await plan.watchDues().first;
      expect(dues.map((d) => d.dueDate), [DateTime(2026, 6, 20), DateTime(2026, 7, 20)]);
    });

    test('a bill expense cannot be deleted from the transaction list; undo from the bill works', () async {
      await plan.saveBill(name: 'Internet', type: 'internet', amount: e(30000), frequency: Frequency.monthly, nextDue: DateTime(2026, 6, 5));
      final due = (await plan.watchDues().first).single;
      final txId = await plan.payBill(dueId: due.id, accountId: cash, baseCurrency: egp, at: DateTime(2026, 6, 5));
      await expectLater(txs.delete(txId), throwsA(isA<TxException>()));
      await plan.undoBillPayment(due.id);
      expect((await june()).expenses, e(0));
      expect((await plan.watchDues().first).first.status, 'due');
    });

    test('deleting a bill expense from the transaction undoes the payment', () async {
      await plan.saveBill(name: 'Water', type: 'water', amount: e(20000), frequency: Frequency.monthly, nextDue: DateTime(2026, 6, 7));
      final due = (await plan.watchDues().first).single;
      final txId = await plan.payBill(dueId: due.id, accountId: cash, baseCurrency: egp, at: DateTime(2026, 6, 7));
      expect(await plan.deleteLinkedTransaction(txId), isTrue);
      expect((await june()).expenses, e(0));
      expect((await plan.watchDues().first).first.status, 'due');
      expect(await plan.deleteLinkedTransaction('not-linked'), isFalse);
    });

    test('cancelling a bill keeps the paid expense', () async {
      final id = await plan.saveBill(name: 'Gym', type: 'digital', amount: e(50000), frequency: Frequency.monthly, nextDue: DateTime(2026, 6, 1));
      final due = (await plan.watchDues().first).single;
      await plan.payBill(dueId: due.id, accountId: cash, baseCurrency: egp, at: DateTime(2026, 6, 1));
      await plan.cancelBill(id);
      expect((await june()).expenses, e(50000));
      final statuses = (await plan.watchDues().first).map((d) => d.status).toList();
      expect(statuses, ['paid', 'cancelled']);
    });
  });

  group('debts (PRD §8, §29)', () {
    test('paying an installment reduces what is left and records one expense', () async {
      final id = await plan.createDebt(
        direction: DebtDirection.payable,
        counterparty: 'Appliance store',
        total: e(600000),
        installment: e(200000),
        firstDue: DateTime(2026, 6, 10),
      );
      var debt = (await plan.watchDebts().first).single;
      expect(debt.installments, hasLength(3));
      await plan.recordDebtPayment(debtId: id, amount: e(200000), accountId: cash, baseCurrency: egp, at: DateTime(2026, 6, 10));
      debt = (await plan.watchDebts().first).single;
      expect(debt.remaining, e(400000));
      expect(debt.installments.first.settled, isTrue);
      expect(debt.nextInstallment!.seq, 2);
      expect((await june()).expenses, e(200000));
      await expectLater(
        plan.recordDebtPayment(debtId: id, amount: e(400001), accountId: cash, baseCurrency: egp),
        throwsA(isA<PlanException>()),
      );
    });

    test('collecting a receivable is income; undo restores the remaining amount', () async {
      final id = await plan.createDebt(direction: DebtDirection.receivable, counterparty: 'Friend', total: e(50000));
      await plan.recordDebtPayment(debtId: id, amount: e(50000), accountId: cash, baseCurrency: egp, at: DateTime(2026, 6, 3));
      var debt = (await plan.watchDebts().first).single;
      expect(debt.closed, isTrue);
      expect((await june()).income, e(50000));
      await plan.undoDebtPayment(debt.payments.single.id);
      debt = (await plan.watchDebts().first).single;
      expect(debt.remaining, e(50000));
      expect(debt.closed, isFalse);
      expect((await june()).income, e(0));
    });
  });

  test('deleting a debt payment from the transaction puts the amount back on the debt', () async {
    final id = await plan.createDebt(direction: DebtDirection.payable, counterparty: 'Shop', total: e(90000));
    await plan.recordDebtPayment(debtId: id, amount: e(30000), accountId: cash, baseCurrency: egp, at: DateTime(2026, 6, 4));
    var debt = (await plan.watchDebts().first).single;
    final txId = debt.payments.single.transactionId!;
    expect(await plan.deleteLinkedTransaction(txId), isTrue);
    debt = (await plan.watchDebts().first).single;
    expect(debt.remaining, e(90000));
    expect(debt.payments, isEmpty);
    expect((await june()).expenses, e(0));
  });

  group('budgets', () {
    test('one budget per scope and category; zero removes it', () async {
      await plan.setBudget(scope: 'month', amount: e(500000));
      await plan.setBudget(scope: 'month', amount: e(600000));
      await plan.setBudget(scope: 'month', categoryId: 'sys.food', amount: e(150000));
      var budgets = await plan.watchBudgets().first;
      expect(budgets, hasLength(2));
      expect(budgets.firstWhere((b) => b.categoryId == null).amount, e(600000));
      await plan.setBudget(scope: 'month', categoryId: 'sys.food', amount: e(0));
      budgets = await plan.watchBudgets().first;
      expect(budgets, hasLength(1));
    });

    test('each alert threshold fires once per period', () async {
      await plan.setBudget(scope: 'month', amount: e(1000));
      final b = (await plan.watchBudgets().first).single;
      final start = DateTime(2026, 6);
      expect(await plan.takeNewAlerts(b.id, start, BudgetStatus(limit: e(1000), spent: e(850))), [50, 80]);
      expect(await plan.takeNewAlerts(b.id, start, BudgetStatus(limit: e(1000), spent: e(900))), isEmpty);
      expect(await plan.takeNewAlerts(b.id, start, BudgetStatus(limit: e(1000), spent: e(1000))), [100]);
      expect(await plan.takeNewAlerts(b.id, DateTime(2026, 7), BudgetStatus(limit: e(1000), spent: e(500))), [50]);
    });
  });

  group('goals (D5: earmarks)', () {
    test('deposits and withdrawals change progress, not account balances', () async {
      final id = await plan.saveGoal(name: 'Laptop', target: e(2000000), deadline: DateTime(2026, 12, 31));
      await plan.moveGoalMoney(id, e(500000));
      await plan.moveGoalMoney(id, e(-100000));
      final goal = (await plan.watchGoals().first).single;
      expect(goal.saved, e(400000));
      expect(goal.progress.percent, 20);
      expect(await cashBalance(), e(1000000));
    });
  });

  group('recurring (PRD §7, §30)', () {
    test('runs every due date once, even when run twice', () async {
      await plan.saveRecurrence(
        kind: TxKind.income,
        amount: e(800000),
        accountId: cash,
        categoryId: 'sys.salary',
        frequency: Frequency.monthly,
        startDate: DateTime(2026, 4, 25),
      );
      expect(await plan.runDueRecurrences(today: DateTime(2026, 6, 26), baseCurrency: egp), 3);
      expect(await plan.runDueRecurrences(today: DateTime(2026, 6, 26), baseCurrency: egp), 0);
      expect(await cashBalance(), e(1000000 + 3 * 800000));
      final r = (await plan.watchRecurrences().first).single;
      expect(r.nextDate, DateTime(2026, 7, 25));
    });

    test('paused items do not run; end date stops them', () async {
      final id = await plan.saveRecurrence(
        kind: TxKind.expense,
        amount: e(10000),
        accountId: cash,
        categoryId: 'sys.transport',
        frequency: Frequency.weekly,
        startDate: DateTime(2026, 6, 1),
        endDate: DateTime(2026, 6, 10),
      );
      await plan.setRecurrencePaused(id, true);
      expect(await plan.runDueRecurrences(today: DateTime(2026, 6, 30), baseCurrency: egp), 0);
      await plan.setRecurrencePaused(id, false);
      expect(await plan.runDueRecurrences(today: DateTime(2026, 6, 30), baseCurrency: egp), 2);
    });
  });

  group('period close (PRD §20)', () {
    test('closing keeps a summary and blocks changes; reopening allows them', () async {
      await txs.save(
        TxInput(
          kind: TxKind.expense,
          amount: e(12000),
          occurredAt: DateTime(2026, 5, 10),
          legs: [(accountId: cash, share: e(12000), accountAmount: null)],
          splits: [(categoryId: 'sys.food', amount: e(12000))],
        ),
        baseCurrency: egp,
      );
      final may = FinancialPeriod.containing(DateTime(2026, 5, 10), 1);
      await plan.closePeriod(may, egp);
      final closed = (await plan.watchCloses().first).single;
      expect(closed.summary['expenses_minor'], 12000);
      final late = TxInput(
        kind: TxKind.expense,
        amount: e(500),
        occurredAt: DateTime(2026, 5, 20),
        legs: [(accountId: cash, share: e(500), accountAmount: null)],
        splits: [(categoryId: 'sys.food', amount: e(500))],
      );
      await expectLater(txs.save(late, baseCurrency: egp), throwsA(isA<TxException>()));
      await plan.reopenPeriod(closed.id);
      await txs.save(late, baseCurrency: egp);
    });
  });
}
