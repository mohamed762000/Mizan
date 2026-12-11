import 'package:mizan_core/mizan_core.dart';
import 'package:test/test.dart';

const egp = Currencies.egp;
Money m(int minor) => Money(minor, egp);
MonthSample s(
  int income,
  int expenses, {
  int essential = 0,
  int debt = 0,
  bool? ok,
}) => MonthSample(
  start: DateTime(2026, 1),
  income: income,
  expenses: expenses,
  essential: essential,
  debtPayments: debt,
  withinBudget: ok,
);

void main() {
  group('month-end forecast', () {
    final period = FinancialPeriod(DateTime(2026, 3, 1), DateTime(2026, 4, 1));
    test('uses the median of past months for the remaining days', () {
      final f = forecastMonthEnd(
        period: period,
        today: DateTime(2026, 3, 10),
        spentSoFar: m(100000),
        history: [s(0, 300000), s(0, 300000), s(0, 900000)],
      );
      // 10 days elapsed, 21 left at 3000.00/30 = 100.00 a day.
      expect(f.expected, m(100000 + 10000 * 21));
      expect(f.basis, 'history');
    });
    test('falls back to this month\'s pace', () {
      final f = forecastMonthEnd(
        period: period,
        today: DateTime(2026, 3, 10),
        spentSoFar: m(100000),
        history: const [],
      );
      expect(f.expected, m(100000 + 10000 * 21));
      expect(f.basis, 'pace');
    });
    test('never below what was spent on the last day', () {
      final f = forecastMonthEnd(
        period: period,
        today: DateTime(2026, 3, 31),
        spentSoFar: m(5),
        history: const [],
      );
      expect(f.expected, m(5));
    });
  });

  group('scenarios', () {
    test('needs 3 months', () {
      expect(
        scenarioForecast(balance: m(0), history: [s(1, 0), s(1, 0)]),
        isNull,
      );
    });
    test('optimistic ≥ middle ≥ conservative, linear in months', () {
      final f = scenarioForecast(
        balance: m(100000),
        history: [
          s(500000, 400000),
          s(500000, 300000),
          s(500000, 450000),
          s(500000, 350000),
        ],
      )!;
      final y1 = f.points.firstWhere((p) => p.months == 12);
      expect(y1.optimistic.minor >= y1.middle.minor, isTrue);
      expect(y1.middle.minor >= y1.conservative.minor, isTrue);
      expect(y1.middle, m(100000 + f.monthlyMiddle.minor * 12));
      expect(f.points.last.months, 60);
    });
  });

  test('days until an account is empty', () {
    expect(
      daysUntilEmpty(balanceMinor: 90000, netChangeMinor: -30000, overDays: 30),
      90,
    );
    expect(
      daysUntilEmpty(balanceMinor: 90000, netChangeMinor: 100, overDays: 30),
      isNull,
    );
    expect(
      daysUntilEmpty(balanceMinor: 0, netChangeMinor: -1, overDays: 30),
      isNull,
    );
  });

  group('health score', () {
    test('not shown without enough data', () {
      expect(healthScore(history: [s(1, 1), s(1, 1)], liquidMinor: 0), isNull);
      expect(
        healthScore(history: [s(0, 0), s(0, 0), s(0, 0)], liquidMinor: 0),
        isNull,
      );
    });
    test('perfect inputs give 100', () {
      final h = healthScore(
        history: [for (var i = 0; i < 3; i++) s(1000000, 700000, ok: true)],
        liquidMinor: 700000 * 6,
      )!;
      expect(h.score, 100);
    });
    test('declared formula; budget factor dropped when unused', () {
      // savings 10% -> 18/35; cover 3 months -> 15/30; debt 30% -> 10/20.
      final h = healthScore(
        history: [for (var i = 0; i < 3; i++) s(1000000, 900000, debt: 300000)],
        liquidMinor: 2700000,
      )!;
      expect(h.factors.map((f) => f.key), ['savings', 'emergency', 'debt']);
      expect(h.factors.map((f) => f.points), [18, 15, 10]);
      expect(h.score, (43 * 100 / 85).round());
      expect(h.weakest!.key, 'emergency');
    });
    test('spending more than income scores 0 on savings', () {
      final h = healthScore(
        history: [for (var i = 0; i < 3; i++) s(100, 200)],
        liquidMinor: 0,
      )!;
      expect(h.factors.first.points, 0);
    });
  });

  group('smart review', () {
    ReportLine line(
      String id,
      int day,
      int minor, {
      String? cat = 'food',
      String? payee = 'Cafe',
    }) => ReportLine(
      txId: id,
      kind: TxKind.expense,
      date: DateTime(2026, 3, day),
      base: m(minor),
      categoryId: cat,
      payee: payee,
    );
    test('finds duplicates, unusual amounts and uncategorized', () {
      final history = [for (var i = 0; i < 6; i++) line('h$i', 1, 1000)];
      final out = smartReview(
        recent: [
          line('a', 5, 2000),
          line('b', 5, 2000),
          line('c', 6, 9000),
          line('d', 7, 500, cat: null),
        ],
        history: history,
        base: egp,
      );
      expect(out.map((f) => f.kind).toSet(), {
        'duplicate',
        'unusual',
        'uncategorized',
      });
    });
    test('spikes need two earlier periods', () {
      expect(
        spendingSpikes(
          current: {'food': 50000},
          previous: [
            {'food': 10000},
          ],
          base: egp,
        ),
        isEmpty,
      );
      final r = spendingSpikes(
        current: {'food': 50000, 'fuel': 11000},
        previous: [
          {'food': 20000, 'fuel': 10000},
          {'food': 20000, 'fuel': 10000},
        ],
        base: egp,
      );
      expect(r.single.$1, 'food');
    });
  });
}
