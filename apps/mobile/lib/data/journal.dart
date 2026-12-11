import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:mizan_core/mizan_core.dart';

import 'db/database.dart';
import 'sync_stamp.dart';

/// Records every change twice, inside the caller's database transaction:
/// in the sync outbox (Phase 6) and in the activity log (PRD §20).
class Journal {
  Journal(this.db, this.stamp, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final MizanDatabase db;
  final SyncStamp stamp;
  final DateTime Function() _clock;

  String get deviceId => stamp.deviceId;
  DateTime now() => _clock().toUtc();

  Future<Hlc> nextHlc() => stamp.next();

  Future<void> record({
    required String action,
    required String entity,
    required String entityId,
    required Hlc hlc,
    Map<String, Object?>? before,
    Map<String, Object?>? after,
    bool sync = true,
  }) async {
    if (sync) {
      await stamp.record(
        entity: entity,
        entityId: entityId,
        hlc: hlc,
        payload: {'action': action, 'id': entityId, ...?after},
      );
    }
    await db.into(db.activityLog).insert(
          ActivityLogCompanion.insert(
            id: newId(),
            at: now(),
            action: action,
            entity: entity,
            entityId: entityId,
            before: Value(before == null ? null : jsonEncode(before)),
            after: Value(after == null ? null : jsonEncode(after)),
          ),
        );
  }
}
