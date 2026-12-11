import 'currency.dart';
import 'ledger.dart';
import 'money.dart';
import 'reports.dart';

/// One past financial month, in the base currency (minor units).
final class MonthSample {
  const MonthSample({
    required this.start,
    required this.income,
    required this.expenses,
    this.essential = 0,
    this.debtPayments = 0,
    this.withinBudget,
  });
  final DateTime start;
  final int income;
  final int expenses;
  final int essential;
  final int debtPayments;

  /// Null when no monthly budget was set for that month.
  final bool? withinBudget;

  int get net => income - expenses;
}

int _median(List<int> xs) {
  final s = [...xs]..sort();
  if (s.isEmpty) return 0;
  final mid = s.length ~/ 2;
  return s.length.isOdd ? s[mid] : ((s[mid - 1] + s[mid]) / 2).round();
}

/// End-of-period spending estimate (PRD §11): spending so far plus the
/// typical daily pace of past full periods for the remaining days, never
/// below what was already spent.
final class MonthEndForecast {
  const MonthEndForecast({
    required this.spentSoFar,
    required this.expected,
    required this.basis,
  });
  final Money spentSoFar;
  final Money expected;

  /// 'history' (past full periods) or 'pace' (this period only).
  final String basis;
}

MonthEndForecast forecastMonthEnd({
  required FinancialPeriod period,
  required DateTime today,
  required Money spentSoFar,
  required List<MonthSample> history,
}) {
  final cur = spentSoFar.currency;
  final totalDays = period.end.difference(period.start).inDays;
  final elapsed =
      (DateTime(
                today.year,
                today.month,
                today.day,
              ).difference(period.start).inDays +
              1)
          .clamp(1, totalDays);
  final remaining = totalDays - elapsed;
  int dailyMinor;
  String basis;
  final past = history.where((m) => m.expenses > 0).toList();
  if (past.length >= 2) {
    dailyMinor = (_median([for (final m in past) m.expenses]) / 30).round();
    basis = 'history';
  } else {
    dailyMinor = (spentSoFar.minor / elapsed).round();
    basis = 'pace';
  }
  return MonthEndForecast(
    spentSoFar: spentSoFar,
    expected: Money(spentSoFar.minor + dailyMinor * remaining, cur),
    basis: basis,
  );
}

/// A long-range projection (PRD §11: optimistic, middle, conservative; up
/// to five years). Linear in monthly net savings; no interest or inflation.
final class Projection {
  const Projection({
    required this.months,
    required this.optimistic,
    required this.middle,
    required this.conservative,
  });
  final int months;
  final Money optimistic;
  final Money middle;
  final Money conservative;
}

final class ScenarioForecast {
  const ScenarioForecast({
    required this.startBalance,
    required this.monthlyOptimistic,
    required this.monthlyMiddle,
    required this.monthlyConservative,
    required this.points,
    required this.monthsOfData,
  });
  final Money startBalance;
  final Money monthlyOptimistic;
  final Money monthlyMiddle;
  final Money monthlyConservative;
  final List<Projection> points;
  final int monthsOfData;
}

/// Minimum full months before any projection is shown.
const minMonthsForForecast = 3;

/// Null when there is not enough history (PRD §29: no misleading output).
ScenarioForecast? scenarioForecast({
  required Money balance,
  required List<MonthSample> history,
  List<int> horizons = const [1, 3, 6, 12, 24, 36, 60],
}) {
  if (history.length < minMonthsForForecast) return null;
  final cur = balance.currency;
  final nets = [for (final m in history) m.net]..sort();
  final middle = _median(nets);
  // Spread: the 25th and 75th percentile months (nearest rank).
  int pct(double p) => nets[((nets.length - 1) * p).round()];
  final low = pct(0.25) < middle ? pct(0.25) : middle;
  final high = pct(0.75) > middle ? pct(0.75) : middle;
  return ScenarioForecast(
    startBalance: balance,
    monthlyOptimistic: Money(high, cur),
    monthlyMiddle: Money(middle, cur),
    monthlyConservative: Money(low, cur),
    monthsOfData: history.length,
    points: [
      for (final h in horizons)
        Projection(
          months: h,
          optimistic: Money(balance.minor + high * h, cur),
          middle: Money(balance.minor + middle * h, cur),
          conservative: Money(balance.minor + low * h, cur),
        ),
    ],
  );
}

/// Days until an account runs out at its recent net outflow, or null when it
/// is not shrinking (PRD §11: "توقع نفاد رصيد كل حساب").
int? daysUntilEmpty({
  required int balanceMinor,
  required int netChangeMinor,
  required int overDays,
}) {
  if (balanceMinor <= 0 || overDays <= 0 || netChangeMinor >= 0) return null;
  final perDay = -netChangeMinor / overDays;
  return (balanceMinor / perDay).floor();
}

/// One part of the health score, with its declared formula.
final class HealthFactor {
  const HealthFactor({
    required this.key,
    required this.points,
    required this.max,
    required this.value,
  });

  /// savings | emergency | debt | budget
  final String key;
  final int points;
  final int max;

  /// The measured input: percent for savings/debt/budget, months (×10) for
  /// emergency coverage.
  final int value;
}

final class HealthScore {
  const HealthScore({required this.score, required this.factors});
  final int score;
  final List<HealthFactor> factors;
  HealthFactor? get weakest {
    HealthFactor? w;
    for (final f in factors) {
      if (w == null || f.points / f.max < w.points / w.max) w = f;
    }
    return w;
  }
}

/// Financial health score 0–100 (PRD §11). Formula, shown in the app:
/// - Savings rate (35): 0 at ≤0%, full at ≥20%, linear between.
/// - Emergency cover (30): liquid savings ÷ average essential month;
///   0 at 0 months, full at ≥6 months.
/// - Debt payments (20): payments ÷ income; full at ≤10%, 0 at ≥50%.
/// - Budget (15): share of the last months that stayed within budget; when no
///   budget was set, this factor is left out and the rest rescaled.
/// Needs at least [minMonthsForForecast] full months, else null.
HealthScore? healthScore({
  required List<MonthSample> history,
  required int liquidMinor,
}) {
  if (history.length < minMonthsForForecast) return null;
  final income = history.fold<int>(0, (a, m) => a + m.income);
  final expenses = history.fold<int>(0, (a, m) => a + m.expenses);
  if (income <= 0 && expenses <= 0) return null;
  final factors = <HealthFactor>[];

  final savingsPct = income <= 0
      ? 0
      : ((income - expenses) * 100 / income).round();
  factors.add(
    HealthFactor(
      key: 'savings',
      max: 35,
      value: savingsPct,
      points: (35 * savingsPct.clamp(0, 20) / 20).round(),
    ),
  );

  final essential =
      (history.fold<int>(
                0,
                (a, m) => a + (m.essential > 0 ? m.essential : m.expenses),
              ) /
              history.length)
          .round();
  final months10 = essential <= 0
      ? 60
      : (liquidMinor.clamp(0, 1 << 52) * 10 / essential).floor();
  factors.add(
    HealthFactor(
      key: 'emergency',
      max: 30,
      value: months10,
      points: (30 * months10.clamp(0, 60) / 60).round(),
    ),
  );

  final debt = history.fold<int>(0, (a, m) => a + m.debtPayments);
  final debtPct = income <= 0
      ? (debt > 0 ? 100 : 0)
      : (debt * 100 / income).round();
  factors.add(
    HealthFactor(
      key: 'debt',
      max: 20,
      value: debtPct,
      points: (20 * (50 - debtPct.clamp(10, 50)) / 40).round(),
    ),
  );

  final budgeted = history.where((m) => m.withinBudget != null).toList();
  if (budgeted.isNotEmpty) {
    final okPct =
        (budgeted.where((m) => m.withinBudget!).length * 100 / budgeted.length)
            .round();
    factors.add(
      HealthFactor(
        key: 'budget',
        max: 15,
        value: okPct,
        points: (15 * okPct / 100).round(),
      ),
    );
  }
  final max = factors.fold<int>(0, (a, f) => a + f.max);
  final pts = factors.fold<int>(0, (a, f) => a + f.points);
  return HealthScore(score: (pts * 100 / max).round(), factors: factors);
}

/// Smart review findings (PRD §11 "المراجعة الذكية"). Suggestions only.
final class ReviewFinding {
  const ReviewFinding({
    required this.kind,
    required this.lines,
    this.categoryId,
    this.amount,
  });

  /// duplicate | unusual | uncategorized | spike
  final String kind;
  final List<ReportLine> lines;
  final String? categoryId;
  final Money? amount;
}

List<ReviewFinding> smartReview({
  required List<ReportLine> recent,
  required List<ReportLine> history,
  required Currency base,
  int spikePercent = 150,
}) {
  final out = <ReviewFinding>[];
  // Same day, same amount, same payee: possibly recorded twice.
  final groups = <String, List<ReportLine>>{};
  for (final l in recent) {
    if (l.kind == TxKind.transfer) continue;
    final key =
        '${l.date.year}-${l.date.month}-${l.date.day}|${l.kind.name}|${l.base.minor}|${(l.payee ?? '').toLowerCase().trim()}|${l.categoryId}';
    groups.putIfAbsent(key, () => []).add(l);
  }
  for (final g in groups.values) {
    final ids = g.map((l) => l.txId).toSet();
    if (ids.length > 1) out.add(ReviewFinding(kind: 'duplicate', lines: g));
  }
  // Unusually large for its category: over 3× the category median (5+ samples).
  final byCat = <String, List<int>>{};
  for (final l in history) {
    if (l.kind == TxKind.expense && l.categoryId != null) {
      byCat.putIfAbsent(l.categoryId!, () => []).add(l.base.minor);
    }
  }
  for (final l in recent) {
    if (l.kind != TxKind.expense || l.categoryId == null) continue;
    final samples = byCat[l.categoryId!];
    if (samples == null || samples.length < 5) continue;
    if (l.base.minor > _median(samples) * 3) {
      out.add(
        ReviewFinding(kind: 'unusual', lines: [l], categoryId: l.categoryId),
      );
    }
  }
  final unc = recent
      .where(
        (l) =>
            (l.kind == TxKind.expense || l.kind == TxKind.income) &&
            l.categoryId == null,
      )
      .toList();
  if (unc.isNotEmpty) out.add(ReviewFinding(kind: 'uncategorized', lines: unc));
  return out;
}

/// Categories whose spending this period is above [percent]% of their
/// average over the previous periods (needs 2+ previous periods).
List<(String categoryId, Money now, Money average)> spendingSpikes({
  required Map<String, int> current,
  required List<Map<String, int>> previous,
  required Currency base,
  int percent = 150,
  int minimumMinor = 10000,
}) {
  if (previous.length < 2) return const [];
  final out = <(String, Money, Money)>[];
  for (final e in current.entries) {
    final avg =
        (previous.fold<int>(0, (a, m) => a + (m[e.key] ?? 0)) / previous.length)
            .round();
    if (avg <= 0 || e.value < minimumMinor) continue;
    if (e.value * 100 > avg * percent) {
      out.add((e.key, Money(e.value, base), Money(avg, base)));
    }
  }
  out.sort((a, b) => b.$2.minor.compareTo(a.$2.minor));
  return out;
}
