import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';
import 'package:mizan_core/mizan_core.dart';

import '../db/database.dart';
import '../journal.dart';

/// Exchange rates (PRD §13). Only manual entry for now: online rates need a
/// provider (D7) behind the same interface.
class RatesRepository {
  RatesRepository(this._db, this._journal);

  final MizanDatabase _db;
  final Journal _journal;

  Stream<List<ExchangeRate>> watchAll() {
    final q = _db.select(_db.exchangeRates)
      ..where((r) => r.deletedAt.isNull())
      ..orderBy([(r) => OrderingTerm.desc(r.asOf)]);
    return q.watch().map((rows) => rows.map(_toModel).toList());
  }

  /// Latest known rate from [from] to [to], or its inverse.
  Future<ExchangeRate?> latest(Currency from, Currency to) async {
    if (from == to) return null;
    final rows = await (_db.select(_db.exchangeRates)
          ..where((r) =>
              r.deletedAt.isNull() &
              ((r.fromCurrency.equals(from.code) & r.toCurrency.equals(to.code)) |
                  (r.fromCurrency.equals(to.code) & r.toCurrency.equals(from.code))))
          ..orderBy([(r) => OrderingTerm.desc(r.asOf)])
          ..limit(1))
        .get();
    if (rows.isEmpty) return null;
    final rate = _toModel(rows.single);
    if (rate.from == from) return rate;
    final inverse = (Decimal.one / rate.rate).toDecimal(scaleOnInfinitePrecision: 10);
    return ExchangeRate(from: from, to: to, rate: inverse, source: rate.source, asOf: rate.asOf);
  }

  Future<void> addManual(Currency from, Currency to, Decimal rate) {
    if (from == to) throw ArgumentError('same currency');
    final model = ExchangeRate(from: from, to: to, rate: rate, source: 'manual', asOf: _journal.now());
    return _db.transaction(() async {
      final id = newId();
      final now = _journal.now();
      final hlc = await _journal.nextHlc();
      await _db.into(_db.exchangeRates).insert(ExchangeRatesCompanion.insert(
            id: id,
            createdAt: now,
            updatedAt: now,
            hlc: hlc.toString(),
            deviceId: _journal.deviceId,
            fromCurrency: from.code,
            toCurrency: to.code,
            rate: model.rate.toString(),
            source: 'manual',
            asOf: now,
          ));
      await _journal.record(
        action: 'create',
        entity: 'exchange_rate',
        entityId: id,
        hlc: hlc,
        after: {'from': from.code, 'to': to.code, 'rate': model.rate.toString(), 'source': 'manual'},
      );
    });
  }

  static ExchangeRate _toModel(RateRow r) => ExchangeRate(
        from: Currencies.byCode(r.fromCurrency),
        to: Currencies.byCode(r.toCurrency),
        rate: Decimal.parse(r.rate),
        source: r.source,
        asOf: r.asOf,
      );
}
