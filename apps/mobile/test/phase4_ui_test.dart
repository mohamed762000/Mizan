import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan/data/export/report_export.dart';
import 'package:mizan/data/export/xlsx.dart';

import 'helpers.dart';
import 'tx_flow_test.dart' show readyServices;

void main() {
  const timeout = Timeout(Duration(seconds: 90));

  test('XLSX round trip keeps text and numbers', () {
    final bytes = Xlsx.encode([
      ['Date', 'Description', 'Amount'],
      ['2026-03-01', 'غداء', -120.5],
      ['2026-03-02', '=cmd', 300],
    ]);
    final back = Xlsx.decode(bytes);
    expect(back[1][1], 'غداء');
    expect(back[1][2], '-120.5');
    expect(back[2][1], '=cmd');
  });

  test('CSV export guards spreadsheet formulas', () async {
    final doc = ReportDocument(
      title: 't',
      subtitle: 's',
      rtl: false,
      summary: const [],
      sections: const [],
      table: const [
        ['a'],
        ['=HYPERLINK("x")'],
      ],
    );
    final text = String.fromCharCodes(await ReportExporter.bytes(doc, ExportFormat.csv));
    expect(text, contains("'=HYPERLINK"));
  });

  testWidgets('quick entry text opens a prefilled expense to review', (tester) async {
    final services = await readyServices();
    await pumpApp(tester, services);
    await tester.tap(find.byKey(const ValueKey('quick-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quick entry').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('smart-text')), 'lunch 120');
    await tester.tap(find.byKey(const ValueKey('smart-continue')));
    await tester.pumpAndSettle();
    expect(find.text('New expense'), findsOneWidget);
    final field = tester.widget<TextField>(find.descendant(of: find.byKey(const ValueKey('tx-amount')), matching: find.byType(TextField)));
    expect(field.controller!.text, '120');
    // Nothing is saved until the user confirms.
    final rows = await tester.runAsync(() => services.db.select(services.db.transactions).get());
    expect(rows, isEmpty);
    await disposeApp(tester, services);
  }, timeout: timeout);

  testWidgets('reports and search open from the app', (tester) async {
    final services = await readyServices();
    await pumpApp(tester, services);
    await tester.tap(find.byKey(const ValueKey('open-search')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('search-field')), 'Cash');
    await settle(tester, () => Future<void>.delayed(const Duration(milliseconds: 200)));
    expect(find.text('Accounts'), findsWidgets);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('More').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reports'));
    await settle(tester, () => Future<void>.delayed(const Duration(milliseconds: 300)));
    expect(find.text('Income and expenses'), findsOneWidget);
    await disposeApp(tester, services);
  }, timeout: timeout);
}
