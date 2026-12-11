import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/services.dart';
import 'package:mizan/data/backup/auto_backup.dart';
import 'package:mizan/data/backup/backup_service.dart';
import 'package:mizan/data/models.dart';
import 'package:mizan/security/vault_crypto.dart';
import 'package:mizan_core/mizan_core.dart';

import 'helpers.dart';

void main() {
  late VaultCrypto crypto;
  late Directory dir;
  setUpAll(() async => crypto = await VaultCrypto.create());
  setUp(() async => dir = await Directory.systemTemp.createTemp('mizan-auto'));
  tearDown(() async => dir.delete(recursive: true));

  AutoBackup auto(AppServices s, DateTime Function() clock) => AutoBackup(
        // Light Argon2id limits keep tests fast; the app uses stronger ones.
        service: BackupService(s.db, crypto, opsLimit: 1, memLimit: 8 * 1024 * 1024),
        keyStore: s.keyStore,
        settings: s.settings,
        directory: dir,
        clock: clock,
      );

  test('one backup a day, only the newest 7 are kept', () async {
    final s = await testServices();
    var now = DateTime.utc(2026, 1, 1, 9);
    final a = auto(s, () => now);
    expect(await a.runIfDue(), isNotNull);
    now = now.add(const Duration(hours: 2));
    expect(await a.runIfDue(), isNull, reason: 'not due yet');
    for (var i = 0; i < 9; i++) {
      now = now.add(const Duration(days: 1));
      expect(await a.runIfDue(), isNotNull);
    }
    final files = await a.list();
    expect(files, hasLength(7));
    expect(AutoBackup.createdAt(files.first), now);
    expect(dir.listSync().where((f) => f.path.endsWith('.tmp')), isEmpty);
  });

  test('restores what was saved; files are encrypted', () async {
    final s = await testServices();
    final a = auto(s, DateTime.now);
    await s.accounts.create(name: 'Savings box', type: AccountType.cash, openingBalance: const Money(7000, Currencies.egp));
    final file = await a.runNow();
    expect(String.fromCharCodes(await file.readAsBytes()).contains('Savings box'), isFalse);

    final acc = (await s.accounts.watchAll().first).single;
    await s.accounts.setArchived(acc.id, true);
    expect(await s.accounts.watchAll().first, isEmpty);
    await a.restore(file);
    final restored = await s.accounts.watchAll().first;
    expect(restored.single.name, 'Savings box');
  });

  test('turning it off stops automatic backups', () async {
    final s = await testServices();
    final a = auto(s, DateTime.now);
    await a.setEnabled(false);
    expect(await a.enabled(), isFalse);
    expect(await a.runIfDue(), isNull);
    expect(await a.list(), isEmpty);
  });
}
