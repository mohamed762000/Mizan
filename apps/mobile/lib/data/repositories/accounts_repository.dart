import 'package:drift/drift.dart';
import 'package:mizan_core/mizan_core.dart';

import '../db/database.dart';
import '../models.dart';
import '../journal.dart';

class AccountsRepository {
  AccountsRepository(this._db, this._journal);

  final MizanDatabase _db;
  final Journal _journal;

  Stream<List<Account>> watchAll({bool includeArchived = false}) {
    final query = _db.select(_db.accounts)
      ..where((a) => a.deletedAt.isNull())
      ..orderBy([(a) => OrderingTerm(expression: a.sortOrder), (a) => OrderingTerm(expression: a.createdAt)]);
    if (!includeArchived) query.where((a) => a.archived.equals(false));
    return query.watch().map((rows) => rows.map(_toModel).toList());
  }

  Future<int> countActive() async {
    final count = _db.accounts.id.count();
    final query = _db.selectOnly(_db.accounts)
      ..addColumns([count])
      ..where(_db.accounts.deletedAt.isNull() & _db.accounts.archived.equals(false));
    return (await query.getSingle()).read(count) ?? 0;
  }

  /// Creates an account and queues it for sync in one atomic transaction.
  Future<Account> create({
    required String name,
    required AccountType type,
    required Money openingBalance,
  }) async {
    final trimmed = TextSanitizer.clean(name, maxLength: TextSanitizer.nameMax) ?? '';
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'must not be empty');
    }
    return _db.transaction(() async {
      final id = newId();
      final now = _journal.now();
      final hlc = await _journal.nextHlc();
      final order = await countActive();
      await _db.into(_db.accounts).insert(
            AccountsCompanion.insert(
              id: id,
              createdAt: now,
              updatedAt: now,
              hlc: hlc.toString(),
              deviceId: _journal.deviceId,
              name: trimmed,
              type: type.name,
              currency: openingBalance.currency.code,
              openingBalanceMinor: Value(openingBalance.minor),
              sortOrder: Value(order),
            ),
          );
      await _journal.record(
        action: 'create',
        entity: 'account',
        entityId: id,
        hlc: hlc,
        after: {
          'name': trimmed,
          'type': type.name,
          'currency': openingBalance.currency.code,
          'opening_balance_minor': openingBalance.minor,
          'archived': false,
          'sort_order': order,
          'created_at': now.toIso8601String(),
        },
      );
      return Account(id: id, name: trimmed, type: type, openingBalance: openingBalance, archived: false);
    });
  }

  /// Renames an account or changes its type. The balance only changes
  /// through transactions and logged adjustments (PRD §26.9).
  Future<void> update(String id, {required String name, required AccountType type}) {
    final trimmed = TextSanitizer.clean(name, maxLength: TextSanitizer.nameMax) ?? '';
    if (trimmed.isEmpty) throw ArgumentError.value(name, 'name', 'must not be empty');
    return _db.transaction(() async {
      final row = await (_db.select(_db.accounts)..where((a) => a.id.equals(id))).getSingle();
      final hlc = await _journal.nextHlc();
      await (_db.update(_db.accounts)..where((a) => a.id.equals(id))).write(AccountsCompanion(
        name: Value(trimmed),
        type: Value(type.name),
        updatedAt: Value(_journal.now()),
        hlc: Value(hlc.toString()),
        version: Value(row.version + 1),
      ));
      await _journal.record(
        action: 'update',
        entity: 'account',
        entityId: id,
        hlc: hlc,
        before: {'name': row.name, 'type': row.type},
        after: {'name': trimmed, 'type': type.name},
      );
    });
  }

  /// Archiving hides an account from pickers but keeps its history and
  /// balance (PRD §30: accounts with transactions are never deleted).
  Future<void> setArchived(String id, bool archived) {
    return _db.transaction(() async {
      final hlc = await _journal.nextHlc();
      await (_db.update(_db.accounts)..where((a) => a.id.equals(id))).write(AccountsCompanion(
        archived: Value(archived),
        updatedAt: Value(_journal.now()),
        hlc: Value(hlc.toString()),
      ));
      await _journal.record(
        action: archived ? 'archive' : 'unarchive',
        entity: 'account',
        entityId: id,
        hlc: hlc,
        after: {'archived': archived},
      );
    });
  }

  static Account _toModel(AccountRow row) => Account(
        id: row.id,
        name: row.name,
        type: AccountType.values.asNameMap()[row.type] ?? AccountType.other,
        openingBalance: Money(row.openingBalanceMinor, Currencies.byCode(row.currency)),
        archived: row.archived,
      );
}
