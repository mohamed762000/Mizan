import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/features/shell/app_shell.dart';

void main() {
  test('the (+) button shows on the main tabs and the More list only', () {
    for (final path in ['/home', '/transactions', '/budgets', '/budgets/goals', '/debts', '/more']) {
      expect(AppShell.showsQuickAdd(path), isTrue, reason: path);
    }
    for (final path in [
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
      '/budgets/close',
      '/budgets/can-buy',
    ]) {
      expect(AppShell.showsQuickAdd(path), isFalse, reason: path);
    }
  });
}
