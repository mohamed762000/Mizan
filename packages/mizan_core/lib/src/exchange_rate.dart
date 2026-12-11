import 'package:decimal/decimal.dart';

import 'currency.dart';
import 'money.dart';

/// A rate saying 1 [from] = [rate] [to], with where and when it came from.
///
/// Stored on each multi-currency transaction and never changed afterwards,
/// so historical totals stay the same when rates update (PRD §13, §26.8).
final class ExchangeRate {
  ExchangeRate({
    required this.from,
    required this.to,
    required this.rate,
    required this.source,
    required this.asOf,
  }) {
    if (rate <= Decimal.zero) {
      throw ArgumentError.value(rate, 'rate', 'must be positive');
    }
  }

  final Currency from;
  final Currency to;
  final Decimal rate;

  /// `manual` or the name of the price provider.
  final String source;
  final DateTime asOf;

  /// Converts [amount] (in [from]) to [to], rounding half away from zero
  /// to the target currency's minor unit.
  Money convert(Money amount) {
    if (amount.currency != from) {
      throw CurrencyMismatchError(from, amount.currency);
    }
    final targetMajor = amount.toDecimal() * rate;
    final targetMinor = (targetMajor * Decimal.fromInt(to.minorPerMajor)).round();
    return Money(targetMinor.toBigInt().toInt(), to);
  }
}
