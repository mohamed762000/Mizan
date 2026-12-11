/// An ISO 4217 currency and how many minor-unit digits it has.
final class Currency {
  const Currency({
    required this.code,
    required this.minorDigits,
    required this.nameAr,
    required this.nameEn,
  }) : assert(minorDigits >= 0 && minorDigits <= 4);

  final String code;

  /// Digits after the decimal point: EGP 2 (piastres), KWD 3, JPY 0.
  final int minorDigits;
  final String nameAr;
  final String nameEn;

  /// 10^minorDigits, e.g. 100 for EGP.
  int get minorPerMajor {
    var factor = 1;
    for (var i = 0; i < minorDigits; i++) {
      factor *= 10;
    }
    return factor;
  }

  @override
  bool operator ==(Object other) => other is Currency && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => code;
}

/// Currencies the app ships with. EGP is the default base currency.
abstract final class Currencies {
  static const egp = Currency(code: 'EGP', minorDigits: 2, nameAr: 'جنيه مصري', nameEn: 'Egyptian Pound');
  static const usd = Currency(code: 'USD', minorDigits: 2, nameAr: 'دولار أمريكي', nameEn: 'US Dollar');
  static const eur = Currency(code: 'EUR', minorDigits: 2, nameAr: 'يورو', nameEn: 'Euro');
  static const sar = Currency(code: 'SAR', minorDigits: 2, nameAr: 'ريال سعودي', nameEn: 'Saudi Riyal');
  static const aed = Currency(code: 'AED', minorDigits: 2, nameAr: 'درهم إماراتي', nameEn: 'UAE Dirham');
  static const kwd = Currency(code: 'KWD', minorDigits: 3, nameAr: 'دينار كويتي', nameEn: 'Kuwaiti Dinar');
  static const gbp = Currency(code: 'GBP', minorDigits: 2, nameAr: 'جنيه إسترليني', nameEn: 'British Pound');

  static const all = <Currency>[egp, usd, eur, sar, aed, kwd, gbp];

  static Currency byCode(String code) => all.firstWhere(
        (c) => c.code == code,
        orElse: () => throw ArgumentError.value(code, 'code', 'Unsupported currency'),
      );
}
