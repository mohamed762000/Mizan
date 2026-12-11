import 'allocation.dart';
import 'money.dart';

/// How often something repeats (PRD §7, §8, §9).
enum Frequency { daily, weekly, monthly, quarterly, semiannual, yearly, custom, once }

/// Date arithmetic for schedules. Monthly steps keep the anchor day and
/// clamp it to the month length: Jan 31 → Feb 28 → Mar 31.
abstract final class Schedule {
  static DateTime _date(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime _addMonths(DateTime from, int months, int anchorDay) {
    final y = from.year + ((from.month - 1 + months) ~/ 12);
    final m = (from.month - 1 + months) % 12 + 1;
    final last = DateTime(y, m + 1, 0).day;
    return DateTime(y, m, anchorDay > last ? last : anchorDay);
  }

  /// The date after [from], keeping [anchorDay] for month-based steps.
  static DateTime next(DateTime from, Frequency f, {int? customDays, int? anchorDay}) {
    final d = _date(from);
    final anchor = anchorDay ?? d.day;
    return switch (f) {
      Frequency.daily => DateTime(d.year, d.month, d.day + 1),
      Frequency.weekly => DateTime(d.year, d.month, d.day + 7),
      Frequency.monthly => _addMonths(d, 1, anchor),
      Frequency.quarterly => _addMonths(d, 3, anchor),
      Frequency.semiannual => _addMonths(d, 6, anchor),
      Frequency.yearly => _addMonths(d, 12, anchor),
      Frequency.custom => DateTime(d.year, d.month, d.day + _positive(customDays)),
      Frequency.once => throw StateError('a one-off item has no next date'),
    };
  }

  /// Every date from [start] (inclusive) up to [until] (inclusive), at most
  /// [limit] of them, optionally stopping at [end].
  static List<DateTime> between(
    DateTime start,
    Frequency f,
    DateTime until, {
    int? customDays,
    DateTime? end,
    int limit = 1000,
  }) {
    final out = <DateTime>[];
    var d = _date(start);
    final stop = end == null || _date(end).isAfter(_date(until)) ? _date(until) : _date(end);
    final anchor = d.day;
    while (!d.isAfter(stop) && out.length < limit) {
      out.add(d);
      if (f == Frequency.once) break;
      d = next(d, f, customDays: customDays, anchorDay: anchor);
    }
    return out;
  }

  static int _positive(int? days) {
    if (days == null || days < 1) throw ArgumentError.value(days, 'customDays', 'must be >= 1');
    return days;
  }
}

/// One scheduled installment.
final class PlannedInstallment {
  const PlannedInstallment(this.seq, this.dueDate, this.amount);
  final int seq;
  final DateTime? dueDate;
  final Money amount;
}

/// Splits a debt into installments that add up exactly to [total]
/// (PRD §8). With [installment] given, every installment has that amount
/// and the last one takes the rest; otherwise [count] near-equal parts.
List<PlannedInstallment> planInstallments({
  required Money total,
  int? count,
  Money? installment,
  DateTime? firstDue,
  Frequency frequency = Frequency.monthly,
  int? customDays,
}) {
  if (!total.isPositive) throw ArgumentError.value(total, 'total', 'must be positive');
  final List<Money> amounts;
  if (installment != null) {
    if (!installment.isPositive || installment.currency != total.currency) {
      throw ArgumentError.value(installment, 'installment');
    }
    final full = total.minor ~/ installment.minor;
    final rest = total.minor % installment.minor;
    amounts = [
      for (var i = 0; i < full; i++) installment,
      if (rest > 0) Money(rest, total.currency),
    ];
    if (count != null && count != amounts.length) {
      throw ArgumentError('count $count does not match ${amounts.length} installments of $installment');
    }
  } else {
    amounts = splitEvenly(total, count ?? 1);
  }
  var due = firstDue;
  final anchor = firstDue?.day;
  return [
    for (var i = 0; i < amounts.length; i++)
      () {
        final item = PlannedInstallment(i + 1, due, amounts[i]);
        if (due != null && frequency != Frequency.once) {
          due = Schedule.next(due!, frequency, customDays: customDays, anchorDay: anchor);
        }
        return item;
      }(),
  ];
}

/// Remaining amount of a debt: total minus what was paid, never below zero.
Money debtRemaining(Money total, Iterable<Money> payments) {
  final paid = Money.sum(payments, total.currency);
  final left = total - paid;
  return left.isNegative ? Money.zero(total.currency) : left;
}

/// Budget use for one period (PRD §10).
final class BudgetStatus {
  const BudgetStatus({required this.limit, required this.spent});

  final Money limit;

  /// Net spending (expenses minus refunds).
  final Money spent;

  Money get remaining => limit - spent;

  /// Whole percent used, rounded down (0 when the limit is zero).
  int get percent => limit.isZero ? 0 : (spent.minor * 100) ~/ limit.minor;

  /// Alert thresholds reached: 50, 80, 100.
  List<int> get reached => [for (final t in const [50, 80, 100]) if (limit.isPositive && spent.minor * 100 >= limit.minor * t) t];
}

/// Progress of a savings goal or the emergency fund (PRD §10).
final class GoalProgress {
  const GoalProgress({required this.target, required this.saved, this.deadline});

  final Money target;
  final Money saved;
  final DateTime? deadline;

  Money get remaining {
    final r = target - saved;
    return r.isNegative ? Money.zero(target.currency) : r;
  }

  int get percent => target.isZero ? 100 : ((saved.minor * 100) ~/ target.minor).clamp(0, 100);
  bool get done => !saved.isNegative && saved >= target;

  /// Amount to save per week to finish by [deadline], from [today].
  Money? perWeek(DateTime today) => _per(today, 7);

  /// Amount to save per month (30 days) to finish by [deadline].
  Money? perMonth(DateTime today) => _per(today, 30);

  Money? _per(DateTime today, int days) {
    if (deadline == null) return null;
    if (done) return Money.zero(target.currency);
    final left = DateTime(deadline!.year, deadline!.month, deadline!.day)
        .difference(DateTime(today.year, today.month, today.day))
        .inDays;
    final periods = left <= 0 ? 1 : (left + days - 1) ~/ days;
    // Round up so saving this much really reaches the target in time.
    final minor = (remaining.minor + periods - 1) ~/ periods;
    return Money(minor, target.currency);
  }
}

/// Emergency fund target: [months] (3, 6 or 12) times the average monthly
/// essential spending (PRD §10).
Money emergencyTarget(Money averageEssentialMonthly, int months) {
  if (!const {3, 6, 12}.contains(months)) throw ArgumentError.value(months, 'months', 'must be 3, 6 or 12');
  return Money(averageEssentialMonthly.minor * months, averageEssentialMonthly.currency);
}

/// Average of [monthlyTotals], rounded half up; zero when empty.
Money averageMonthly(List<Money> monthlyTotals, Money zero) {
  if (monthlyTotals.isEmpty) return zero;
  final sum = Money.sum(monthlyTotals, zero.currency);
  final n = monthlyTotals.length;
  return Money((sum.minor * 2 + n) ~/ (2 * n), zero.currency);
}

/// One commitment the plan subtracts (PRD §10). [key] identifies the
/// underlying item so it is never counted twice.
final class Commitment {
  const Commitment(this.key, this.kind, this.amount);
  final String key;

  /// bill, installment, recurring, goal, emergency.
  final String kind;
  final Money amount;
}

/// The monthly plan: expected income minus commitments.
final class MonthlyPlan {
  MonthlyPlan({required this.expectedIncome, required Iterable<Commitment> commitments}) {
    final seen = <String>{};
    for (final c in commitments) {
      if (seen.add(c.key)) _commitments.add(c);
    }
  }

  final Money expectedIncome;
  final List<Commitment> _commitments = [];

  List<Commitment> get commitments => List.unmodifiable(_commitments);

  Money get committed => Money.sum(_commitments.map((c) => c.amount), expectedIncome.currency);

  /// What is left to spend after all commitments.
  Money get available => expectedIncome - committed;

  Money totalOf(String kind) =>
      Money.sum(_commitments.where((c) => c.kind == kind).map((c) => c.amount), expectedIncome.currency);
}

enum PurchaseVerdict { yes, careful, no }

/// Why the "Can I buy it?" tool reached its verdict. Each reason carries
/// the numbers it is based on, so the screen can show them.
enum PurchaseReason {
  /// The price is more than the money available now.
  notEnoughCash,

  /// After buying, cash would not cover commitments due before next income.
  breaksCommitments,

  /// The price is more than what is left of this month's budget.
  overBudget,

  /// The purchase would delay savings goals.
  delaysGoals,

  /// Money is enough for the purchase and the commitments.
  affordable,
}

final class PurchaseCheck {
  const PurchaseCheck(this.verdict, this.reasons, {required this.cashAfter, required this.cashAfterCommitments});
  final PurchaseVerdict verdict;
  final List<PurchaseReason> reasons;
  final Money cashAfter;
  final Money cashAfterCommitments;
}

/// "Can I buy it?" (PRD §10). A deterministic local check: no AI, no
/// guessing. [available] is spendable money (balances minus earmarked
/// savings), [upcoming] the commitments due before the next income.
PurchaseCheck canIBuy({
  required Money price,
  required Money available,
  required Money upcoming,
  Money? budgetRemaining,
  Money? monthlyGoalNeed,
}) {
  if (!price.isPositive) throw ArgumentError.value(price, 'price', 'must be positive');
  final cashAfter = available - price;
  final afterCommitments = cashAfter - upcoming;
  final reasons = <PurchaseReason>[];
  if (cashAfter.isNegative) reasons.add(PurchaseReason.notEnoughCash);
  if (!cashAfter.isNegative && afterCommitments.isNegative) reasons.add(PurchaseReason.breaksCommitments);
  if (budgetRemaining != null && price > budgetRemaining) reasons.add(PurchaseReason.overBudget);
  if (monthlyGoalNeed != null && monthlyGoalNeed.isPositive && afterCommitments < monthlyGoalNeed) {
    reasons.add(PurchaseReason.delaysGoals);
  }
  final verdict = reasons.contains(PurchaseReason.notEnoughCash) || reasons.contains(PurchaseReason.breaksCommitments)
      ? PurchaseVerdict.no
      : reasons.isEmpty
          ? PurchaseVerdict.yes
          : PurchaseVerdict.careful;
  if (reasons.isEmpty) reasons.add(PurchaseReason.affordable);
  return PurchaseCheck(verdict, reasons, cashAfter: cashAfter, cashAfterCommitments: afterCommitments);
}

/// Reminder days before a due date (PRD §8: 7, 3 and 1 day, and overdue).
const debtReminderDays = [7, 3, 1];
