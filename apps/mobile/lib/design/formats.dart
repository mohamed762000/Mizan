import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

const _arabicDigits = '٠١٢٣٤٥٦٧٨٩';

/// Makes every date formatter, including the one inside the date picker's
/// typing field, write and read Western digits in Arabic (PRD §2). Without
/// it the picker shows ١٢/٥/٢٠٢٦ while the keyboard types 12/5/2026, so a
/// typed date never parses.
void useWesternDigits() {
  for (final locale in const ['ar', 'ar_EG']) {
    DateFormat.useNativeDigitsByDefaultFor(locale, false);
  }
}

/// Western digits everywhere (PRD §2), with localized month names.
String _western(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    final c = String.fromCharCode(r);
    final i = _arabicDigits.indexOf(c);
    b.write(i >= 0 ? '$i' : c);
  }
  return b.toString();
}

String formatDate(BuildContext context, DateTime d) =>
    _western(DateFormat.yMMMd(Localizations.localeOf(context).languageCode).format(d.toLocal()));

String formatDateTime(BuildContext context, DateTime d) {
  final code = Localizations.localeOf(context).languageCode;
  return _western('${DateFormat.yMMMd(code).format(d.toLocal())} · ${DateFormat.jm(code).format(d.toLocal())}');
}

String formatDayHeader(BuildContext context, DateTime d) =>
    _western(DateFormat.yMMMMEEEEd(Localizations.localeOf(context).languageCode).format(d.toLocal()));

String formatMonth(BuildContext context, DateTime d) =>
    _western(DateFormat.yMMMM(Localizations.localeOf(context).languageCode).format(d.toLocal()));
