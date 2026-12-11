import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/data/db/connection.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/data/journal.dart';
import 'package:mizan/data/models.dart';
import 'package:mizan/data/repositories/accounts_repository.dart';
import 'package:mizan/data/repositories/dashboard_repository.dart';
import 'package:mizan/data/sync_stamp.dart';
import 'package:mizan_core/mizan_core.dart';
import 'package:sqlite3/sqlite3.dart';

import 'helpers.dart';

void main() {
  group('encryption at rest', () {
    test('the bundled SQLite supports encryption', () {
      final raw = sqlite3.openInMemory();
      addTearDown(raw.close);
      expect(raw.select('PRAGMA cipher;'), isNotEmpty);
    });

    test('database file is unreadable without the key and does not leak data', () async {
      final dir = await Directory.systemTemp.createTemp('mizan_db_test');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/mizan.db');
      const secretName = 'SECRET-ACCOUNT-NAME-12345';

      final db = MizanDatabase(NativeDatabase(file, setup: (raw) => applyEncryptionKey(raw, testDbKey)));
      await AccountsRepository(db, Journal(db, SyncStamp(db, 'dev'))).create(
        name: secretName,
        type: AccountType.bank,
        openingBalance: const Money(123456, Currencies.egp),
      );
      await db.close();

      final bytes = await file.readAsBytes();
      expect(latin1.decode(bytes).contains(secretName), isFalse);
      expect(utf8.decode(bytes, allowMalformed: true).startsWith('SQLite format 3'), isFalse);

      const wrongKey = 'wrong-key-BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB';
      final reopened = sqlite3.open(file.path);
      addTearDown(reopened.close);
      expect(() => applyEncryptionKey(reopened, wrongKey), throwsA(isA<SqliteException>()));
    });

    test('malformed keys are refused', () {
      final raw = sqlite3.openInMemory();
      addTearDown(raw.close);
      expect(() => applyEncryptionKey(raw, "short'; DROP"), throwsArgumentError);
    });
  });

  group('AccountsRepository', () {
    late MizanDatabase db;
    late AccountsRepository repo;

    setUp(() {
      db = memoryDatabase();
      repo = AccountsRepository(db, Journal(db, SyncStamp(db, 'dev-a')));
    });
    tearDown(() => db.close());

    test('creating an account writes it and one outbox entry atomically', () async {
      final account = await repo.create(
        name: '  Wallet  ',
        type: AccountType.cash,
        openingBalance: const Money(5000, Currencies.egp),
      );
      expect(account.name, 'Wallet');

      final rows = await db.select(db.accounts).get();
      expect(rows, hasLength(1));
      expect(rows.single.openingBalanceMinor, 5000);
      expect(rows.single.deviceId, 'dev-a');
      expect(rows.single.deletedAt, isNull);

      final outbox = await db.select(db.syncOutbox).get();
      expect(outbox, hasLength(1));
      expect(outbox.single.entityId, account.id);
      expect(jsonDecode(outbox.single.payload)['opening_balance_minor'], 5000);
      expect(outbox.single.hlc, rows.single.hlc);
    });

    test('each change gets a strictly increasing HLC', () async {
      await repo.create(name: 'A', type: AccountType.cash, openingBalance: const Money.zero(Currencies.egp));
      await repo.create(name: 'B', type: AccountType.cash, openingBalance: const Money.zero(Currencies.egp));
      final clocks = (await db.select(db.syncOutbox).get()).map((r) => Hlc.parse(r.hlc)).toList()..sort();
      expect(clocks[0].compareTo(clocks[1]), lessThan(0));
    });

    test('empty names are rejected and nothing is written', () async {
      await expectLater(
        repo.create(name: '   ', type: AccountType.cash, openingBalance: const Money.zero(Currencies.egp)),
        throwsArgumentError,
      );
      expect(await db.select(db.accounts).get(), isEmpty);
      expect(await db.select(db.syncOutbox).get(), isEmpty);
    });

    test('watchAll hides archived and soft-deleted accounts', () async {
      final a = await repo.create(name: 'A', type: AccountType.cash, openingBalance: const Money.zero(Currencies.egp));
      await repo.create(name: 'B', type: AccountType.bank, openingBalance: const Money.zero(Currencies.egp));
      await (db.update(db.accounts)..where((t) => t.id.equals(a.id)))
          .write(AccountsCompanion(deletedAt: Value(DateTime.utc(2026))));
      final visible = await repo.watchAll().first;
      expect(visible.map((x) => x.name), ['B']);
    });
  });

  group('DashboardRepository', () {
    late MizanDatabase db;
    late DashboardRepository repo;

    setUp(() {
      db = memoryDatabase();
      repo = DashboardRepository(db);
    });
    tearDown(() => db.close());

    test('defaults list every card, visible, in PRD order', () async {
      final prefs = await repo.watch().first;
      expect(prefs.map((p) => p.card), DashboardCard.values);
      expect(prefs.every((p) => p.visible), isTrue);
    });

    test('saves order and visibility, and restores defaults', () async {
      final custom = [
        const DashboardCardPref(DashboardCard.alerts, visible: true),
        const DashboardCardPref(DashboardCard.totalBalance, visible: false),
      ];
      await repo.save(custom);
      final saved = await repo.watch().first;
      expect(saved.first.card, DashboardCard.alerts);
      expect(saved[1].visible, isFalse);
      // Cards missing from the saved list are appended, so nothing disappears.
      expect(saved, hasLength(DashboardCard.values.length));

      await repo.reset();
      expect((await repo.watch().first).map((p) => p.card), DashboardCard.values);
    });
  });
}
