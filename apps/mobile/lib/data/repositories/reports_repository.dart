import 'package:drift/drift.dart';
import 'package:mizan_core/mizan_core.dart';

import '../db/database.dart';

/// Filters of the report builder (PRD §14).
class ReportFilter {
  const ReportFilter({this.accountIds = const {}, this.categoryIds = const {}, this.kinds = const {}});

  /// Empty means "all".
  final Set<String> accountIds;
  final Set<String> categoryIds;
  final Set<TxKind> kinds;

  bool get isEmpty => accountIds.isEmpty && categoryIds.isEmpty && kinds.isEmpty;

  Map<String, Object?> toJson() => {
        'accounts': accountIds.toList(),
        'categories': categoryIds.toList(),
        'kinds': kinds.map((k) => k.name).toList(),
      };

  factory ReportFilter.fromJson(Map<String, Object?> j) => ReportFilter(
        accountIds: {...(j['accounts'] as List? ?? const []).cast<String>()},
        categoryIds: {...(j['categories'] as List? ?? const []).cast<String>()},
        kinds: {
          for (final k in (j['kinds'] as List? ?? const []).cast<String>())
            if (TxKind.values.asNameMap()[k] != null) TxKind.values.byName(k),
        },
      );
}

/// Read-only queries for reports, search and reconciliation.
class ReportsRepository {
  ReportsRepository(this._db);
  final MizanDatabase _db;

  /// Report lines for `[range)`: one per category split, base currency.
  Future<List<ReportLine>> lines(DateRange range, Currency base, {ReportFilter filter = const ReportFilter()}) async {
    final rows = await _db.customSelect(
      'SELECT t.id AS id, t.kind AS kind, t.occurred_at AS at, t.description AS description, '
      's.category_id AS category_id, s.base_minor AS base_minor, '
      '(SELECT group_concat(p.account_id) FROM postings p WHERE p.transaction_id = t.id) AS accounts '
      'FROM transactions t JOIN splits s ON s.transaction_id = t.id '
      'WHERE t.deleted_at IS NULL AND t.occurred_at >= ? AND t.occurred_at < ?',
      variables: [Variable.withDateTime(range.start), Variable.withDateTime(range.end)],
      readsFrom: {_db.transactions, _db.splits, _db.postings},
    ).get();
    final out = <ReportLine>[];
    for (final r in rows) {
      final kind = TxKind.values.byName(r.read<String>('kind'));
      final accounts = (r.readNullable<String>('accounts') ?? '').split(',').where((a) => a.isNotEmpty).toList();
      final category = r.read<String>('category_id');
      if (filter.kinds.isNotEmpty && !filter.kinds.contains(kind)) continue;
      if (filter.categoryIds.isNotEmpty && !filter.categoryIds.contains(category)) continue;
      if (filter.accountIds.isNotEmpty && !accounts.any(filter.accountIds.contains)) continue;
      out.add(ReportLine(
        txId: r.read<String>('id'),
        kind: kind,
        date: r.read<DateTime>('at'),
        base: Money(r.read<int>('base_minor'), base),
        categoryId: category,
        payee: r.readNullable<String>('description'),
        accountIds: accounts,
      ));
    }
    return out;
  }

  /// Balance of base-currency accounts before [range.start] and the net
  /// change on each day of [range] (PRD §14 "balance trend").
  Future<(Money, Map<DateTime, int>)> balanceDeltas(DateRange range, Currency base, {Set<String> accountIds = const {}}) async {
    final accounts = await (_db.select(_db.accounts)
          ..where((a) => a.deletedAt.isNull() & a.currency.equals(base.code)))
        .get();
    final ids = {for (final a in accounts) if (accountIds.isEmpty || accountIds.contains(a.id)) a.id};
    var opening = 0;
    for (final a in accounts) {
      if (ids.contains(a.id)) opening += a.openingBalanceMinor;
    }
    if (ids.isEmpty) return (Money(opening, base), <DateTime, int>{});
    final rows = await _db.customSelect(
      'SELECT p.account_id AS account_id, p.delta_minor AS delta, t.occurred_at AS at '
      'FROM postings p JOIN transactions t ON t.id = p.transaction_id '
      'WHERE t.deleted_at IS NULL AND t.occurred_at < ?',
      variables: [Variable.withDateTime(range.end)],
      readsFrom: {_db.postings, _db.transactions},
    ).get();
    final daily = <DateTime, int>{};
    for (final r in rows) {
      if (!ids.contains(r.read<String>('account_id'))) continue;
      final at = r.read<DateTime>('at');
      final delta = r.read<int>('delta');
      if (at.isBefore(range.start)) {
        opening += delta;
      } else {
        final day = DateTime(at.year, at.month, at.day);
        daily[day] = (daily[day] ?? 0) + delta;
      }
    }
    return (Money(opening, base), daily);
  }

  /// Signed changes of one account in `[from, to]`, for reconciliation
  /// and duplicate checks during import.
  Future<List<LedgerLine>> ledgerLines(String accountId, Currency currency, DateTime from, DateTime to) async {
    final rows = await _db.customSelect(
      'SELECT t.id AS id, t.occurred_at AS at, t.description AS description, p.delta_minor AS delta '
      'FROM postings p JOIN transactions t ON t.id = p.transaction_id '
      'WHERE t.deleted_at IS NULL AND p.account_id = ? AND t.occurred_at >= ? AND t.occurred_at < ?',
      variables: [
        Variable.withString(accountId),
        Variable.withDateTime(from),
        Variable.withDateTime(DateTime(to.year, to.month, to.day + 1)),
      ],
      readsFrom: {_db.postings, _db.transactions},
    ).get();
    return [
      for (final r in rows)
        LedgerLine(
          txId: r.read<String>('id'),
          date: () {
            final d = r.read<DateTime>('at');
            return DateTime(d.year, d.month, d.day);
          }(),
          delta: Money(r.read<int>('delta'), currency),
          description: r.readNullable<String>('description') ?? '',
        ),
    ];
  }

  /// Balance of [accountId] at the end of [day] (inclusive).
  Future<int> balanceAt(String accountId, DateTime day) async {
    final a = await (_db.select(_db.accounts)..where((x) => x.id.equals(accountId))).getSingle();
    final row = await _db.customSelect(
      'SELECT COALESCE(SUM(p.delta_minor), 0) AS total FROM postings p JOIN transactions t ON t.id = p.transaction_id '
      'WHERE t.deleted_at IS NULL AND p.account_id = ? AND t.occurred_at < ?',
      variables: [Variable.withString(accountId), Variable.withDateTime(DateTime(day.year, day.month, day.day + 1))],
      readsFrom: {_db.postings, _db.transactions},
    ).getSingle();
    return a.openingBalanceMinor + row.read<int>('total');
  }
}
