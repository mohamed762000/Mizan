import 'dart:async';

import 'package:drift/drift.dart';
import 'package:mizan_core/mizan_core.dart';

import '../db/database.dart';
import '../journal.dart';
import '../models.dart';

/// Why a transaction change was refused, beyond the ledger rules.
enum TxError {
  accountMissing,
  accountArchived,
  parentMissing,
  periodClosed,
  linkedToBillOrDebt,
  parentInTrash,
  refundExceedsOriginal,
}

class TxException implements Exception {
  const TxException(this.error);
  final TxError error;

  @override
  String toString() => 'TxException(${error.name})';
}

/// Items stay in the trash this long before they are purged (PRD §20).
const trashRetention = Duration(days: 30);

/// Transactions, their postings and splits. Every write runs in one
/// database transaction together with the outbox and the activity log
/// (PRD §26.10).
class TransactionsRepository {
  TransactionsRepository(this._db, this._journal);

  final MizanDatabase _db;
  final Journal _journal;

  // ---------------------------------------------------------------- writes

  /// Creates or replaces a transaction. Returns its id.
  Future<String> save(TxInput input, {required Currency baseCurrency}) {
    return _db.transaction(() => saveInTransaction(input, baseCurrency: baseCurrency));
  }

  /// Same as [save], for callers that already opened a database transaction
  /// (bills, debts, recurring items).
  Future<String> saveInTransaction(TxInput input, {required Currency baseCurrency}) async {
    final existing = input.id == null ? null : await _row(input.id!);
    if (existing != null) await _ensureOpen(existing.occurredAt);
    await _ensureOpen(input.occurredAt);

    final legs = <DraftLeg>[];
    for (final leg in input.legs) {
      final account = await (_db.select(_db.accounts)..where((a) => a.id.equals(leg.accountId))).getSingleOrNull();
      if (account == null || account.deletedAt != null) throw const TxException(TxError.accountMissing);
      final alreadyUsed = existing != null &&
          (await (_db.select(_db.postings)
                    ..where((p) => p.transactionId.equals(existing.id) & p.accountId.equals(account.id)))
                  .get())
              .isNotEmpty;
      if (account.archived && !alreadyUsed) throw const TxException(TxError.accountArchived);
      legs.add(DraftLeg(
        accountId: leg.accountId,
        accountCurrency: Currencies.byCode(account.currency),
        share: leg.share,
        accountAmount: leg.accountAmount,
      ));
    }

    RefundContext? refund;
    if (input.kind == TxKind.refund) {
      refund = await _refundContext(input.parentId, excludeId: input.id);
    }

    final posted = Ledger.post(TransactionDraft(
      kind: input.kind,
      amount: input.amount,
      legs: legs,
      splits: [for (final s in input.splits) DraftSplit(s.categoryId, s.amount)],
      baseCurrency: baseCurrency,
      baseRate: input.amount.currency == baseCurrency ? null : input.rate,
      refund: refund,
    ));

    final id = input.id ?? newId();
    final now = _journal.now();
    final hlc = await _journal.nextHlc();
    final before = existing == null ? null : await _snapshot(existing.id);
    final rate = posted.baseRate;

    final companion = TransactionsCompanion(
      id: Value(id),
      createdAt: Value(existing?.createdAt ?? now),
      updatedAt: Value(now),
      hlc: Value(hlc.toString()),
      deviceId: Value(_journal.deviceId),
      version: Value((existing?.version ?? 0) + 1),
      kind: Value(input.kind.name),
      occurredAt: Value(input.occurredAt),
      currency: Value(input.amount.currency.code),
      amountMinor: Value(input.amount.minor),
      baseCurrency: Value(posted.baseAmount.currency.code),
      baseAmountMinor: Value(posted.baseAmount.minor),
      rate: Value(rate?.rate.toString()),
      rateSource: Value(rate?.source),
      rateAsOf: Value(rate?.asOf),
      description: Value(_clean(input.description)),
      note: Value(_clean(input.note)),
      necessity: Value(input.kind == TxKind.expense ? input.necessity?.name : null),
      parentId: Value(input.parentId),
      origin: Value(input.origin ?? existing?.origin),
    );
    await _db.into(_db.transactions).insertOnConflictUpdate(companion);
    await (_db.delete(_db.postings)..where((p) => p.transactionId.equals(id))).go();
    await (_db.delete(_db.splits)..where((s) => s.transactionId.equals(id))).go();
    for (final p in posted.postings) {
      await _db.into(_db.postings).insert(PostingsCompanion.insert(
            id: newId(),
            transactionId: id,
            accountId: p.accountId,
            shareMinor: p.share.minor,
            deltaMinor: p.delta.minor,
          ));
    }
    for (final s in posted.splits) {
      await _db.into(_db.splits).insert(SplitsCompanion.insert(
            id: newId(),
            transactionId: id,
            categoryId: s.categoryId,
            amountMinor: s.amount.minor,
            baseMinor: s.baseAmount.minor,
          ));
    }
    final after = await _snapshot(id);
    await _journal.record(
      action: existing == null ? 'create' : 'update',
      entity: 'transaction',
      entityId: id,
      hlc: hlc,
      before: before,
      after: after,
    );
    return id;
  }

  /// Saves an expense and, when [tip] is given, a linked tip expense paid
  /// from the first account, in one database transaction (PRD §6).
  Future<String> saveExpenseWithTip(TxInput input, Money? tip, {required Currency baseCurrency}) {
    return _db.transaction(() async {
      final id = await saveInTransaction(input, baseCurrency: baseCurrency);
      if (tip != null && tip.isPositive) {
        final leg = input.legs.first;
        final accountAmount = leg.accountAmount == null
            ? null
            : allocateProportionally(leg.accountAmount!, [leg.share.minor, tip.minor])[1];
        await saveInTransaction(
          TxInput(
            kind: TxKind.expense,
            amount: tip,
            occurredAt: input.occurredAt,
            legs: [(accountId: leg.accountId, share: tip, accountAmount: accountAmount)],
            splits: [(categoryId: 'sys.tips', amount: tip)],
            parentId: id,
            origin: 'tip',
            rate: input.rate,
            necessity: input.necessity,
          ),
          baseCurrency: baseCurrency,
        );
      }
      return id;
    });
  }

  /// Moves a transaction (and its refunds and tips) to the trash. Balances
  /// update at once because postings of trashed transactions are ignored.
  Future<void> delete(String id, {bool allowLinked = false}) {
    return _db.transaction(() => deleteInTransaction(id, allowLinked: allowLinked));
  }

  Future<void> deleteInTransaction(String id, {bool allowLinked = false}) async {
    final row = await _row(id);
    if (row == null || row.deletedAt != null) return;
    if (!allowLinked && const {'bill', 'installment'}.contains(row.origin)) {
      throw const TxException(TxError.linkedToBillOrDebt);
    }
    await _ensureOpen(row.occurredAt);
    final now = _journal.now();
    final children = await (_db.select(_db.transactions)
          ..where((t) => t.parentId.equals(id) & t.deletedAt.isNull()))
        .get();
    for (final r in [row, ...children]) {
      final hlc = await _journal.nextHlc();
      await (_db.update(_db.transactions)..where((t) => t.id.equals(r.id))).write(TransactionsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        hlc: Value(hlc.toString()),
        version: Value(r.version + 1),
      ));
      await _journal.record(action: 'delete', entity: 'transaction', entityId: r.id, hlc: hlc, before: await _snapshot(r.id));
    }
  }

  /// Restores a transaction from the trash with the children deleted with it.
  Future<void> restore(String id) {
    return _db.transaction(() async {
      final row = await _row(id);
      if (row == null || row.deletedAt == null) return;
      await _ensureOpen(row.occurredAt);
      if (row.parentId != null) {
        final parent = await _row(row.parentId!);
        if (parent == null || parent.deletedAt != null) throw const TxException(TxError.parentInTrash);
        if (row.kind == TxKind.refund.name) {
          final ctx = await _refundContext(row.parentId, excludeId: row.id);
          if (Money(row.amountMinor, ctx.originalAmount.currency) > ctx.refundable) {
            throw const TxException(TxError.refundExceedsOriginal);
          }
        }
      }
      final children = await (_db.select(_db.transactions)
            ..where((t) => t.parentId.equals(id) & t.deletedAt.equalsNullable(row.deletedAt)))
          .get();
      final now = _journal.now();
      for (final r in [row, ...children]) {
        final hlc = await _journal.nextHlc();
        await (_db.update(_db.transactions)..where((t) => t.id.equals(r.id))).write(TransactionsCompanion(
          deletedAt: const Value(null),
          updatedAt: Value(now),
          hlc: Value(hlc.toString()),
          version: Value(r.version + 1),
        ));
        await _journal.record(action: 'restore', entity: 'transaction', entityId: r.id, hlc: hlc, after: await _snapshot(r.id));
      }
    });
  }

  /// Deletes a trashed transaction for good.
  Future<void> purge(String id) {
    return _db.transaction(() async {
      final row = await _row(id);
      if (row == null || row.deletedAt == null) return;
      final children = await (_db.select(_db.transactions)..where((t) => t.parentId.equals(id))).get();
      for (final r in [...children, row]) {
        final hlc = await _journal.nextHlc();
        final snapshot = await _snapshot(r.id);
        await (_db.delete(_db.transactions)..where((t) => t.id.equals(r.id))).go();
        await _journal.record(action: 'purge', entity: 'transaction', entityId: r.id, hlc: hlc, before: snapshot);
      }
    });
  }

  /// Purges everything that has been in the trash longer than 30 days.
  Future<int> purgeExpired() async {
    final cutoff = _journal.now().subtract(trashRetention);
    final rows = await (_db.select(_db.transactions)
          ..where((t) => t.deletedAt.isSmallerThanValue(cutoff) & t.parentId.isNull()))
        .get();
    for (final r in rows) {
      await purge(r.id);
    }
    return rows.length;
  }

  // ----------------------------------------------------------------- reads

  Future<Tx?> byId(String id) async {
    final row = await _row(id);
    if (row == null) return null;
    return (await _hydrate([row])).single;
  }

  Stream<Tx?> watchById(String id) {
    final q = _db.select(_db.transactions)..where((t) => t.id.equals(id));
    return q.watch().asyncMap((rows) async => rows.isEmpty ? null : (await _hydrate(rows)).single);
  }

  /// Live transactions matching [filter], newest first.
  Stream<List<Tx>> watch(TxFilter filter, {int limit = 500}) {
    final q = _db.select(_db.transactions)..where((t) => t.deletedAt.isNull());
    if (filter.from != null) q.where((t) => t.occurredAt.isBiggerOrEqualValue(filter.from!));
    if (filter.to != null) q.where((t) => t.occurredAt.isSmallerThanValue(filter.to!));
    if (filter.kinds != null && filter.kinds!.isNotEmpty) {
      q.where((t) => t.kind.isIn(filter.kinds!.map((k) => k.name)));
    }
    final text = filter.query?.trim();
    if (text != null && text.isNotEmpty) {
      final like = '%${text.replaceAll('%', '').replaceAll('_', '')}%';
      q.where((t) => t.description.like(like) | t.note.like(like));
    }
    if (filter.accountId != null) {
      q.where((t) => t.id.isInQuery(_db.selectOnly(_db.postings)
        ..addColumns([_db.postings.transactionId])
        ..where(_db.postings.accountId.equals(filter.accountId!))));
    }
    if (filter.categoryId != null) {
      q.where((t) => t.id.isInQuery(_db.selectOnly(_db.splits)
        ..addColumns([_db.splits.transactionId])
        ..where(_db.splits.categoryId.equals(filter.categoryId!))));
    }
    q
      ..orderBy([(t) => OrderingTerm.desc(t.occurredAt), (t) => OrderingTerm.desc(t.createdAt)])
      ..limit(limit);
    return _watchHydrated(q);
  }

  /// Transactions in the trash, most recently deleted first.
  Stream<List<Tx>> watchTrash() {
    final q = _db.select(_db.transactions)
      ..where((t) => t.deletedAt.isNotNull())
      ..orderBy([(t) => OrderingTerm.desc(t.deletedAt)]);
    return _watchHydrated(q);
  }

  /// Refunds and tips attached to [parentId].
  Stream<List<Tx>> watchChildren(String parentId) {
    final q = _db.select(_db.transactions)
      ..where((t) => t.parentId.equals(parentId) & t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm(expression: t.occurredAt)]);
    return _watchHydrated(q);
  }

  /// Sum of postings per account, ignoring trashed transactions.
  Stream<Map<String, int>> watchPostingTotals() {
    return _db
        .customSelect(
          'SELECT p.account_id AS account_id, SUM(p.delta_minor) AS total '
          'FROM postings p JOIN transactions t ON t.id = p.transaction_id '
          'WHERE t.deleted_at IS NULL GROUP BY p.account_id',
          readsFrom: {_db.postings, _db.transactions},
        )
        .watch()
        .map((rows) => {for (final r in rows) r.read<String>('account_id'): r.read<int>('total')});
  }

  /// Totals per kind, in the base currency, for `[from, to)`.
  Stream<PeriodTotals> watchTotals(DateTime from, DateTime to, Currency base) {
    return _db
        .customSelect(
          'SELECT kind, SUM(base_amount_minor) AS total FROM transactions '
          'WHERE deleted_at IS NULL AND occurred_at >= ? AND occurred_at < ? GROUP BY kind',
          variables: [Variable.withDateTime(from), Variable.withDateTime(to)],
          readsFrom: {_db.transactions},
        )
        .watch()
        .map((rows) => PeriodTotals.of([
              for (final r in rows)
                ReportEntry(
                  kind: TxKind.values.byName(r.read<String>('kind')),
                  baseAmount: Money(r.read<int>('total'), base),
                  date: from,
                ),
            ], base));
  }

  /// Net spending per category (expenses minus refunds) for `[from, to)`,
  /// in the base currency.
  Future<Map<String, int>> categorySpending(DateTime from, DateTime to) async {
    final rows = await _categoryQuery(from, to).get();
    return {for (final r in rows) r.read<String>('category_id'): r.read<int>('total')};
  }

  Stream<Map<String, int>> watchCategorySpending(DateTime from, DateTime to) => _categoryQuery(from, to)
      .watch()
      .map((rows) => {for (final r in rows) r.read<String>('category_id'): r.read<int>('total')});

  Selectable<QueryRow> _categoryQuery(DateTime from, DateTime to) => _db.customSelect(
        "SELECT s.category_id AS category_id, SUM(CASE WHEN t.kind = 'refund' THEN -s.base_minor ELSE s.base_minor END) AS total "
        'FROM splits s JOIN transactions t ON t.id = s.transaction_id '
        "WHERE t.deleted_at IS NULL AND t.kind IN ('expense', 'refund') AND t.occurred_at >= ? AND t.occurred_at < ? "
        'GROUP BY s.category_id',
        variables: [Variable.withDateTime(from), Variable.withDateTime(to)],
        readsFrom: {_db.splits, _db.transactions},
      );

  /// Base-currency expenses marked essential in `[from, to)` (PRD §10,
  /// emergency fund). Unmarked expenses are not counted.
  Future<int> essentialSpending(DateTime from, DateTime to) async {
    final row = await _db
        .customSelect(
          'SELECT COALESCE(SUM(base_amount_minor), 0) AS total FROM transactions '
          "WHERE deleted_at IS NULL AND kind = 'expense' AND necessity = 'essential' "
          'AND occurred_at >= ? AND occurred_at < ?',
          variables: [Variable.withDateTime(from), Variable.withDateTime(to)],
          readsFrom: {_db.transactions},
        )
        .getSingle();
    return row.read<int>('total');
  }

  /// What can still be refunded on [expenseId].
  Future<RefundContext> refundContext(String expenseId) => _refundContext(expenseId);

  // --------------------------------------------------------------- helpers

  Future<TxRow?> _row(String id) => (_db.select(_db.transactions)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<RefundContext> _refundContext(String? parentId, {String? excludeId}) async {
    if (parentId == null) throw const LedgerException(LedgerError.refundWithoutOriginal);
    final parent = await _row(parentId);
    if (parent == null || parent.deletedAt != null || parent.kind != TxKind.expense.name) {
      throw const TxException(TxError.parentMissing);
    }
    final currency = Currencies.byCode(parent.currency);
    final refunds = await (_db.select(_db.transactions)
          ..where((t) =>
              t.parentId.equals(parentId) & t.kind.equals(TxKind.refund.name) & t.deletedAt.isNull()))
        .get();
    var already = Money.zero(currency);
    for (final r in refunds) {
      if (r.id != excludeId) already += Money(r.amountMinor, currency);
    }
    final splits = await (_db.select(_db.splits)..where((s) => s.transactionId.equals(parentId))).get();
    return RefundContext(
      originalAmount: Money(parent.amountMinor, currency),
      alreadyRefunded: already,
      originalSplits: [for (final s in splits) DraftSplit(s.categoryId, Money(s.amountMinor, currency))],
    );
  }

  /// Refuses changes dated inside a closed financial period (PRD §20).
  Future<void> _ensureOpen(DateTime date) async {
    final closed = await (_db.select(_db.periodCloses)
          ..where((p) =>
              p.deletedAt.isNull() &
              p.reopenedAt.isNull() &
              p.periodStart.isSmallerOrEqualValue(date) &
              p.periodEnd.isBiggerThanValue(date))
          ..limit(1))
        .get();
    if (closed.isNotEmpty) throw const TxException(TxError.periodClosed);
  }

  Stream<List<Tx>> _watchHydrated(SimpleSelectStatement<$TransactionsTable, TxRow> q) {
    // Re-run when postings or splits change too, not only the transactions.
    final trigger = _db.tableUpdates(TableUpdateQuery.onAllTables([_db.transactions, _db.postings, _db.splits]));
    late StreamController<List<Tx>> controller;
    StreamSubscription<void>? sub;
    var running = false;
    var again = false;
    Future<void> emit() async {
      if (running) {
        again = true;
        return;
      }
      running = true;
      try {
        do {
          again = false;
          final rows = await q.get();
          if (!controller.isClosed) controller.add(await _hydrate(rows));
        } while (again);
      } catch (e, s) {
        if (!controller.isClosed) controller.addError(e, s);
      } finally {
        running = false;
      }
    }

    controller = StreamController<List<Tx>>(
      onListen: () {
        emit();
        sub = trigger.listen((_) => emit());
      },
      onCancel: () => sub?.cancel(),
    );
    return controller.stream;
  }

  Future<List<Tx>> _hydrate(List<TxRow> rows) async {
    if (rows.isEmpty) return const [];
    final ids = rows.map((r) => r.id).toList();
    final postings = await (_db.select(_db.postings)..where((p) => p.transactionId.isIn(ids))).get();
    final splits = await (_db.select(_db.splits)..where((s) => s.transactionId.isIn(ids))).get();
    final accountIds = postings.map((p) => p.accountId).toSet();
    final accounts = await (_db.select(_db.accounts)..where((a) => a.id.isIn(accountIds))).get();
    final accountCurrency = {for (final a in accounts) a.id: Currencies.byCode(a.currency)};

    return [
      for (final r in rows)
        () {
          final currency = Currencies.byCode(r.currency);
          final base = Currencies.byCode(r.baseCurrency);
          return Tx(
            id: r.id,
            kind: TxKind.values.byName(r.kind),
            occurredAt: r.occurredAt,
            amount: Money(r.amountMinor, currency),
            baseAmount: Money(r.baseAmountMinor, base),
            legs: [
              for (final p in postings)
                if (p.transactionId == r.id)
                  TxLeg(
                    accountId: p.accountId,
                    share: Money(p.shareMinor, currency),
                    delta: Money(p.deltaMinor, accountCurrency[p.accountId] ?? currency),
                  ),
            ],
            splits: [
              for (final s in splits)
                if (s.transactionId == r.id)
                  TxSplit(
                    categoryId: s.categoryId,
                    amount: Money(s.amountMinor, currency),
                    baseAmount: Money(s.baseMinor, base),
                  ),
            ],
            rate: r.rate,
            rateSource: r.rateSource,
            rateAsOf: r.rateAsOf,
            description: r.description,
            note: r.note,
            necessity: r.necessity == null ? null : Necessity.values.asNameMap()[r.necessity],
            parentId: r.parentId,
            origin: r.origin,
            deletedAt: r.deletedAt,
            updatedAt: r.updatedAt,
          );
        }(),
    ];
  }

  Future<Map<String, Object?>> _snapshot(String id) async {
    final r = await _row(id);
    if (r == null) return {};
    final postings = await (_db.select(_db.postings)..where((p) => p.transactionId.equals(id))).get();
    final splits = await (_db.select(_db.splits)..where((s) => s.transactionId.equals(id))).get();
    return {
      'kind': r.kind,
      'occurred_at': r.occurredAt.toUtc().toIso8601String(),
      'currency': r.currency,
      'amount_minor': r.amountMinor,
      'base_currency': r.baseCurrency,
      'base_amount_minor': r.baseAmountMinor,
      'rate': r.rate,
      'rate_source': r.rateSource,
      'description': r.description,
      'note': r.note,
      'necessity': r.necessity,
      'parent_id': r.parentId,
      'origin': r.origin,
      'postings': [
        for (final p in postings) {'account_id': p.accountId, 'share_minor': p.shareMinor, 'delta_minor': p.deltaMinor},
      ],
      'splits': [
        for (final s in splits) {'category_id': s.categoryId, 'amount_minor': s.amountMinor, 'base_minor': s.baseMinor},
      ],
    };
  }

  static String? _clean(String? s) {
    final t = s?.trim();
    return t == null || t.isEmpty ? null : t;
  }
}
