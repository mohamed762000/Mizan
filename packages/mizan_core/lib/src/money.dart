import 'package:decimal/decimal.dart';

import 'currency.dart';

/// Thrown when two amounts in different currencies are combined.
final class CurrencyMismatchError extends ArgumentError {
  CurrencyMismatchError(Currency a, Currency b)
      : super('Cannot combine $a with $b without an exchange rate');
}

/// Thrown when user input cannot be turned into an exact amount.
final class InvalidAmountException implements Exception {
  const InvalidAmountException(this.input, this.reason);
  final String input;
  final String reason;

  @override
  String toString() => 'InvalidAmountException($input): $reason';
}

/// An exact amount of money, stored as an integer count of minor units.
///
/// Never uses floating point (PRD §24). `Money(1250, EGP)` is 12.50 EGP.
final class Money implements Comparable<Money> {
  const Money(this.minor, this.currency);

  const Money.zero(this.currency) : minor = 0;

  /// Parses a decimal string typed by the user, e.g. `"1,250.5"`.
  ///
  /// Arabic-Indic digits and the Arabic decimal separator are accepted.
  /// Rejects more fraction digits than the currency allows instead of
  /// silently rounding them away.
  factory Money.parse(String input, Currency currency) {
    final normalized = _normalizeDigits(input).replaceAll(',', '').replaceAll(' ', '').trim();
    if (normalized.isEmpty) {
      throw InvalidAmountException(input, 'empty');
    }
    final Decimal value;
    try {
      value = Decimal.parse(normalized);
    } on FormatException {
      throw InvalidAmountException(input, 'not a number');
    }
    final scaled = value * Decimal.fromInt(currency.minorPerMajor);
    if (!scaled.isInteger) {
      throw InvalidAmountException(input, 'more than ${currency.minorDigits} decimal digits');
    }
    return Money(scaled.toBigInt().toInt(), currency);
  }

  final int minor;
  final Currency currency;

  bool get isZero => minor == 0;
  bool get isNegative => minor < 0;
  bool get isPositive => minor > 0;

  /// The amount as an exact decimal in major units (e.g. 12.5).
  Decimal toDecimal() =>
      (Decimal.fromInt(minor) / Decimal.fromInt(currency.minorPerMajor)).toDecimal();

  /// Fixed-point string with exactly [Currency.minorDigits] fraction digits.
  String toFixedString() => toDecimal().toStringAsFixed(currency.minorDigits);

  Money operator +(Money other) {
    _checkSameCurrency(other);
    return Money(minor + other.minor, currency);
  }

  Money operator -(Money other) {
    _checkSameCurrency(other);
    return Money(minor - other.minor, currency);
  }

  Money operator -() => Money(-minor, currency);

  Money abs() => isNegative ? -this : this;

  bool operator <(Money other) => compareTo(other) < 0;
  bool operator <=(Money other) => compareTo(other) <= 0;
  bool operator >(Money other) => compareTo(other) > 0;
  bool operator >=(Money other) => compareTo(other) >= 0;

  @override
  int compareTo(Money other) {
    _checkSameCurrency(other);
    return minor.compareTo(other.minor);
  }

  /// Sums [items]; the result is zero in [currency] when [items] is empty.
  static Money sum(Iterable<Money> items, Currency currency) =>
      items.fold(Money.zero(currency), (acc, m) => acc + m);

  void _checkSameCurrency(Money other) {
    if (other.currency != currency) {
      throw CurrencyMismatchError(currency, other.currency);
    }
  }

  @override
  bool operator ==(Object other) =>
      other is Money && other.minor == minor && other.currency == currency;

  @override
  int get hashCode => Object.hash(minor, currency);

  @override
  String toString() => '${toFixedString()} ${currency.code}';
}

const _arabicIndic = '٠١٢٣٤٥٦٧٨٩';
const _easternArabicIndic = '۰۱۲۳۴۵۶۷۸۹';

String _normalizeDigits(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    final char = String.fromCharCode(rune);
    var index = _arabicIndic.indexOf(char);
    if (index < 0) index = _easternArabicIndic.indexOf(char);
    if (index >= 0) {
      buffer.write(index);
    } else if (char == '٫') {
      buffer.write('.');
    } else if (char == '٬') {
      buffer.write(',');
    } else {
      buffer.write(char);
    }
  }
  return buffer.toString();
}
