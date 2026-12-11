import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_core/mizan_core.dart';

import '../data/models.dart';
import 'providers.dart';

/// Everything the advisor shows; computed locally (PRD §11).
class Insights {
  const Insights({
    required this.base,
    required this.period,
    required this.history,
    required this.monthEnd,
    required this.scenarios,
    required this.health,
    required this.previousHealth,
    required this.liquid,
    required this.depletion,
    required this.review,
    required this.spikes,
    required this.currentByCategory,
  });
  final Currency base;
  final FinancialPeriod period;

  /// Full past periods, newest first, starting at the first one with data.
  final List<MonthSample> history;
  final MonthEndForecast monthEnd;
  final ScenarioForecast? scenarios;
  final HealthScore? health;
  final HealthScore? previousHealth;
  final Money liquid;
  final List<(Account, int)> depletion;
  final List<ReviewFinding> review;
  final List<(String, Money, Money)> spikes;
  final Map<String, int> currentByCategory;
}

Map<String, int> _byCategory(Iterable<ReportLine> lines) {
  final out = <String, int>{};
  for (final l in lines) {
    if (l.kind == TxKind.expense && l.categoryId != null) {
      out[l.categoryId!] = (out[l.categoryId!] ?? 0) + l.base.minor;
    }
  }
  return out;
}

final insightsProvider = FutureProvider.autoDispose<Insights>((ref) async {
  final services = ref.watch(servicesProvider);
  final base = ref.watch(settingsProvider.select((s) => s.baseCurrency));
  final startDay = ref.watch(settingsProvider.select((s) => s.monthStartDay));
  ref.watch(txListProvider);
  final accounts = ref.watch(accountsProvider).value ?? const <Account>[];
  final balances = ref.watch(balancesProvider);
  final now = DateTime.now();
  final current = FinancialPeriod.containing(now, startDay);

  final periods = <FinancialPeriod>[];
  var cursor = current;
  for (var i = 0; i < 6; i++) {
    cursor = FinancialPeriod.containing(
      cursor.start.subtract(const Duration(days: 1)),
      startDay,
    );
    periods.add(cursor);
  }
  final all = await services.reports.lines(
    DateRange(periods.last.start, current.end),
    base,
  );
  final samples = <MonthSample>[];
  final categoryHistory = <Map<String, int>>[];
  for (final p in periods) {
    final lines = [
      for (final l in all)
        if (!l.date.isBefore(p.start) && l.date.isBefore(p.end)) l,
    ];
    final r = PeriodReport(DateRange(p.start, p.end), lines, base);
    final debt = lines
        .where((l) => l.categoryId == 'sys.debt_payments')
        .fold<int>(0, (a, l) => a + l.base.minor);
    samples.add(
      MonthSample(
        start: p.start,
        income: r.income.minor,
        expenses: r.expenses.minor,
        essential: await services.transactions.essentialSpending(
          p.start,
          p.end,
        ),
        debtPayments: debt,
      ),
    );
    categoryHistory.add(_byCategory(lines));
  }
  // Drop the empty months before the user started recording.
  while (samples.isNotEmpty &&
      samples.last.income == 0 &&
      samples.last.expenses == 0) {
    samples.removeLast();
    categoryHistory.removeLast();
  }

  final currentLines = [
    for (final l in all)
      if (!l.date.isBefore(current.start)) l,
  ];
  final currentReport = PeriodReport(
    DateRange(current.start, current.end),
    currentLines,
    base,
  );

  var liquid = Money.zero(base);
  for (final a in accounts) {
    if (!a.archived && a.currency == base && a.type != AccountType.card) {
      liquid += balances[a.id] ?? a.openingBalance;
    }
  }

  final depletion = <(Account, int)>[];
  final ago = now.subtract(const Duration(days: 90));
  for (final a in accounts) {
    if (a.archived || a.type == AccountType.card) continue;
    final nowBal = await services.reports.balanceAt(a.id, now);
    final then = await services.reports.balanceAt(a.id, ago);
    final days = daysUntilEmpty(
      balanceMinor: nowBal,
      netChangeMinor: nowBal - then,
      overDays: 90,
    );
    if (days != null && days <= 120) depletion.add((a, days));
  }
  depletion.sort((x, y) => x.$2.compareTo(y.$2));

  return Insights(
    base: base,
    period: current,
    history: samples,
    monthEnd: forecastMonthEnd(
      period: current,
      today: now,
      spentSoFar: currentReport.expenses,
      history: samples,
    ),
    scenarios: scenarioForecast(balance: liquid, history: samples),
    health: healthScore(
      history: samples.take(3).toList(),
      liquidMinor: liquid.minor,
    ),
    previousHealth: samples.length > 3
        ? healthScore(
            history: samples.skip(1).take(3).toList(),
            liquidMinor: liquid.minor,
          )
        : null,
    liquid: liquid,
    depletion: depletion,
    review: smartReview(
      recent: currentLines,
      history: [
        for (final l in all)
          if (l.date.isBefore(current.start)) l,
      ],
      base: base,
    ),
    spikes: spendingSpikes(
      current: _byCategory(currentLines),
      previous: categoryHistory.take(3).toList(),
      base: base,
    ),
    currentByCategory: _byCategory(currentLines),
  );
});
