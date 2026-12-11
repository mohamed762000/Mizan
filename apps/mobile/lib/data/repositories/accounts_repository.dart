import 'package:drift/drift.dart';
import 'package:mizan_core/mizan_core.dart';

import '../db/database.dart';
import '../models.dart';
import '../sync_stamp.dart';

class AccountsRepository {
  AccountsRepository(this._db, this._stamp);

  final MizanDatabase _db;
  final SyncStamp _stamp;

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
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'must not be empty');
    }
    return _db.transaction(() async {
      final id = newId();
      final now = DateTime.now().toUtc();
      final hlc = await _stamp.next();
      final order = await countActive();
      await _db.into(_db.accounts).insert(
            AccountsCompanion.insert(
              id: id,
              createdAt: now,
              updatedAt: now,
              hlc: hlc.toString(),
              deviceId: _stamp.deviceId,
              name: trimmed,
              type: type.name,
              currency: openingBalance.currency.code,
              openingBalanceMinor: Value(openingBalance.minor),
              sortOrder: Value(order),
            ),
          );
      await _stamp.record(
        entity: 'account',
        entityId: id,
        hlc: hlc,
        payload: {
          'id': id,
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

  static Account _toModel(AccountRow row) => Account(
        id: row.id,
        name: row.name,
        type: AccountType.values.asNameMap()[row.type] ?? AccountType.other,
        openingBalance: Money(row.openingBalanceMinor, Currencies.byCode(row.currency)),
        archived: row.archived,
      );
}
