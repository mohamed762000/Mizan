import 'currency.dart';
import 'money.dart';
import 'smart_input.dart';

/// Which column of an imported sheet holds what (PRD §14 import, step 2).
final class ColumnMap {
  const ColumnMap({this.date, this.description, this.amount, this.debit, this.credit, this.category});
  final int? date;
  final int? description;

  /// One signed amount column (negative = money out).
  final int? amount;

  /// Or two columns: money out and money in.
  final int? debit;
  final int? credit;
  final int? category;

  bool get isUsable => date != null && (amount != null || debit != null || credit != null);

  ColumnMap copyWith({int? date, int? description, int? amount, int? debit, int? credit, int? category, bool clear = false}) =>
      ColumnMap(
        date: date ?? this.date,
        description: description ?? this.description,
        amount: clear ? amount : amount ?? this.amount,
        debit: clear ? debit : debit ?? this.debit,
        credit: clear ? credit : credit ?? this.credit,
        category: category ?? this.category,
      );

  /// Guesses columns from header names (Arabic and English).
  static ColumnMap guess(List<String> header) {
    int? find(List<String> words) {
      for (var i = 0; i < header.length; i++) {
        final h = header[i].toLowerCase().trim();
        if (words.any(h.contains)) return i;
      }
      return null;
    }

    return ColumnMap(
      date: find(['date', 'تاريخ', 'التاريخ']),
      description: find(['description', 'details', 'narrative', 'memo', 'payee', 'البيان', 'الوصف', 'تفاصيل', 'بيان']),
      amount: find(['amount', 'المبلغ', 'مبلغ', 'القيمة']),
      debit: find(['debit', 'withdraw', 'out', 'مدين', 'سحب', 'خصم']),
      credit: find(['credit', 'deposit', 'in ', 'دائن', 'إيداع', 'ايداع']),
      category: find(['category', 'التصنيف', 'تصنيف']),
    );
  }
}

/// One row read from a statement or import file.
final class StatementRow {
  const StatementRow({required this.index, required this.date, required this.amount, this.description = '', this.category});
  final int index;
  final DateTime date;

  /// Signed: negative means money out of the account.
  final Money amount;
  final String description;
  final String? category;

  /// Key used to spot the same row twice (PRD §14 step 4).
  String get dedupeKey =>
      '${date.year}-${date.month}-${date.day}|${amount.minor}|${description.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim()}';
}

/// A row that could not be read, with the reason, so the preview can show it.
final class RowError {
  const RowError(this.index, this.reason);
  final int index;

  /// `date` or `amount`.
  final String reason;
}

final class ParsedStatement {
  const ParsedStatement(this.rows, this.errors);
  final List<StatementRow> rows;
  final List<RowError> errors;
}

/// Reads a date in common bank formats: `2026-03-01`, `01/03/2026`
/// (day first), `1-3-26`, or an Excel serial day number.
DateTime? parseStatementDate(String raw, {bool dayFirst = true}) {
  final s = normalizeNumerals(raw).trim();
  if (s.isEmpty) return null;
  final iso = RegExp(r'^(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})').firstMatch(s);
  if (iso != null) {
    return _date(int.parse(iso.group(1)!), int.parse(iso.group(2)!), int.parse(iso.group(3)!));
  }
  final dmy = RegExp(r'^(\d{1,2})[-/.](\d{1,2})[-/.](\d{2,4})').firstMatch(s);
  if (dmy != null) {
    final a = int.parse(dmy.group(1)!);
    final b = int.parse(dmy.group(2)!);
    var y = int.parse(dmy.group(3)!);
    if (y < 100) y += 2000;
    return dayFirst || b > 12 ? _date(y, b, a) : _date(y, a, b);
  }
  final serial = double.tryParse(s);
  if (serial != null && serial > 20000 && serial < 80000) {
    // Excel counts days from 1899-12-30.
    final d = DateTime.utc(1899, 12, 30).add(Duration(days: serial.floor()));
    return DateTime(d.year, d.month, d.day);
  }
  return null;
}

DateTime? _date(int y, int m, int d) {
  if (m < 1 || m > 12 || d < 1 || d > 31) return null;
  final out = DateTime(y, m, d);
  return out.month == m ? out : null;
}

/// Reads an amount cell: `1,234.50`, `(120.00)` for negatives, `-50`,
/// Arabic digits, or a trailing `CR`/`DR`.
Money? parseStatementAmount(String raw, Currency currency) {
  var s = normalizeNumerals(raw).trim().toLowerCase();
  if (s.isEmpty) return null;
  var negative = false;
  if (s.startsWith('(') && s.endsWith(')')) {
    negative = true;
    s = s.substring(1, s.length - 1);
  }
  if (s.endsWith('dr')) {
    negative = true;
    s = s.substring(0, s.length - 2);
  } else if (s.endsWith('cr')) {
    s = s.substring(0, s.length - 2);
  }
  s = s.replaceAll(RegExp(r'[^0-9.\-]'), '');
  if (s.startsWith('-')) {
    negative = !negative;
    s = s.substring(1);
  }
  if (s.isEmpty) return null;
  try {
    final m = Money.parse(s, currency);
    return negative ? -m : m;
  } on InvalidAmountException {
    // More decimals than the currency allows: round half up on the text.
    final parts = s.split('.');
    if (parts.length != 2) return null;
    final digits = currency.minorDigits;
    final frac = parts[1].padRight(digits + 1, '0');
    var minor = int.tryParse(parts[0] + frac.substring(0, digits));
    if (minor == null) return null;
    if (int.parse(frac[digits]) >= 5) minor += 1;
    return Money(negative ? -minor : minor, currency);
  }
}

/// Turns sheet rows into statement rows. [skipHeader] drops the first row.
ParsedStatement readStatement(List<List<String>> table, ColumnMap map, Currency currency, {bool skipHeader = true, bool dayFirst = true}) {
  final rows = <StatementRow>[];
  final errors = <RowError>[];
  String cell(List<String> r, int? i) => i == null || i >= r.length ? '' : r[i];
  for (var i = skipHeader ? 1 : 0; i < table.length; i++) {
    final r = table[i];
    final date = parseStatementDate(cell(r, map.date), dayFirst: dayFirst);
    if (date == null) {
      errors.add(RowError(i, 'date'));
      continue;
    }
    Money? amount;
    if (map.amount != null) {
      amount = parseStatementAmount(cell(r, map.amount), currency);
    } else {
      final out = parseStatementAmount(cell(r, map.debit), currency);
      final inn = parseStatementAmount(cell(r, map.credit), currency);
      if (out != null || inn != null) {
        amount = (inn?.abs() ?? Money.zero(currency)) - (out?.abs() ?? Money.zero(currency));
      }
    }
    if (amount == null || amount.isZero) {
      errors.add(RowError(i, 'amount'));
      continue;
    }
    final category = cell(r, map.category).trim();
    rows.add(StatementRow(
      index: i,
      date: date,
      amount: amount,
      description: cell(r, map.description).trim(),
      category: category.isEmpty ? null : category,
    ));
  }
  return ParsedStatement(rows, errors);
}

/// An existing ledger line of one account, for duplicate checks and
/// reconciliation: signed delta on that account.
final class LedgerLine {
  const LedgerLine({required this.txId, required this.date, required this.delta, this.description = ''});
  final String txId;
  final DateTime date;
  final Money delta;
  final String description;
}

/// Result of matching a statement against the ledger (PRD §14).
final class Reconciliation {
  const Reconciliation({
    required this.matched,
    required this.missing,
    required this.extra,
    required this.duplicates,
    required this.difference,
  });

  /// Statement row index → ledger transaction id.
  final Map<int, String> matched;

  /// Statement rows with no ledger line: suggested to add.
  final List<StatementRow> missing;

  /// Ledger lines in the statement period with no statement row.
  final List<LedgerLine> extra;

  /// Ledger lines that look recorded twice (same amount, same day).
  final List<List<LedgerLine>> duplicates;

  /// Statement closing balance minus app balance (null when unknown).
  final Money? difference;

  bool get balanced => difference == null || difference!.isZero;
}

/// Matches each statement row to one ledger line with the same signed
/// amount within [days] days, closest date first. Each ledger line is used
/// once.
Reconciliation reconcile({
  required List<StatementRow> statement,
  required List<LedgerLine> ledger,
  Money? statementBalance,
  Money? appBalance,
  int days = 3,
}) {
  final used = <String>{};
  final matched = <int, String>{};
  final missing = <StatementRow>[];
  final sorted = [...statement]..sort((a, b) => a.date.compareTo(b.date));
  for (final row in sorted) {
    LedgerLine? best;
    var bestGap = days + 1;
    for (final l in ledger) {
      if (used.contains(l.txId) || l.delta != row.amount) continue;
      final gap = l.date.difference(row.date).inDays.abs();
      if (gap <= days && gap < bestGap) {
        best = l;
        bestGap = gap;
      }
    }
    if (best == null) {
      missing.add(row);
    } else {
      used.add(best.txId);
      matched[row.index] = best.txId;
    }
  }
  DateTime? first;
  DateTime? last;
  for (final r in statement) {
    if (first == null || r.date.isBefore(first)) first = r.date;
    if (last == null || r.date.isAfter(last)) last = r.date;
  }
  final extra = [
    if (first != null)
      for (final l in ledger)
        if (!used.contains(l.txId) && !l.date.isBefore(first) && !l.date.isAfter(last!)) l,
  ];
  final groups = <String, List<LedgerLine>>{};
  for (final l in ledger) {
    groups.putIfAbsent('${l.date.year}-${l.date.month}-${l.date.day}|${l.delta.minor}', () => []).add(l);
  }
  return Reconciliation(
    matched: matched,
    missing: missing,
    extra: extra,
    duplicates: [for (final g in groups.values) if (g.length > 1) g],
    difference: statementBalance == null || appBalance == null ? null : statementBalance - appBalance,
  );
}
