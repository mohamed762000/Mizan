import 'package:mizan_core/mizan_core.dart';

import 'db/database.dart';
import 'sync_stamp.dart';

/// Records every change in the sync outbox, inside the caller's database
/// transaction (Phase 6). The activity log was removed (ADR 0004).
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
  }
}
