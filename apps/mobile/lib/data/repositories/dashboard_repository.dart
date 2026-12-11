import 'package:drift/drift.dart';

import '../db/database.dart';
import '../models.dart';

/// Stores which dashboard cards are shown and in what order.
class DashboardRepository {
  DashboardRepository(this._db);

  final MizanDatabase _db;

  static List<DashboardCardPref> get defaults =>
      [for (final card in DashboardCard.values) DashboardCardPref(card, visible: true)];

  Stream<List<DashboardCardPref>> watch() {
    final query = _db.select(_db.dashboardCards)..orderBy([(c) => OrderingTerm(expression: c.position)]);
    return query.watch().map(_merge);
  }

  Future<void> save(List<DashboardCardPref> prefs) {
    return _db.transaction(() async {
      await _db.delete(_db.dashboardCards).go();
      await _db.batch((batch) {
        batch.insertAll(_db.dashboardCards, [
          for (var i = 0; i < prefs.length; i++)
            DashboardCardsCompanion.insert(
              cardId: prefs[i].card.name,
              position: i,
              visible: Value(prefs[i].visible),
            ),
        ]);
      });
    });
  }

  Future<void> reset() => _db.delete(_db.dashboardCards).go();

  /// Applies saved rows over the defaults. Cards added in later versions
  /// appear at the end; unknown saved ids are ignored.
  static List<DashboardCardPref> _merge(List<DashboardCardRow> rows) {
    if (rows.isEmpty) return defaults;
    final byName = DashboardCard.values.asNameMap();
    final result = <DashboardCardPref>[];
    for (final row in rows) {
      final card = byName[row.cardId];
      if (card != null) result.add(DashboardCardPref(card, visible: row.visible));
    }
    for (final card in DashboardCard.values) {
      if (!result.any((p) => p.card == card)) result.add(DashboardCardPref(card, visible: true));
    }
    return result;
  }
}
