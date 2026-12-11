import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan/app/services.dart';
import 'package:mizan/data/models.dart';
import 'package:mizan_core/mizan_core.dart';

import 'helpers.dart';

/// Services for a user who finished onboarding, in English, with one
/// cash account holding 1,000.00 EGP (fake data).
Future<AppServices> readyServices() async {
  final db = memoryDatabase();
  final base = await testServices(db: db);
  await base.settings.write('app.onboarding_done', 'true');
  await base.settings.write('app.language', 'en');
  await base.accounts.create(name: 'Cash', type: AccountType.cash, openingBalance: const Money(100000, Currencies.egp));
  return testServices(db: db);
}

void main() {
  const timeout = Timeout(Duration(seconds: 90));

  testWidgets('add an expense from the + button; balance, list and month total update', (tester) async {
    final services = await readyServices();
    await pumpApp(tester, services);
    expect(find.text('EGP 1,000.00'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('quick-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Expense').last);
    await tester.pumpAndSettle();
    expect(find.text('New expense'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('tx-amount')), '250.75');
    await tester.enterText(find.byKey(const ValueKey('tx-description')), 'Lunch');
    await tester.tap(find.byKey(const ValueKey('category-0-expense')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Food & drinks').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('tx-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('tx-save')));
    await settle(tester, () => Future<void>.delayed(const Duration(milliseconds: 300)));

    // Back on the dashboard: balance and monthly expenses reflect it once.
    expect(find.text('EGP 749.25'), findsOneWidget);
    expect(find.text('EGP 250.75'), findsWidgets);

    final rows = await tester.runAsync(() => services.db.select(services.db.transactions).get());
    expect(rows!.single.amountMinor, 25075);
    expect(rows.single.description, 'Lunch');

    // It shows in the transactions tab.
    await tester.tap(find.text('Transactions').last);
    await tester.pumpAndSettle();
    expect(find.text('Lunch'), findsOneWidget);

    await disposeApp(tester, services);
  }, timeout: timeout);

  testWidgets('saving without a category explains what is missing', (tester) async {
    final services = await readyServices();
    await pumpApp(tester, services);
    await tester.tap(find.byKey(const ValueKey('quick-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Expense').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('tx-amount')), '10');
    await tester.ensureVisible(find.byKey(const ValueKey('tx-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('tx-save')));
    await tester.pumpAndSettle();
    expect(find.text('Choose a category.'), findsOneWidget);
    final rows = await tester.runAsync(() => services.db.select(services.db.transactions).get());
    expect(rows, isEmpty);
    await disposeApp(tester, services);
  }, timeout: timeout);
}
