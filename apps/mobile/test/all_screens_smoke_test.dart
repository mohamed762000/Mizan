import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan/data/repositories/planning_repository.dart';
import 'package:mizan_core/mizan_core.dart';

import 'helpers.dart';
import 'tx_flow_test.dart' show readyServices;

/// Opens every screen reachable from the five tabs, the (+) menu and the
/// home bar, then comes back. Any exception or layout overflow while a
/// screen is built fails the test.
void main() {
  const timeout = Timeout(Duration(minutes: 4));

  Future<void> wait(WidgetTester tester) =>
      settle(tester, () => Future<void>.delayed(const Duration(milliseconds: 300)));

  Future<void> tab(WidgetTester tester, String name) async {
    await tester.tap(find.text(name).last);
    await wait(tester);
  }

  /// Taps [entry] in the tab's list, checks a page with a back button
  /// opened, then goes back.
  Future<void> openAndBack(WidgetTester tester, String label) async {
    final entry = find.widgetWithText(ListTile, label);
    await tester.scrollUntilVisible(
      entry,
      200,
      scrollable: find.descendant(of: find.byType(ListView).first, matching: find.byType(Scrollable)).first,
    );
    await tester.ensureVisible(entry);
    await tester.pumpAndSettle();
    await tester.tap(entry);
    await wait(tester);
    expect(find.byType(BackButton), findsWidgets, reason: 'opened $label');
    await tester.pageBack();
    await wait(tester);
  }

  testWidgets('every screen opens without errors', (tester) async {
    final services = await readyServices();
    // One payable debt (opens the payment sheet); no receivable (goes to
    // the Debts tab and says so).
    await tester.runAsync(() => services.planning.createDebt(
          direction: DebtDirection.payable,
          counterparty: 'Shop',
          total: const Money(50000, Currencies.egp),
        ));
    await pumpApp(tester, services);

    // Home and its bar.
    expect(find.byKey(const ValueKey('brand-title')), findsOneWidget);
    for (final key in ['open-search', 'open-notifications']) {
      await tester.tap(find.byKey(ValueKey(key)));
      await wait(tester);
      expect(find.byType(BackButton), findsWidgets, reason: key);
      await tester.pageBack();
      await wait(tester);
    }
    await tester.tap(find.byKey(const ValueKey('customize-dashboard')));
    await wait(tester);
    expect(find.text('Customize'), findsWidgets);
    expect(find.byKey(const ValueKey('quick-add')).hitTestable(), findsNothing, reason: 'sheet covers the (+)');
    await tester.tapAt(const Offset(200, 20));
    await wait(tester);
    await tester.tap(find.byKey(const ValueKey('toggle-balances')));
    await wait(tester);
    await tester.tap(find.byKey(const ValueKey('toggle-balances')));
    await wait(tester);

    // Every (+) action.
    for (final action in ['Quick entry', 'Expense', 'Income', 'Transfer', 'Pay installment', 'Collect debt']) {
      await tester.tap(find.byKey(const ValueKey('quick-add')));
      await wait(tester);
      await tester.tap(find.text(action).last);
      await wait(tester);
      switch (action) {
        case 'Quick entry' || 'Pay installment':
          // A sheet, not a page.
          expect(find.byKey(const ValueKey('quick-add')).hitTestable(), findsNothing, reason: action);
          await tester.tapAt(const Offset(200, 20));
        case 'Collect debt':
          expect(find.text('Debts').last, findsOneWidget);
          await tab(tester, 'Home');
        default:
          await tester.pageBack();
      }
      await wait(tester);
      expect(find.byKey(const ValueKey('quick-add')), findsOneWidget, reason: 'back from $action');
    }

    await tab(tester, 'Transactions');
    expect(find.byKey(const ValueKey('quick-add')), findsOneWidget);
    await tab(tester, 'Debts');
    expect(find.byKey(const ValueKey('quick-add')), findsNothing);

    await tab(tester, 'Budgets');
    expect(find.byKey(const ValueKey('quick-add')), findsNothing);
    for (final item in ['goals', 'emergency', 'can-buy', 'bills', 'recurring']) {
      final tile = find.byKey(ValueKey('tool-/budgets/$item'));
      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();
      await tester.tap(tile);
      await wait(tester);
      expect(find.byType(BackButton), findsWidgets, reason: 'opened $item');
      await tester.pageBack();
      await wait(tester);
    }

    await tab(tester, 'More');
    expect(find.byKey(const ValueKey('quick-add')), findsNothing);
    for (final item in [
      'Accounts & wallets',
      'Categories',
      'Reports',
      'Import',
      'Financial advisor',
      'Settings',
      'Trash',
      'Help center',
      'Backup',
      'Devices',
      'About',
    ]) {
      await openAndBack(tester, item);
    }

    // Removed features stay removed.
    for (final gone in ['Zakat', 'Reconcile', 'Exchange rates', 'Activity log', 'Search', 'Close period']) {
      expect(find.widgetWithText(ListTile, gone), findsNothing, reason: gone);
    }
    await disposeApp(tester, services);
  }, timeout: timeout);

  testWidgets('every page fits a small phone in Arabic', (tester) async {
    final services = await readyServices();
    await tester.runAsync(() => services.settings.write('app.language', 'ar'));
    await pumpApp(tester, services, size: const Size(320, 640));
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
    for (final path in [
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
    ]) {
      router.go(path);
      await wait(tester);
      expect(tester.takeException(), isNull, reason: path);
    }
    await disposeApp(tester, services);
  }, timeout: timeout);
}
