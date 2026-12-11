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
    'advisor explains missing data and previews AI payload before sending',
    (tester) async {
      final services = await readyServices();
      await pumpApp(tester, services);
      await openMore(tester, 'AI advisor');
      expect(find.text('Financial advisor'), findsOneWidget);
      // With no history the score is not invented.
      expect(find.textContaining('full months of transactions'), findsWidgets);

      final toggle = find.byKey(const ValueKey('ai-enable'));
      await settle(
        tester,
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.dragUntilVisible(
        toggle,
        find.byType(ListView).first,
        const Offset(0, -300),
      );
      await tester.ensureVisible(toggle);
      await tester.pumpAndSettle();
      await tester.tap(toggle);
      await settle(
        tester,
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      final question = find.byKey(const ValueKey('ai-question'));
      await tester.ensureVisible(question);
      await tester.enterText(question, 'How am I doing?');
      final preview = find.text('Preview what will be sent');
      await tester.ensureVisible(preview);
      await tester.pumpAndSettle();
      await tester.tap(preview);
      await tester.pumpAndSettle();
      // The exact JSON is shown, and nothing leaves the device until confirmed.
      expect(
        find.textContaining('"question": "How am I doing?"'),
        findsOneWidget,
      );
      final send = find.byKey(const ValueKey('ai-confirm-send'));
      await tester.dragUntilVisible(
        send,
        find.byType(ListView).last,
        const Offset(0, -300),
      );
      expect(send, findsOneWidget);
      final cancel = find.widgetWithText(TextButton, 'Cancel');
      await tester.dragUntilVisible(
        cancel,
        find.byType(ListView).last,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(cancel);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('ai-confirm-send')), findsNothing);
      await disposeApp(tester, services);
    },
    timeout: timeout,
  );

  testWidgets(
    'zakat follows Dar al-Ifta rules and only records after confirmation',
    (tester) async {
      final services = await readyServices();
      await pumpApp(tester, services);
      // Tall phone screen so the whole calculator is built at once.
      tester.view.physicalSize = const Size(800, 4000);
      await tester.pump();
      await openMore(tester, 'Zakat');
      expect(find.textContaining('Dar al-Ifta'), findsWidgets);
      expect(find.byKey(const ValueKey('zakat-result')), findsNothing);

      Future<void> enter(String key, String value) async {
        await tester.enterText(find.byKey(ValueKey(key)), value);
        await tester.pump();
      }

      // Made-up numbers: nisab = 85 x 4000 = 340,000.
      await enter('zakat-price', '4000');
      await enter('zakat-cash', '1000');
      await enter('zakat-debts', '');
      expect(find.text('Your money after debts is below the nisab, so no zakat is due.'), findsOneWidget);

      await enter('zakat-cash', '400000');
      expect(find.textContaining('full hijri year has passed'), findsWidgets);
      expect(find.byKey(const ValueKey('zakat-pay-due')), findsNothing);

      await tester.ensureVisible(find.byKey(const ValueKey('zakat-year')));
      await tester.tap(find.byKey(const ValueKey('zakat-year')));
      await tester.pump();
      expect(find.byKey(const ValueKey('zakat-message')), findsNothing);
      await tester.ensureVisible(find.byKey(const ValueKey('zakat-pay-due')));
      await tester.tap(find.byKey(const ValueKey('zakat-pay-due')));
      await tester.pumpAndSettle();
      expect(find.text('New expense'), findsOneWidget);
      expect(find.text('10000.00'), findsWidgets);
      final rows = await tester.runAsync(
        () => services.db.select(services.db.transactions).get(),
      );
      expect(rows, isEmpty);
      await disposeApp(tester, services);
    },
    timeout: timeout,
  );
}
