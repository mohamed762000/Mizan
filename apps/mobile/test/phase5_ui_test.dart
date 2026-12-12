import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';
import 'tx_flow_test.dart' show readyServices;

void main() {
  const timeout = Timeout(Duration(seconds: 90));

  Future<void> openMore(WidgetTester tester, String item) async {
    await tester.tap(find.text('More').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(item),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text(item));
    await settle(
      tester,
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
  }

  testWidgets(
    'advisor explains missing data and has no AI question section',
    (tester) async {
      final services = await readyServices();
      await pumpApp(tester, services);
      await openMore(tester, 'Financial advisor');
      expect(find.byKey(const ValueKey('quick-add')), findsNothing);
      expect(find.text('Financial advisor'), findsOneWidget);
      // With no history the score is not invented.
      expect(find.textContaining('full months of transactions'), findsWidgets);

      // The "ask the AI assistant" section was removed: nothing is sent.
      expect(find.text('Ask the AI assistant'), findsNothing);
      await disposeApp(tester, services);
    },
    timeout: timeout,
  );
}
