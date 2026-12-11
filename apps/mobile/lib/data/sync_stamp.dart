import 'dart:convert';

import 'package:mizan_core/mizan_core.dart';

import 'db/database.dart';

/// Stamps local changes with this device's id and clock, and queues them in
/// the outbox. Call [record] inside the same transaction as the change.
class SyncStamp {
  SyncStamp(this._db, this.deviceId, {int Function()? clock})
      : _now = clock ?? (() => DateTime.now().millisecondsSinceEpoch);

  static const _hlcKey = 'sync.hlc';

  final MizanDatabase _db;
  final String deviceId;
  final int Function() _now;

  Future<Hlc> next() async {
    final stored = await (_db.select(_db.appSettings)..where((s) => s.key.equals(_hlcKey)))
        .getSingleOrNull();
    final last = stored == null ? Hlc.zero(deviceId) : Hlc.parse(stored.value);
    final next = Hlc(last.millis, last.counter, deviceId).send(_now());
    await _db.into(_db.appSettings).insertOnConflictUpdate(
          AppSettingsCompanion.insert(key: _hlcKey, value: next.toString()),
        );
    return next;
  }

  Future<void> record({
    required String entity,
    required String entityId,
    required Hlc hlc,
    required Map<String, Object?> payload,
  }) {
    return _db.into(_db.syncOutbox).insert(
          SyncOutboxCompanion.insert(
            opId: newId(),
            entity: entity,
            entityId: entityId,
            hlc: hlc.toString(),
            payload: jsonEncode(payload),
            createdAt: DateTime.now().toUtc(),
          ),
        );
  }
}
