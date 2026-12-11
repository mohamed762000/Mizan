import 'dart:math';

import 'package:mizan_core/mizan_core.dart';
import 'package:test/test.dart';

void main() {
  const egp = Currencies.egp;

  test('100.00 split three ways loses no piastre', () {
    final parts = splitEvenly(const Money(10000, egp), 3);
    expect(parts.map((m) => m.minor), [3334, 3333, 3333]);
  });

  test('weights are respected', () {
    final parts = allocateProportionally(const Money(1000, egp), [1, 3]);
    expect(parts.map((m) => m.minor), [250, 750]);
  });

  test('negative totals are allocated symmetrically', () {
    final parts = splitEvenly(const Money(-100, egp), 3);
    expect(parts.map((m) => m.minor), [-34, -33, -33]);
  });

  test('invalid weights are rejected', () {
    expect(() => allocateProportionally(const Money(1, egp), []), throwsArgumentError);
    expect(() => allocateProportionally(const Money(1, egp), [0, 0]), throwsArgumentError);
    expect(() => allocateProportionally(const Money(1, egp), [1, -1]), throwsArgumentError);
    expect(() => splitEvenly(const Money(1, egp), 0), throwsArgumentError);
  });

  test('property: parts always sum to the total and differ from the ideal by < 1', () {
    final random = Random(20261211);
    for (var run = 0; run < 2000; run++) {
      final total = Money(random.nextInt(100000000) - 50000000, egp);
      final weights = List<int>.generate(1 + random.nextInt(8), (_) => random.nextInt(1000));
      if (weights.every((w) => w == 0)) weights[0] = 1;

      final parts = allocateProportionally(total, weights);
      expect(Money.sum(parts, egp), total, reason: 'total=$total weights=$weights');

      final weightSum = weights.reduce((a, b) => a + b);
      for (var i = 0; i < parts.length; i++) {
        final ideal = total.minor * weights[i] / weightSum;
        expect((parts[i].minor - ideal).abs(), lessThan(1), reason: 'part $i of $weights');
      }
    }
  });
}
