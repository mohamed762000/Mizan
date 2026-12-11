import 'package:mizan_core/mizan_core.dart';
import 'package:test/test.dart';

const egp = Currencies.egp;
Money e(int m) => Money(m, egp);

void main() {
  group('schedules', () {
    test('monthly keeps the anchor day and clamps to month end', () {
      final dates = Schedule.between(DateTime(2026, 1, 31), Frequency.monthly, DateTime(2026, 5, 31));
      expect(dates, [DateTime(2026, 1, 31), DateTime(2026, 2, 28), DateTime(2026, 3, 31), DateTime(2026, 4, 30), DateTime(2026, 5, 31)]);
    });

    test('weekly, quarterly, yearly, custom and end date', () {
      expect(Schedule.next(DateTime(2026, 12, 29), Frequency.weekly), DateTime(2027, 1, 5));
      expect(Schedule.next(DateTime(2026, 11, 30), Frequency.quarterly), DateTime(2027, 2, 28));
      expect(Schedule.next(DateTime(2028, 2, 29), Frequency.yearly), DateTime(2029, 2, 28));
      expect(Schedule.next(DateTime(2026, 1, 1), Frequency.custom, customDays: 10), DateTime(2026, 1, 11));
      expect(() => Schedule.next(DateTime(2026), Frequency.custom), throwsArgumentError);
      expect(
        Schedule.between(DateTime(2026, 1, 1), Frequency.daily, DateTime(2026, 1, 31), end: DateTime(2026, 1, 3)),
        hasLength(3),
      );
      expect(Schedule.between(DateTime(2026, 1, 1), Frequency.once, DateTime(2027)), [DateTime(2026, 1, 1)]);
    });
  });

  group('installments (PRD §8)', () {
    test('fixed installment: last one takes the remainder, total is exact', () {
      final plan = planInstallments(total: e(100000), installment: e(30000), firstDue: DateTime(2026, 1, 31));
      expect([for (final p in plan) p.amount], [e(30000), e(30000), e(30000), e(10000)]);
      expect(plan.last.dueDate, DateTime(2026, 4, 30));
      expect(Money.sum(plan.map((p) => p.amount), egp), e(100000));
    });

    test('count only: near-equal parts that add up', () {
      final plan = planInstallments(total: e(100000), count: 3);
      expect(Money.sum(plan.map((p) => p.amount), egp), e(100000));
      expect(plan.first.dueDate, isNull);
    });

    test('paying an installment reduces what is left, never below zero', () {
      expect(debtRemaining(e(100000), [e(30000)]), e(70000));
      expect(debtRemaining(e(100000), [e(60000), e(50000)]), e(0));
    });
  });

  group('budgets (PRD §10, §29)', () {
    test('alerts at 50, 80 and 100 percent exactly', () {
      expect(BudgetStatus(limit: e(1000), spent: e(499)).reached, isEmpty);
      expect(BudgetStatus(limit: e(1000), spent: e(500)).reached, [50]);
      expect(BudgetStatus(limit: e(1000), spent: e(800)).reached, [50, 80]);
      expect(BudgetStatus(limit: e(1000), spent: e(1000)).reached, [50, 80, 100]);
      expect(BudgetStatus(limit: e(1000), spent: e(1200)).remaining, e(-200));
      expect(BudgetStatus(limit: e(0), spent: e(10)).reached, isEmpty);
    });
  });

  group('goals and emergency fund', () {
    test('progress and amount needed per week and month', () {
      final g = GoalProgress(target: e(120000), saved: e(30000), deadline: DateTime(2026, 4, 1));
      expect(g.percent, 25);
      expect(g.remaining, e(90000));
      // 90 days left → 3 months of 30 days → 300.00 per month.
      expect(g.perMonth(DateTime(2026, 1, 1)), e(30000));
      // 13 weeks (rounded up) → 69.24 per week, rounded up.
      expect(g.perWeek(DateTime(2026, 1, 1)), e(6924));
      expect(GoalProgress(target: e(100), saved: e(150)).percent, 100);
      expect(GoalProgress(target: e(100), saved: e(100)).done, isTrue);
    });

    test('emergency target is months times essential spending', () {
      expect(emergencyTarget(e(500000), 6), e(3000000));
      expect(() => emergencyTarget(e(1), 4), throwsArgumentError);
      expect(averageMonthly([e(100), e(200), e(301)], e(0)), e(200));
      expect(averageMonthly([], e(0)), e(0));
    });
  });

  group('monthly plan', () {
    test('commitments are subtracted once, even if listed twice', () {
      final plan = MonthlyPlan(expectedIncome: e(1000000), commitments: [
        Commitment('bill:1', 'bill', e(50000)),
        Commitment('inst:1', 'installment', e(200000)),
        Commitment('bill:1', 'bill', e(50000)),
        Commitment('goal:1', 'goal', e(100000)),
      ]);
      expect(plan.committed, e(350000));
      expect(plan.available, e(650000));
      expect(plan.totalOf('bill'), e(50000));
    });
  });

  group('can I buy it?', () {
    test('yes when cash covers price and commitments', () {
      final r = canIBuy(price: e(10000), available: e(100000), upcoming: e(50000));
      expect(r.verdict, PurchaseVerdict.yes);
      expect(r.reasons, [PurchaseReason.affordable]);
      expect(r.cashAfterCommitments, e(40000));
    });

    test('no when commitments would not be covered', () {
      final r = canIBuy(price: e(60000), available: e(100000), upcoming: e(50000));
      expect(r.verdict, PurchaseVerdict.no);
      expect(r.reasons, contains(PurchaseReason.breaksCommitments));
      expect(canIBuy(price: e(200000), available: e(100000), upcoming: e(0)).reasons, contains(PurchaseReason.notEnoughCash));
    });

    test('careful when over budget or it delays goals', () {
      final r = canIBuy(price: e(10000), available: e(100000), upcoming: e(0), budgetRemaining: e(5000), monthlyGoalNeed: e(95000));
      expect(r.verdict, PurchaseVerdict.careful);
      expect(r.reasons, [PurchaseReason.overBudget, PurchaseReason.delaysGoals]);
    });
  });
}
