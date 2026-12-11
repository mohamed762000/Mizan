import 'ledger.dart';
import 'money.dart';
import 'currency.dart';

/// Report period presets (PRD §14).
enum ReportRange { day, week, month, year, custom }

/// A half-open date range `[start, end)`.
final class DateRange {
  const DateRange(this.start, this.end);
  final DateTime start;
  final DateTime end;

  int get days => end.difference(start).inDays;

  /// The range of the same length right before this one. Whole months and
  /// years step by calendar months and years.
  DateRange previous() {
    if (start.day == end.day && _monthsBetween(start, end) > 0) {
      final months = _monthsBetween(start, end);
      return DateRange(DateTime(start.year, start.month - months, start.day), start);
    }
    return DateRange(start.subtract(Duration(days: days)), start);
  }

  static int _monthsBetween(DateTime a, DateTime b) => (b.year - a.year) * 12 + b.month - a.month;

  /// The preset range containing [day]. Weeks start on Saturday; months on
  /// [monthStartDay] (1..28).
  static DateRange of(ReportRange range, DateTime day, {int monthStartDay = 1}) {
    final d = DateTime(day.year, day.month, day.day);
    return switch (range) {
      ReportRange.day => DateRange(d, DateTime(d.year, d.month, d.day + 1)),
      ReportRange.week => () {
          final back = (d.weekday - DateTime.saturday) % 7;
          final s = DateTime(d.year, d.month, d.day - back);
          return DateRange(s, DateTime(s.year, s.month, s.day + 7));
        }(),
      ReportRange.month => () {
          final p = FinancialPeriod.containing(d, monthStartDay);
          return DateRange(p.start, p.end);
        }(),
      ReportRange.year => DateRange(DateTime(d.year), DateTime(d.year + 1)),
      ReportRange.custom => DateRange(d, DateTime(d.year, d.month, d.day + 1)),
    };
  }

  @override
  bool operator ==(Object other) => other is DateRange && other.start == start && other.end == end;
  @override
  int get hashCode => Object.hash(start, end);
}

/// One transaction line as reports see it: base-currency amount, one
/// category share (a split transaction gives several lines).
final class ReportLine {
  const ReportLine({
    required this.txId,
    required this.kind,
    required this.date,
    required this.base,
    this.categoryId,
    this.payee,
    this.accountIds = const [],
  });
  final String txId;
  final TxKind kind;
  final DateTime date;

  /// Base-currency amount of this line, always positive.
  final Money base;
  final String? categoryId;
  final String? payee;
  final List<String> accountIds;
}

/// A named total, for top lists and chart bars.
final class Ranked {
  const Ranked(this.key, this.amount, this.share);
  final String key;
  final Money amount;

  /// Whole percent of the total, rounded down.
  final int share;
}

/// Totals and breakdowns of one period (PRD §14). Transfers and
/// adjustments are excluded; refunds reduce spending of their category.
final class PeriodReport {
  PeriodReport(this.range, List<ReportLine> lines, Currency base) : _base = base {
    var income = Money.zero(base);
    var expenses = Money.zero(base);
    final byCat = <String, int>{};
    final byPayee = <String, int>{};
    final incomeByCat = <String, int>{};
    for (final l in lines) {
      if (l.date.isBefore(range.start) || !l.date.isBefore(range.end)) continue;
      switch (l.kind) {
        case TxKind.expense:
          expenses += l.base;
          _add(byCat, l.categoryId, l.base.minor);
          _add(byPayee, _payee(l.payee), l.base.minor);
        case TxKind.refund:
          expenses -= l.base;
          _add(byCat, l.categoryId, -l.base.minor);
          _add(byPayee, _payee(l.payee), -l.base.minor);
        case TxKind.income:
          income += l.base;
          _add(incomeByCat, l.categoryId, l.base.minor);
        case TxKind.transfer:
        case TxKind.adjustment:
          break;
      }
    }
    this.income = income;
    this.expenses = expenses;
    topCategories = _rank(byCat, expenses.minor);
    topPayees = _rank(byPayee, expenses.minor);
    incomeCategories = _rank(incomeByCat, income.minor);
  }

  final DateRange range;
  final Currency _base;
  late final Money income;
  late final Money expenses;
  Money get net => income - expenses;

  /// Expense categories, largest first.
  late final List<Ranked> topCategories;

  /// Payees (descriptions), largest first.
  late final List<Ranked> topPayees;
  late final List<Ranked> incomeCategories;

  /// Percent of income kept (net / income), or null without income.
  int? get savingsRate => income.isPositive ? (net.minor * 100) ~/ income.minor : null;

  static String? _payee(String? p) {
    final t = p?.trim();
    return t == null || t.isEmpty ? null : t;
  }

  static void _add(Map<String, int> m, String? key, int v) {
    if (key == null) return;
    m[key] = (m[key] ?? 0) + v;
  }

  List<Ranked> _rank(Map<String, int> m, int total) {
    final items = m.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value != a.value ? b.value.compareTo(a.value) : a.key.compareTo(b.key));
    return [
      for (final e in items) Ranked(e.key, Money(e.value, _base), total <= 0 ? 0 : (e.value * 100) ~/ total),
    ];
  }
}

/// Income and expenses per bucket (day or month) across [range], for charts.
final class Bucket {
  const Bucket(this.start, this.income, this.expenses);
  final DateTime start;
  final Money income;
  final Money expenses;
  Money get net => income - expenses;
}

List<Bucket> bucketize(DateRange range, List<ReportLine> lines, Currency base, {required bool monthly}) {
  final starts = <DateTime>[];
  var d = range.start;
  while (d.isBefore(range.end) && starts.length < 400) {
    starts.add(d);
    d = monthly ? DateTime(d.year, d.month + 1, 1) : DateTime(d.year, d.month, d.day + 1);
  }
  if (monthly && starts.isNotEmpty) {
    // Align later buckets to calendar months.
    for (var i = 1; i < starts.length; i++) {
      starts[i] = DateTime(starts[i].year, starts[i].month, 1);
    }
  }
  final income = List<int>.filled(starts.length, 0);
  final expenses = List<int>.filled(starts.length, 0);
  for (final l in lines) {
    if (l.date.isBefore(range.start) || !l.date.isBefore(range.end)) continue;
    var i = starts.length - 1;
    while (i > 0 && l.date.isBefore(starts[i])) {
      i--;
    }
    switch (l.kind) {
      case TxKind.income:
        income[i] += l.base.minor;
      case TxKind.expense:
        expenses[i] += l.base.minor;
      case TxKind.refund:
        expenses[i] -= l.base.minor;
      case TxKind.transfer:
      case TxKind.adjustment:
        break;
    }
  }
  return [for (var i = 0; i < starts.length; i++) Bucket(starts[i], Money(income[i], base), Money(expenses[i], base))];
}

/// Change from [before] to [now] in whole percent, or null when [before]
/// is zero.
int? percentChange(Money before, Money now) =>
    before.isZero ? null : ((now.minor - before.minor) * 100) ~/ before.minor.abs();

/// Running balance after each day, from [opening] (balance before
/// [range.start]) and the daily net deltas.
List<(DateTime, Money)> balanceTrend(DateRange range, Money opening, Map<DateTime, int> dailyDelta) {
  final out = <(DateTime, Money)>[];
  var running = opening.minor;
  var d = range.start;
  while (d.isBefore(range.end) && out.length < 400) {
    running += dailyDelta[d] ?? 0;
    out.add((d, Money(running, opening.currency)));
    d = DateTime(d.year, d.month, d.day + 1);
  }
  return out;
}
