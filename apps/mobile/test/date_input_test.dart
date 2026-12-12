import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan/design/arabic_material_localizations.dart';
import 'package:mizan/design/formats.dart';
import 'package:mizan/l10n/gen/app_localizations.dart';

/// In Arabic, a date typed on the keyboard (Western digits, plain slashes)
/// must be accepted by the date picker's typing field.
void main() {
  Future<MaterialLocalizations> arabic(WidgetTester tester) async {
    useWesternDigits();
    late MaterialLocalizations l;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        ArabicMaterialLocalizationsDelegate(),
        ...AppLocalizations.localizationsDelegates,
      ],
      home: Builder(builder: (c) {
        l = MaterialLocalizations.of(c);
        return const SizedBox();
      }),
    ));
    await tester.pumpAndSettle();
    return l;
  }

  testWidgets('typed dates parse in Arabic', (tester) async {
    final l = await arabic(tester);
    final may12 = DateTime(2026, 5, 12);
    expect(l.formatCompactDate(may12), '12/5/2026');
    for (final typed in ['12/5/2026', '12/05/2026', '١٢/٥/٢٠٢٦', '12-5-2026', ' 12/5/2026 ', '12‏/5‏/2026']) {
      expect(l.parseCompactDate(typed), may12, reason: typed);
    }
    expect(l.parseCompactDate('31/2/2026'), isNull);
    expect(l.parseCompactDate('abc'), isNull);
  });

  testWidgets('typing a date in the picker is accepted', (tester) async {
    await arabic(tester);
    final context = tester.element(find.byType(SizedBox));
    final result = showDatePicker(
      context: context,
      initialDate: DateTime(2026, 1, 1),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialEntryMode: DatePickerEntryMode.input,
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '12/5/2026');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();
    expect(await result, DateTime(2026, 5, 12));
  });
}
