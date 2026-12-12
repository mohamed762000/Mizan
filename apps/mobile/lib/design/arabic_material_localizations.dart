import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

/// Arabic Material texts with a date field people can type in.
///
/// The stock Arabic date pattern puts invisible direction marks between
/// the numbers, which no keyboard types, so a typed date like 12/5/2026
/// was always rejected. Dates here use a plain d/M/y with Western digits,
/// and typed input is cleaned before it is read.
class ArabicMaterialLocalizationsDelegate extends LocalizationsDelegate<MaterialLocalizations> {
  const ArabicMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ar';

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      // Loads the Arabic date data first; stays synchronous like the stock
      // delegate, so the first frame already has these texts.
      GlobalMaterialLocalizations.delegate.load(locale).then((_) => _build());

  MaterialLocalizations _build() {
    const name = 'ar';
    return _MizanMaterialLocalizationAr(
      fullYearFormat: intl.DateFormat.y(name),
      compactDateFormat: intl.DateFormat('d/M/y', name),
      shortDateFormat: intl.DateFormat.yMMMd(name),
      mediumDateFormat: intl.DateFormat.MMMEd(name),
      longDateFormat: intl.DateFormat.yMMMMEEEEd(name),
      yearMonthFormat: intl.DateFormat.yMMMM(name),
      shortMonthDayFormat: intl.DateFormat.MMMd(name),
      decimalFormat: intl.NumberFormat.decimalPattern('en'),
      twoDigitZeroPaddedFormat: intl.NumberFormat('00', 'en'),
    );
  }

  @override
  bool shouldReload(ArabicMaterialLocalizationsDelegate old) => false;
}

class _MizanMaterialLocalizationAr extends MaterialLocalizationAr {
  const _MizanMaterialLocalizationAr({
    required super.fullYearFormat,
    required super.compactDateFormat,
    required super.shortDateFormat,
    required super.mediumDateFormat,
    required super.longDateFormat,
    required super.yearMonthFormat,
    required super.shortMonthDayFormat,
    required super.decimalFormat,
    required super.twoDigitZeroPaddedFormat,
  });

  @override
  String get dateHelpText => 'يوم/شهر/سنة';

  @override
  DateTime? parseCompactDate(String? inputString) =>
      super.parseCompactDate(inputString == null ? null : normalizeTypedDate(inputString));
}

/// Western digits, no direction marks or spaces, and `/` between parts.
@visibleForTesting
String normalizeTypedDate(String input) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  final b = StringBuffer();
  for (final r in input.runes) {
    final c = String.fromCharCode(r);
    var i = arabic.indexOf(c);
    if (i < 0) i = persian.indexOf(c);
    if (i >= 0) {
      b.write(i);
    } else if ('-.\\,،'.contains(c)) {
      b.write('/');
    } else if (!'‎‏؜ '.contains(c)) {
      b.write(c);
    }
  }
  return b.toString();
}
