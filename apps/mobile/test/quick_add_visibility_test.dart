import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/features/shell/app_shell.dart';

void main() {
  test('the (+) button shows on Home and Transactions only', () {
    for (final path in ['/home', '/transactions']) {
      expect(AppShell.showsQuickAdd(path), isTrue, reason: path);
    }
    for (final path in [
      '/debts',
      '/debts/abc',
      '/more',
      '/budgets',
      '/budgets/goals',
      '/budgets/bills',
      '/budgets/recurring',
      '/more/accounts',
      '/more/accounts/abc',
      '/more/categories',
      '/more/reports',
      '/more/import',
      '/more/settings',
      '/more/trash',
      '/more/advisor',
      '/more/backup',
      '/more/devices',
      '/more/help',
      '/more/about',
      '/budgets/emergency',
      '/budgets/can-buy',
    ]) {
      expect(AppShell.showsQuickAdd(path), isFalse, reason: path);
    }
  });

  test('the ad banner shows on Home and Reports only, never on forms', () {
    for (final path in ['/home', '/more/reports']) {
      expect(AppShell.showsAd(path), isTrue, reason: path);
    }
    for (final path in ['/transactions', '/tx/new/expense', '/budgets', '/debts', '/more', '/more/settings', '/budgets/bills']) {
      expect(AppShell.showsAd(path), isFalse, reason: path);
    }
  });
}
