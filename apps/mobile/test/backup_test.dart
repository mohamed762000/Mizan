import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/services.dart';
import 'package:mizan/data/backup/backup_service.dart';
import 'package:mizan/data/models.dart';
import 'package:mizan/security/vault_crypto.dart';
import 'package:mizan_core/mizan_core.dart';

import 'helpers.dart';

/// One account and one categorized expense (fake data).
Future<AppServices> sample() async {
  final s = await testServices();
  final acc = await s.accounts.create(name: 'Wallet', type: AccountType.cash, openingBalance: const Money(50000, Currencies.egp));
  final food = (await s.categories.all()).firstWhere((c) => c.systemKey == 'food');
  await s.transactions.save(
    TxInput(
      kind: TxKind.expense,
      amount: const Money(12345, Currencies.egp),
      occurredAt: DateTime(2026, 3, 4),
      legs: [(accountId: acc.id, share: const Money(12345, Currencies.egp), accountAmount: null)],
      splits: [(categoryId: food.id, amount: const Money(12345, Currencies.egp))],
      description: 'Groceries',
    ),
    baseCurrency: Currencies.egp,
  );
  await s.settings.write('sync.cursor', '42');
  return s;
}

void main() {
  late VaultCrypto crypto;
  setUpAll(() async => crypto = await VaultCrypto.create());

  // Light Argon2id limits keep tests fast; the app uses stronger ones.
  BackupService service(AppServices s) => BackupService(s.db, crypto, opsLimit: 1, memLimit: 8 * 1024 * 1024);

  test('backup restores every record on another device', () async {
    final a = await sample();
    final file = await service(a).create('correct horse 1');
    expect(String.fromCharCodes(file.sublist(0, 8)), 'MIZANBK1');
    // The plain text never appears in the file.
    expect(String.fromCharCodes(file).contains('Groceries'), isFalse);

    final b = await testServices();
    await b.settings.write('sync.cursor', '7');
    await service(b).restore(file, 'correct horse 1');
    final txs = await b.transactions.watch(const TxFilter()).first;
    expect(txs.single.description, 'Groceries');
    expect(txs.single.amount, const Money(12345, Currencies.egp));
    final totals = await b.transactions.watchPostingTotals().first;
    expect(totals.values.single, -12345);
    // Device sync state is not taken from the backup.
    expect((await b.settings.readAll())['sync.cursor'], '7');
  });

  test('wrong password and a changed file are refused, data stays', () async {
    final a = await sample();
    final file = await service(a).create('correct horse 1');
    final b = await testServices();
    await expectLater(service(b).restore(file, 'wrong password'), throwsA(isA<BackupException>().having((e) => e.reason, 'reason', 'password')));
    final changed = Uint8List.fromList(file)..[file.length - 5] ^= 1;
    await expectLater(service(b).restore(changed, 'correct horse 1'), throwsA(isA<BackupException>()));
    await expectLater(service(b).restore(Uint8List.fromList([1, 2, 3]), 'x'), throwsA(isA<BackupException>().having((e) => e.reason, 'reason', 'format')));
    expect(await b.transactions.watch(const TxFilter()).first, isEmpty);
  });

  test('short passwords are refused', () async {
    final a = await sample();
    await expectLater(service(a).create('short'), throwsA(isA<BackupException>()));
  });

  test('recovery key text round trip and typo detection', () {
    final key = crypto.randomBytes(32);
    Uint8List check(Uint8List k) => crypto.hash(k);
    final text = RecoveryKeyText.encode(key, check);
    expect(RecoveryKeyText.decode(text.toLowerCase(), check), key);
    final typo = text.replaceRange(0, 1, text[0] == 'A' ? 'B' : 'A');
    expect(RecoveryKeyText.decode(typo, check), isNull);
  });

  test('pairing check code matches on both sides and changes with the key', () {
    final secret = crypto.randomBytes(32);
    final (pk1, _) = crypto.newDeviceKeyPair();
    final (pk2, _) = crypto.newDeviceKeyPair();
    expect(crypto.pairingCheckCode(secret, pk1), crypto.pairingCheckCode(secret, pk1));
    expect(crypto.pairingCheckCode(secret, pk1), isNot(crypto.pairingCheckCode(secret, pk2)));
    expect(crypto.pairingCheckCode(secret, pk1), hasLength(6));
  });
}
