import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan/app/planning_providers.dart' show today;
import 'package:mizan/app/services.dart';
import 'package:mizan/data/models.dart';
import 'package:mizan/data/repositories/planning_repository.dart';
import 'package:mizan_core/mizan_core.dart';

import 'helpers.dart';

/// Every page, filled with fake data, on the screen sizes people use:
/// small to large phones, a phone held sideways, tablets both ways, and
/// the system's larger text sizes. Any layout error (text running off the
/// screen, a row too wide, ...) fails the test and names the page.
typedef _Ids = ({String tx, String bill, String debt, String account});

Future<(AppServices, _Ids)> _sample(String lang) async {
  final db = memoryDatabase();
  final base = await testServices(db: db);
  await base.settings.write('app.onboarding_done', 'true');
  await base.settings.write('app.language', lang);
  await base.accounts.create(name: 'Cash', type: AccountType.cash, openingBalance: const Money(100000, Currencies.egp));
  final s = await testServices(db: db);

      Money e(int minor) => Money(minor, Currencies.egp);
      final account = (await s.db.select(s.db.accounts).get()).first;
      final food = (await s.categories.all()).firstWhere((c) => c.systemKey == 'food');
      final txId = await s.transactions.save(
        TxInput(
          kind: TxKind.expense,
          amount: e(12345),
          occurredAt: DateTime.now(),
          legs: [(accountId: account.id, share: e(12345), accountAmount: null)],
          splits: [(categoryId: food.id, amount: e(12345))],
          description: 'Groceries for the whole family this week',
        ),
        baseCurrency: Currencies.egp,
      );
      final p = s.planning;
      await p.setBudget(scope: 'month', amount: e(800000));
      await p.setBudget(scope: 'day', amount: e(30000));
      await p.setBudget(scope: 'month', categoryId: food.id, amount: e(200000));
      final billId = await p.saveBill(
        name: 'Home internet subscription',
        type: 'internet',
        amount: e(109900),
        frequency: Frequency.monthly,
        nextDue: today(),
      );
      final goalId = await p.saveGoal(name: 'New laptop for work', target: e(3000000), deadline: DateTime(2027, 6, 1));
      await p.moveGoalMoney(goalId, e(50000));
      await p.saveGoal(name: 'Emergency', target: e(6000000), isEmergencyFund: true, emergencyMonths: 6);
      await p.saveRecurrence(
        kind: TxKind.expense,
        amount: e(25000),
        accountId: account.id,
        categoryId: food.id,
        frequency: Frequency.weekly,
        startDate: today(),
        description: 'Weekly market',
      );
      final debtId = await p.createDebt(
        direction: DebtDirection.payable,
        counterparty: 'A friend with a long name',
        total: e(150000),
      );
  return (s, (tx: txId, bill: billId, debt: debtId, account: account.id));
      
}

List<String> _paths(_Ids ids) => [

      '/home',
      '/transactions',
      '/budgets',
      '/debts',
      '/more',
      '/search',
      '/notifications',
      '/tx/new/expense',
      '/tx/new/income',
      '/tx/new/transfer',
      '/budgets/goals',
      '/budgets/emergency',
      '/budgets/can-buy',
      '/budgets/bills',
      '/budgets/recurring',
      '/more/accounts',
      '/more/categories',
      '/more/reports',
      '/more/import',
      '/more/advisor',
      '/more/settings',
      '/more/trash',
      '/more/help',
      '/more/backup',
      '/more/devices',
      '/more/about',
      '/tx/${ids.tx}',
      '/tx/${ids.tx}/edit',
      '/budgets/bills/${ids.bill}',
      '/debts/${ids.debt}',
      '/more/accounts/${ids.account}',
    ];

void main() {
  const cases = [
    // (language, width, height, text scale)
    ('ar', 320.0, 640.0, 1.0), // small phone
    ('ar', 390.0, 844.0, 1.0), // common phone
    ('ar', 430.0, 932.0, 1.0), // large phone
    ('ar', 844.0, 390.0, 1.0), // phone held sideways
    ('ar', 768.0, 1024.0, 1.0), // tablet
    ('ar', 1194.0, 834.0, 1.0), // tablet held sideways
    ('ar', 360.0, 760.0, 1.5), // larger system text
    ('ar', 390.0, 844.0, 2.0), // largest system text
    ('en', 320.0, 640.0, 1.0),
    ('en', 1194.0, 834.0, 1.0),
    ('en', 390.0, 844.0, 2.0),
  ];
  for (final (lang, w, h, scale) in cases) {
    testWidgets('every page fits: $lang ${w.toInt()}x${h.toInt()} text x$scale', (tester) async {
      final (services, ids) = (await tester.runAsync(() => _sample(lang)))!;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester, services, size: Size(w, h));
      final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
      final failures = <String>[];
      for (final path in _paths(ids)) {
        router.go(path);
        await settle(tester, () => Future<void>.delayed(const Duration(milliseconds: 300)));
        final error = tester.takeException();
        if (error != null) failures.add('$path: ${error.toString().split('\n').first}');
      }
      // Forms and menus that open over a page.
      for (final (path, key) in [
        ('/home', 'quick-add'),
        ('/budgets', 'set-monthly-budget'),
        ('/budgets', 'add-category-budget'),
        ('/budgets/goals', 'goal-add'),
        ('/budgets/bills', 'bill-add'),
        ('/budgets/recurring', 'recurring-add'),
        ('/debts', 'debt-add'),
        ('/more/accounts', 'account-add-top'),
        ('/more/categories', 'category-add'),
      ]) {
        router.go(path);
        await settle(tester, () => Future<void>.delayed(const Duration(milliseconds: 300)));
        final button = find.byKey(ValueKey(key));
        if (button.evaluate().isEmpty) {
          // Lists build only what is on screen: scroll to it.
          await tester.scrollUntilVisible(button, 200, scrollable: find.byType(Scrollable).first, maxScrolls: 30);
        }
        await tester.ensureVisible(button.first);
        await tester.pumpAndSettle();
        await tester.tap(button.first);
        await settle(tester, () => Future<void>.delayed(const Duration(milliseconds: 300)));
        final error = tester.takeException();
        if (error != null) failures.add('$path $key: ${error.toString().split('\n').first}');
        // Close whatever opened.
        final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
        nav.maybePop();
        await settle(tester, () => Future<void>.delayed(const Duration(milliseconds: 300)));
        tester.takeException();
      }
      await disposeApp(tester, services);
      expect(failures, isEmpty);
    }, timeout: const Timeout(Duration(minutes: 3)));
  }
}
