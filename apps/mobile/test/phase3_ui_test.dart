import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan/app/planning_providers.dart';
import 'package:mizan/app/reminders.dart';
import 'package:mizan/data/repositories/planning_repository.dart';
import 'package:mizan_core/mizan_core.dart';

import 'helpers.dart';
import 'tx_flow_test.dart' show readyServices;

const egp = Currencies.egp;
Money m(int minor) => Money(minor, egp);

final texts = ReminderTexts(
  title: 'Reminder',
  billDue: (n, d) => 'bill $n $d',
  installmentDue: (n, d) => 'inst $n $d',
  recurring: (n, d) => 'rec $n $d',
  formatDate: (d) => '${d.year}-${d.month}-${d.day}',
);

void main() {
  const timeout = Timeout(Duration(seconds: 90));

  group('reminders (PRD §7, §8, §9)', () {
    final now = DateTime(2026, 3, 1, 9);
    final bill = Bill(
      id: 'b1',
      name: 'Power',
      type: 'electricity',
      amount: m(30000),
      frequency: Frequency.monthly,
      nextDue: DateTime(2026, 3, 10),
      active: true,
    );
    final due = BillDue(id: 'd1', billId: 'b1', dueDate: DateTime(2026, 3, 10), amount: m(30000), status: 'due');

    test('bills remind the day before and on the day, without amounts', () {
      final r = buildReminders(now: now, bills: [bill], dues: [due], debts: const [], recurrences: const [], texts: texts);
      expect(r.map((x) => x.at), [DateTime(2026, 3, 9, 10), DateTime(2026, 3, 10, 10)]);
      expect(r.every((x) => !x.body.contains('300')), isTrue);
    });

    test('paid bills, stopped bills and past times are skipped', () {
      final paid = BillDue(id: 'd2', billId: 'b1', dueDate: DateTime(2026, 3, 10), amount: m(1), status: 'paid');
      final old = BillDue(id: 'd3', billId: 'b1', dueDate: DateTime(2026, 2, 1), amount: m(1), status: 'due');
      final r = buildReminders(now: now, bills: [bill], dues: [paid, old], debts: const [], recurrences: const [], texts: texts);
      expect(r, isEmpty);
    });

    test('installments remind 7, 3 and 1 days before and on the day', () {
      final debt = Debt(
        id: 'x',
        direction: DebtDirection.payable,
        counterparty: 'Bank',
        total: m(100000),
        closed: false,
        payments: const [],
        installments: [Installment(id: 'i1', seq: 1, amount: m(100000), paid: m(0), dueDate: DateTime(2026, 3, 20))],
      );
      final r = buildReminders(now: now, bills: const [], dues: const [], debts: [debt], recurrences: const [], texts: texts);
      expect(r.map((x) => x.at.day), [13, 17, 19, 20]);
    });

    test('keeps only the nearest ones', () {
      final dues = [
        for (var i = 0; i < 50; i++)
          BillDue(id: 'd$i', billId: 'b1', dueDate: DateTime(2026, 3, 10 + i), amount: m(1), status: 'due'),
      ];
      final r = buildReminders(now: now, bills: [bill], dues: dues, debts: const [], recurrences: const [], texts: texts, max: 10);
      expect(r, hasLength(10));
      expect(r.first.at, DateTime(2026, 3, 9, 10));
    });
  });

  group('commitments (PRD §10)', () {
    test('counts bills, payable installments and recurring expenses once each', () {
      final from = DateTime(2026, 3, 1);
      final items = commitmentsUntil(
        from: from,
        until: DateTime(2026, 3, 31),
        base: egp,
        dues: [BillDue(id: 'd', billId: 'b', dueDate: DateTime(2026, 3, 5), amount: m(1000), status: 'due')],
        debts: [
          Debt(
            id: 'p',
            direction: DebtDirection.payable,
            counterparty: 'A',
            total: m(5000),
            closed: false,
            payments: const [],
            installments: [Installment(id: 'i', seq: 1, amount: m(5000), paid: m(2000), dueDate: DateTime(2026, 3, 15))],
          ),
          Debt(
            id: 'r',
            direction: DebtDirection.receivable,
            counterparty: 'B',
            total: m(7000),
            closed: false,
            payments: const [],
            installments: [Installment(id: 'j', seq: 1, amount: m(7000), paid: m(0), dueDate: DateTime(2026, 3, 15))],
          ),
        ],
        recurrences: [
          Recurrence(
            id: 'w',
            kind: TxKind.expense,
            amount: m(100),
            accountId: 'a',
            categoryId: 'c',
            frequency: Frequency.weekly,
            startDate: DateTime(2026, 3, 1),
            nextDate: DateTime(2026, 3, 1),
            paused: false,
            remindDaysBefore: 1,
          ),
        ],
      );
      final total = Money.sum(items.map((c) => c.amount), egp);
      // 1000 bill + 3000 left on the installment + 5 weekly × 100.
      expect(total, m(4500));
      expect(items.map((c) => c.key).toSet(), hasLength(items.length));
    });
  });

  testWidgets('set a monthly budget from the budgets tab', (tester) async {
    final services = await readyServices();
    await pumpApp(tester, services);
    await tester.tap(find.text('Budgets').last);
    await tester.pumpAndSettle();
    expect(find.text('No monthly budget yet.'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('set-monthly-budget')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('budget-amount')), '5000');
    await tester.tap(find.byKey(const ValueKey('budget-save')));
    await settle(tester, () => Future<void>.delayed(const Duration(milliseconds: 200)));
    expect(find.text('Remaining: EGP 5,000.00'), findsOneWidget);
    final rows = await tester.runAsync(() => services.db.select(services.db.budgets).get());
    expect(rows!.single.amountMinor, 500000);
    await disposeApp(tester, services);
  }, timeout: timeout);

  testWidgets('no quick-add (+) on emergency fund, close period and can-I-buy', (tester) async {
    final services = await readyServices();
    await pumpApp(tester, services);
    await tester.tap(find.text('Budgets').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('quick-add')), findsOneWidget);
    for (final item in ['Emergency fund', 'Close period', 'Can I buy it?']) {
      final entry = find.widgetWithText(ListTile, item);
      await tester.scrollUntilVisible(
        entry,
        200,
        scrollable: find.descendant(of: find.byType(ListView).first, matching: find.byType(Scrollable)).first,
      );
      // Bring the row away from the bottom edge, where the (+) button floats.
      await tester.drag(find.byType(ListView).first, const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(find.byType(BackButton), findsOneWidget, reason: 'opened $item');
      expect(find.byKey(const ValueKey('quick-add')), findsNothing, reason: item);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('quick-add')), findsOneWidget, reason: 'back from $item');
    }
    await disposeApp(tester, services);
  }, timeout: timeout);

  testWidgets('add a debt and pay it from the debts tab', (tester) async {
    final services = await readyServices();
    await pumpApp(tester, services);
    await tester.tap(find.text('Debts').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('debt-add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('debt-who')), 'Ali');
    await tester.enterText(find.byKey(const ValueKey('debt-total')), '300');
    await tester.ensureVisible(find.byKey(const ValueKey('debt-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('debt-save')));
    await settle(tester, () => Future<void>.delayed(const Duration(milliseconds: 200)));
    expect(find.text('Ali'), findsOneWidget);

    await tester.tap(find.text('Ali'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('debt-pay')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cash · EGP').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('debt-pay-save')));
    await settle(tester, () => Future<void>.delayed(const Duration(milliseconds: 300)));
    expect(find.text('Remaining: EGP 0.00'), findsOneWidget);

    final txs = await tester.runAsync(() => services.db.select(services.db.transactions).get());
    expect(txs!.single.amountMinor, 30000);
    expect(txs.single.kind, 'expense');
    await disposeApp(tester, services);
  }, timeout: timeout);
}
