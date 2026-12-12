import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan/app/planning_providers.dart' show today;
import 'package:mizan_core/mizan_core.dart';

import 'helpers.dart';
import 'tx_flow_test.dart' show readyServices;

/// A due bill's "Pay now" button must not take the whole row: the name and
/// amount keep their room, and back still leaves the page.
void main() {
  Future<void> wait(WidgetTester tester) =>
      settle(tester, () => Future<void>.delayed(const Duration(milliseconds: 300)));

  testWidgets('due bill row keeps its text readable', (tester) async {
    final services = await readyServices();
    final billId = (await tester.runAsync(() => services.planning.saveBill(
          name: 'Internet',
          type: 'internet',
          amount: const Money(109900, Currencies.egp),
          frequency: Frequency.monthly,
          nextDue: today(),
        )))!;
    await pumpApp(tester, services, size: const Size(360, 760));
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));

    for (final path in ['/budgets/bills', '/budgets/bills/$billId']) {
      router.go(path);
      await wait(tester);
      expect(tester.takeException(), isNull, reason: path);
      final pay = find.text('Pay now').first;
      expect(pay, findsOneWidget, reason: path);
      final button = find.ancestor(of: pay, matching: find.byWidgetPredicate((w) => w is ButtonStyleButton)).first;
      expect(tester.getSize(button).width, lessThan(200), reason: '$path: button stays compact');
    }

    router.go('/budgets/bills');
    await wait(tester);
    expect(tester.getSize(find.text('Internet')).width, greaterThan(50), reason: 'name not squeezed');
    await tester.pageBack();
    await wait(tester);
    expect(find.text('Internet'), findsNothing, reason: 'back leaves the bills page');
    await disposeApp(tester, services);
  });
}
