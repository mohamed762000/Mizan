import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';
import 'tx_flow_test.dart' show readyServices;

/// Leaving a sub-page for another tab and coming back opens the tab's own
/// root page, not the sub-page.
void main() {
  Future<void> wait(WidgetTester tester) =>
      settle(tester, () => Future<void>.delayed(const Duration(milliseconds: 300)));

  testWidgets('a tab reopens on its root page', (tester) async {
    final services = await readyServices();
    await pumpApp(tester, services);

    await tester.tap(find.text('More').last);
    await wait(tester);
    final settings = find.widgetWithText(ListTile, 'Settings');
    await tester.ensureVisible(settings);
    await tester.pumpAndSettle();
    await tester.tap(settings);
    await wait(tester);
    expect(find.byType(BackButton), findsWidgets, reason: 'Settings opened');

    await tester.tap(find.text('Home').last);
    await wait(tester);
    await tester.tap(find.text('More').last);
    await wait(tester);

    expect(find.byType(BackButton), findsNothing, reason: 'back on More itself');
    expect(find.widgetWithText(ListTile, 'Settings'), findsOneWidget);
    await disposeApp(tester, services);
  });
}
