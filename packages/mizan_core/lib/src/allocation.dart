import 'money.dart';

/// Splits [total] across [weights] so the parts always add up to [total].
///
/// Uses the largest-remainder method: each part gets the floor of its share,
/// then the leftover minor units go one by one to the parts with the largest
/// remainders (ties go to the earlier part). Example: 100.00 split 1:1:1 is
/// 33.34 + 33.33 + 33.33. Weights must be non-negative and not all zero.
List<Money> allocateProportionally(Money total, List<int> weights) {
  if (weights.isEmpty) {
    throw ArgumentError.value(weights, 'weights', 'must not be empty');
  }
  if (weights.any((w) => w < 0)) {
    throw ArgumentError.value(weights, 'weights', 'must be non-negative');
  }
  final weightSum = weights.fold<int>(0, (a, b) => a + b);
  if (weightSum == 0) {
    throw ArgumentError.value(weights, 'weights', 'must not all be zero');
  }

  final sign = total.isNegative ? -1 : 1;
  final amount = BigInt.from(total.minor.abs());
  final sumBig = BigInt.from(weightSum);

  final parts = <int>[];
  final remainders = <BigInt>[];
  var allocated = 0;
  for (final weight in weights) {
    final numerator = amount * BigInt.from(weight);
    final share = numerator ~/ sumBig;
    parts.add(share.toInt());
    remainders.add(numerator.remainder(sumBig));
    allocated += share.toInt();
  }

  var leftover = amount.toInt() - allocated;
  final order = List<int>.generate(weights.length, (i) => i)
    ..sort((a, b) {
      final byRemainder = remainders[b].compareTo(remainders[a]);
      return byRemainder != 0 ? byRemainder : a.compareTo(b);
    });
  for (final index in order) {
    if (leftover == 0) break;
    parts[index] += 1;
    leftover -= 1;
  }

  return [for (final p in parts) Money(sign * p, total.currency)];
}

/// Splits [total] into [count] parts that differ by at most one minor unit.
List<Money> splitEvenly(Money total, int count) {
  if (count <= 0) {
    throw ArgumentError.value(count, 'count', 'must be positive');
  }
  return allocateProportionally(total, List<int>.filled(count, 1));
}
