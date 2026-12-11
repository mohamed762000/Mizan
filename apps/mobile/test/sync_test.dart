import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/services.dart';
import 'package:mizan/data/models.dart';
import 'package:mizan/data/sync/sync_engine.dart';
import 'package:mizan/data/sync/sync_transport.dart';
import 'package:mizan/data/sync_stamp.dart';
import 'package:mizan/security/vault_crypto.dart';
import 'package:mizan_core/mizan_core.dart';

import 'fake_sync_server.dart';
import 'helpers.dart';

class Device {
  Device(this.services, this.keys, this.engine);
  final AppServices services;
  final MemoryKeyStore keys;
  final SyncEngine engine;

  Future<List<Tx>> txs() => services.transactions.watch(const TxFilter()).first;
}

void main() {
  late VaultCrypto crypto;
  setUpAll(() async => crypto = await VaultCrypto.create());

  Future<Device> device(FakeSyncServer server, String name) async {
    final keys = MemoryKeyStore();
    final db = memoryDatabase();
    final services = await AppServices.fromDatabase(
      db: db,
      keyStore: keys,
      deviceId: name,
      biometrics: FakeBiometrics(),
      pinHasherFactory: () async => FakePinHasher(),
    );
    final engine = SyncEngine(
      db: db,
      keyStore: keys,
      stamp: SyncStamp(db, name),
      transport: server.as('user-$name'),
      crypto: () async => crypto,
    );
    return Device(services, keys, engine);
  }

  Future<String> expense(Device d, String accountId, int minor, String text) async {
    final food = (await d.services.categories.all()).firstWhere((c) => c.systemKey == 'food');
    return d.services.transactions.save(
      TxInput(
        kind: TxKind.expense,
        amount: Money(minor, Currencies.egp),
        occurredAt: DateTime(2026, 5, 1),
        legs: [(accountId: accountId, share: Money(minor, Currencies.egp), accountAmount: null)],
        splits: [(categoryId: food.id, amount: Money(minor, Currencies.egp))],
        description: text,
      ),
      baseCurrency: Currencies.egp,
    );
  }

  Future<(Device, Device, String)> pairedPair(FakeSyncServer server) async {
    final a = await device(server, 'a');
    final acc = await a.services.accounts.create(name: 'Bank', type: AccountType.bank, openingBalance: const Money(100000, Currencies.egp));
    await expense(a, acc.id, 2500, 'Taxi');
    final recovery = await a.engine.createVault();
    expect(recovery.replaceAll('-', ''), hasLength(54));
    await a.engine.sync();

    final b = await device(server, 'b');
    final session = await a.engine.startPairing();
    final codeOnB = await b.engine.joinPairing(session.qr);
    final check = await a.engine.pairingCheck(session.sessionId, session.secret);
    expect(check!.code, codeOnB, reason: 'both screens show the same check code');
    expect(await b.engine.finishPairing(), isFalse, reason: 'no keys before approval');
    await a.engine.approvePairing(session.sessionId, check.joinerPublicKey);
    expect(await b.engine.finishPairing(), isTrue);
    await b.engine.sync();
    return (a, b, recovery);
  }

  test('paired device receives data; the server only holds ciphertext', () async {
    final server = FakeSyncServer();
    final (a, b, _) = await pairedPair(server);
    final txs = await b.txs();
    expect(txs.single.description, 'Taxi');
    expect(txs.single.amount, const Money(2500, Currencies.egp));
    final totals = await b.services.transactions.watchPostingTotals().first;
    expect(totals.values.single, -2500);
    for (final op in server.ops) {
      expect(String.fromCharCodes(op.ct).contains('Taxi'), isFalse);
    }
    // Changes flow back the other way too.
    final acc = (await b.services.accounts.watchAll().first).single;
    await expense(b, acc.id, 700, 'Coffee');
    await b.engine.sync();
    await a.engine.sync();
    expect((await a.txs()).map((t) => t.description), containsAll(['Taxi', 'Coffee']));
  });

  test('a wrong pairing code is refused', () async {
    final server = FakeSyncServer();
    final a = await device(server, 'a');
    await a.engine.createVault();
    final b = await device(server, 'b');
    final session = await a.engine.startPairing();
    final forged = session.qr.replaceRange(session.qr.length - 6, session.qr.length - 2, 'AAAA');
    await expectLater(b.engine.joinPairing(forged), throwsA(isA<SyncException>()));
    await expectLater(b.engine.joinPairing('hello'), throwsA(isA<SyncException>()));
  });

  test('same transaction edited on two devices becomes a conflict to resolve', () async {
    final server = FakeSyncServer();
    final (a, b, _) = await pairedPair(server);
    final onA = (await a.txs()).single;
    final onB = (await b.txs()).single;

    Future<void> rename(Device d, Tx t, String text) async {
      final food = (await d.services.categories.all()).firstWhere((c) => c.systemKey == 'food');
      await d.services.transactions.save(
        TxInput(
          id: t.id,
          kind: TxKind.expense,
          amount: t.amount,
          occurredAt: t.occurredAt,
          legs: [(accountId: t.legs.single.accountId, share: t.amount, accountAmount: null)],
          splits: [(categoryId: food.id, amount: t.amount)],
          description: text,
        ),
        baseCurrency: Currencies.egp,
      );
    }

    await rename(a, onA, 'Taxi to work');
    await rename(b, onB, 'Taxi home');
    await a.engine.sync();
    await b.engine.sync();
    final conflicts = await b.engine.conflicts();
    expect(conflicts, hasLength(1));
    expect((await b.txs()).single.description, 'Taxi home', reason: 'nothing is overwritten silently');

    await b.engine.resolve(conflicts.single, keepMine: false);
    expect((await b.txs()).single.description, 'Taxi to work');
    expect(await b.engine.conflicts(), isEmpty);
  });

  test('removed device loses access; recovery key restores on a new device', () async {
    final server = FakeSyncServer();
    final (a, b, recovery) = await pairedPair(server);
    await a.engine.revoke('user-b');
    expect(server.vaults.values.single.epoch, 2);
    await expectLater(b.engine.sync(), throwsA(isA<SyncException>()));
    expect(await b.engine.state(), isNull);

    // New data after the rotation uses the new key.
    final acc = (await a.services.accounts.watchAll().first).single;
    await expense(a, acc.id, 900, 'Lunch');
    await a.engine.sync();
    expect(server.ops.last.epoch, 2);

    final c = await device(server, 'c');
    await expectLater(c.engine.recover('0000-0000'), throwsA(isA<SyncException>()));
    await c.engine.recover(recovery);
    await c.engine.sync();
    expect((await c.txs()).map((t) => t.description), containsAll(['Taxi', 'Lunch']));
  });

  test('deleting cloud data removes the vault and keeps local data', () async {
    final server = FakeSyncServer();
    final (a, _, _) = await pairedPair(server);
    await a.engine.deleteCloudData();
    expect(server.ops, isEmpty);
    expect(server.vaults, isEmpty);
    expect(await a.engine.state(), isNull);
    expect(await a.txs(), hasLength(1));
  });
}
