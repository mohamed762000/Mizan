import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_core/mizan_core.dart';

import '../data/models.dart';
import '../data/repositories/planning_repository.dart';
import 'providers.dart';

/// Streams and derived values for Phase 3 (budgets, goals, debts, bills,
/// recurring, period close). All figures come from the local engine.

final budgetsProvider = StreamProvider<List<Budget>>((ref) => ref.watch(servicesProvider).planning.watchBudgets());

final goalsProvider = StreamProvider<List<Goal>>((ref) => ref.watch(servicesProvider).planning.watchGoals());

final goalMovesProvider = StreamProvider.family<List<GoalMove>, String>(
  (ref, id) => ref.watch(servicesProvider).planning.watchGoalMoves(id),
);

final debtsProvider = StreamProvider<List<Debt>>((ref) => ref.watch(servicesProvider).planning.watchDebts());

final billsProvider = StreamProvider<List<Bill>>((ref) => ref.watch(servicesProvider).planning.watchBills());

final duesProvider = StreamProvider<List<BillDue>>((ref) => ref.watch(servicesProvider).planning.watchDues());

final recurrencesProvider = StreamProvider<List<Recurrence>>(
  (ref) => ref.watch(servicesProvider).planning.watchRecurrences(),
);

final closesProvider = StreamProvider<List<PeriodClose>>((ref) => ref.watch(servicesProvider).planning.watchCloses());

/// Net spending per category in [period], base currency minor units.
final categorySpendingProvider = StreamProvider.family<Map<String, int>, FinancialPeriod>(
  (ref, p) => ref.watch(servicesProvider).transactions.watchCategorySpending(p.start, p.end),
);

DateTime today() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

/// Weeks start on Saturday (common in Egypt and the Gulf).
DateTime startOfWeek(DateTime day) {
  final d = DateTime(day.year, day.month, day.day);
  final back = (d.weekday - DateTime.saturday) % 7;
  return DateTime(d.year, d.month, d.day - back);
}

/// Spending of today and of this week, for the daily / weekly limits.
final todayTotalsProvider = StreamProvider<PeriodTotals>((ref) {
  final base = ref.watch(settingsProvider.select((s) => s.baseCurrency));
  final d = today();
  return ref.watch(servicesProvider).transactions.watchTotals(d, DateTime(d.year, d.month, d.day + 1), base);
});

final weekTotalsProvider = StreamProvider<PeriodTotals>((ref) {
  final base = ref.watch(settingsProvider.select((s) => s.baseCurrency));
  final s = startOfWeek(today());
  return ref.watch(servicesProvider).transactions.watchTotals(s, DateTime(s.year, s.month, s.day + 7), base);
});

Budget? findBudget(List<Budget> all, String scope, [String? categoryId]) {
  for (final b in all) {
    if (b.scope == scope && b.categoryId == categoryId) return b;
  }
  return null;
}

/// Overall monthly budget status, or null when none is set.
final monthlyBudgetStatusProvider = Provider<BudgetStatus?>((ref) {
  final budgets = ref.watch(budgetsProvider).value;
  final period = ref.watch(currentPeriodProvider);
  final totals = ref.watch(periodTotalsProvider(period)).value;
  if (budgets == null || totals == null) return null;
  final b = findBudget(budgets, 'month');
  if (b == null) return null;
  return BudgetStatus(limit: b.amount, spent: totals.expenses);
});

/// Spendable money now: base-currency balances minus money set aside for
/// goals (D5: goals are earmarks, not separate accounts).
final spendableProvider = Provider<Money>((ref) {
  final base = ref.watch(settingsProvider.select((s) => s.baseCurrency));
  final accounts = ref.watch(accountsProvider).value ?? const <Account>[];
  final balances = ref.watch(balancesProvider);
  final goals = ref.watch(goalsProvider).value ?? const <Goal>[];
  var total = Money.zero(base);
  for (final a in accounts) {
    if (a.currency == base && !a.archived) total += balances[a.id] ?? a.openingBalance;
  }
  for (final g in goals) {
    if (!g.archived && g.saved.currency == base && g.saved.isPositive) total -= g.saved;
  }
  return total;
});

/// Commitments due from today up to [until] (inclusive), base currency
/// only. Each item has a stable key so nothing is counted twice.
List<Commitment> commitmentsUntil({
  required DateTime from,
  required DateTime until,
  required Currency base,
  required List<BillDue> dues,
  required List<Debt> debts,
  required List<Recurrence> recurrences,
  bool includeOverdue = true,
}) {
  final out = <Commitment>[];
  bool inRange(DateTime d) => !d.isAfter(until) && (includeOverdue || !d.isBefore(from));
  for (final due in dues) {
    if (due.status == 'due' && due.amount.currency == base && inRange(due.dueDate)) {
      out.add(Commitment('bill:${due.id}', 'bill', due.amount));
    }
  }
  for (final debt in debts) {
    if (debt.direction != DebtDirection.payable || debt.closed || debt.total.currency != base) continue;
    for (final i in debt.installments) {
      final left = i.amount - i.paid;
      if (!i.settled && i.dueDate != null && inRange(i.dueDate!) && left.isPositive) {
        out.add(Commitment('inst:${i.id}', 'installment', left));
      }
    }
  }
  for (final r in recurrences) {
    if (r.paused || r.kind != TxKind.expense || r.amount.currency != base) continue;
    final start = r.nextDate.isBefore(from) ? from : r.nextDate;
    final dates = Schedule.between(start, r.frequency, until, customDays: r.customDays, end: r.endDate, limit: 400);
    for (final d in dates) {
      out.add(Commitment('rec:${r.id}:${d.toIso8601String()}', 'recurring', r.amount));
    }
  }
  return out;
}

/// Commitments in the next 30 days, for "Can I buy it?".
final upcoming30Provider = Provider<Money>((ref) {
  final base = ref.watch(settingsProvider.select((s) => s.baseCurrency));
  final d = today();
  final items = commitmentsUntil(
    from: d,
    until: DateTime(d.year, d.month, d.day + 30),
    base: base,
    dues: ref.watch(duesProvider).value ?? const [],
    debts: ref.watch(debtsProvider).value ?? const [],
    recurrences: ref.watch(recurrencesProvider).value ?? const [],
  );
  return Money.sum(items.map((c) => c.amount), base);
});

/// Sum of what every active goal needs per month to finish on time.
final monthlyGoalNeedProvider = Provider<Money>((ref) {
  final base = ref.watch(settingsProvider.select((s) => s.baseCurrency));
  final goals = ref.watch(goalsProvider).value ?? const <Goal>[];
  var total = Money.zero(base);
  for (final g in goals) {
    if (g.archived || g.target.currency != base) continue;
    final need = GoalProgress(target: g.target, saved: g.saved, deadline: g.deadline).perMonth(today());
    if (need != null) total += need;
  }
  return total;
});

/// Expected income of the current period from recurring income, unless the
/// user typed their own (setting `plan.expected_income`).
final expectedIncomeOverrideProvider = NotifierProvider<ExpectedIncomeController, Money?>(ExpectedIncomeController.new);

class ExpectedIncomeController extends Notifier<Money?> {
  static const key = 'plan.expected_income';

  @override
  Money? build() {
    final base = ref.watch(settingsProvider.select((s) => s.baseCurrency));
    final raw = ref.read(servicesProvider).initialSettings[key];
    final minor = int.tryParse(raw ?? '');
    return minor == null ? null : Money(minor, base);
  }

  Future<void> set(Money? value) async {
    state = value;
    await ref.read(servicesProvider).settings.write(key, value == null ? '' : '${value.minor}');
  }
}

final monthlyPlanProvider = Provider<MonthlyPlan>((ref) {
  final base = ref.watch(settingsProvider.select((s) => s.baseCurrency));
  final period = ref.watch(currentPeriodProvider);
  final recurrences = ref.watch(recurrencesProvider).value ?? const <Recurrence>[];
  final last = period.end.subtract(const Duration(days: 1));
  var income = Money.zero(base);
  for (final r in recurrences) {
    if (r.paused || r.kind != TxKind.income || r.amount.currency != base) continue;
    final from = r.startDate.isAfter(period.start) ? r.startDate : period.start;
    // Count every occurrence of the period, including ones already recorded.
    final all = Schedule.between(r.startDate, r.frequency, last, customDays: r.customDays, end: r.endDate, limit: 2000);
    income += Money(r.amount.minor * all.where((d) => !d.isBefore(from)).length, base);
  }
  final override = ref.watch(expectedIncomeOverrideProvider);
  final commitments = commitmentsUntil(
    from: period.start,
    until: last,
    base: base,
    dues: ref.watch(duesProvider).value ?? const [],
    debts: ref.watch(debtsProvider).value ?? const [],
    recurrences: recurrences,
    includeOverdue: false,
  );
  final goalNeed = ref.watch(monthlyGoalNeedProvider);
  return MonthlyPlan(
    expectedIncome: override ?? income,
    commitments: [...commitments, if (goalNeed.isPositive) Commitment('goals', 'goal', goalNeed)],
  );
});

// ------------------------------------------------------------------ alerts

enum AlertKind { billDue, billOverdue, installmentDue, installmentOverdue, recurring, goalDone, emergencyLow, budget }

/// One computed alert for the notification center (PRD §21).
class AppAlert {
  const AppAlert({required this.kind, required this.name, required this.date, required this.route, this.amount, this.percent});
  final AlertKind kind;
  final String name;
  final DateTime date;
  final String route;
  final Money? amount;
  final int? percent;
}

final alertsProvider = Provider<List<AppAlert>>((ref) {
  final d = today();
  final out = <AppAlert>[];
  final bills = {for (final b in ref.watch(billsProvider).value ?? const <Bill>[]) b.id: b};
  for (final due in ref.watch(duesProvider).value ?? const <BillDue>[]) {
    final bill = bills[due.billId];
    if (due.status != 'due' || bill == null || !bill.active) continue;
    if (due.dueDate.isBefore(d)) {
      out.add(AppAlert(kind: AlertKind.billOverdue, name: bill.name, date: due.dueDate, route: '/budgets/bills/${bill.id}'));
    } else if (!due.dueDate.isAfter(DateTime(d.year, d.month, d.day + 7))) {
      out.add(AppAlert(kind: AlertKind.billDue, name: bill.name, date: due.dueDate, route: '/budgets/bills/${bill.id}'));
    }
  }
  for (final debt in ref.watch(debtsProvider).value ?? const <Debt>[]) {
    if (debt.closed) continue;
    final next = debt.nextInstallment;
    if (next?.dueDate == null) continue;
    final due = next!.dueDate!;
    if (due.isBefore(d)) {
      out.add(AppAlert(kind: AlertKind.installmentOverdue, name: debt.counterparty, date: due, route: '/debts/${debt.id}'));
    } else if (!due.isAfter(DateTime(d.year, d.month, d.day + debtReminderDays.first))) {
      out.add(AppAlert(
        kind: AlertKind.installmentDue,
        name: debt.counterparty,
        date: due,
        route: '/debts/${debt.id}',
        amount: next.amount - next.paid,
      ));
    }
  }
  for (final r in ref.watch(recurrencesProvider).value ?? const <Recurrence>[]) {
    if (r.paused) continue;
    final remindFrom = DateTime(r.nextDate.year, r.nextDate.month, r.nextDate.day - r.remindDaysBefore);
    if (!d.isBefore(remindFrom) && !r.nextDate.isBefore(d)) {
      out.add(AppAlert(kind: AlertKind.recurring, name: r.description ?? '', date: r.nextDate, route: '/budgets/recurring'));
    }
  }
  for (final g in ref.watch(goalsProvider).value ?? const <Goal>[]) {
    if (g.archived) continue;
    final p = GoalProgress(target: g.target, saved: g.saved, deadline: g.deadline);
    if (g.isEmergencyFund) {
      if (g.target.isPositive && p.percent < 50) {
        out.add(AppAlert(kind: AlertKind.emergencyLow, name: g.name, date: d, route: '/budgets/emergency', percent: p.percent));
      }
    } else if (p.done && g.target.isPositive) {
      out.add(AppAlert(kind: AlertKind.goalDone, name: g.name, date: d, route: '/budgets/goals'));
    }
  }
  final status = ref.watch(monthlyBudgetStatusProvider);
  if (status != null && status.reached.isNotEmpty) {
    out.add(AppAlert(kind: AlertKind.budget, name: '', date: d, route: '/budgets', percent: status.percent));
  }
  out.sort((a, b) => a.date.compareTo(b.date));
  return out;
});
