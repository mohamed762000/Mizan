import 'package:drift/drift.dart';

import '../db/database.dart';
import '../models.dart';

class ActivityRepository {
  ActivityRepository(this._db);
  final MizanDatabase _db;

  Stream<List<ActivityEntry>> watch({int limit = 300}) {
    final q = _db.select(_db.activityLog)
      ..orderBy([(a) => OrderingTerm.desc(a.at)])
      ..limit(limit);
    return q.watch().map((rows) => [
          for (final r in rows)
            ActivityEntry(
              id: r.id,
              at: r.at,
              action: r.action,
              entity: r.entity,
              entityId: r.entityId,
              before: r.before,
              after: r.after,
            ),
        ]);
  }
}
