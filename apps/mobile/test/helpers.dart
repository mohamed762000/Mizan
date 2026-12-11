import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan/app/app.dart';
import 'package:mizan/app/providers.dart';
import 'package:mizan/app/sync_providers.dart';
import 'package:mizan/app/services.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/data/db/key_store.dart';
import 'package:mizan/security/biometrics.dart';
import 'package:mizan/security/pin_hasher.dart';

const testDbKey = 'test-key-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA';

MizanDatabase memoryDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  // SQLite3MultipleCiphers refuses keys on in-memory databases; encryption
  // itself is covered by the file-based tests in database_test.dart.
  return MizanDatabase(NativeDatabase.memory());
}

class MemoryKeyStore extends KeyStore {
  String? _pin;

  @override
  Future<String> databaseKey() async => testDbKey;

  @override
  Future<String> deviceId() async => 'test-device';

  @override
  Future<String?> pinHash() async => _pin;

  @override
  Future<void> setPinHash(String? hash) async => _pin = hash;

  final secrets = <String, String>{};

  @override
  Future<String?> secret(String name) async => secrets[name];

  @override
  Future<void> setSecret(String name, String? value) async =>
      value == null ? secrets.remove(name) : secrets[name] = value;
}

/// Not secure: only for tests, so they don't need native libsodium.
class FakePinHasher implements PinHasher {
  @override
  Future<String> hash(String pin) async => 'fake:$pin';

  @override
  Future<bool> verify(String pin, String hash) async => hash == 'fake:$pin';
}

class FakeBiometrics implements Biometrics {
  FakeBiometrics({this.available = false});

  final bool available;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate(String reason) async => available;
}

Future<AppServices> testServices({MizanDatabase? db, MemoryKeyStore? keyStore}) {
  return AppServices.fromDatabase(
    db: db ?? memoryDatabase(),
    keyStore: keyStore ?? MemoryKeyStore(),
    deviceId: 'test-device',
    biometrics: FakeBiometrics(),
    pinHasherFactory: () async => FakePinHasher(),
  );
}

Future<void> pumpApp(
  WidgetTester tester,
  AppServices services, {
  Size size = const Size(400, 860),
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        servicesProvider.overrideWithValue(services),
        autoBackupProvider.overrideWithValue(Future.value(null)),
        ...overrides,
      ],
      child: const MizanApp(),
    ),
  );
  await tester.pump();
  // Splash animation.
  await tester.pump(const Duration(milliseconds: 1200));
  await tester.pumpAndSettle();
}

/// Runs [body] while letting real async work (database isolates) complete.
Future<T> settle<T>(WidgetTester tester, Future<T> Function() body) async {
  final result = await tester.runAsync(body);
  await tester.pumpAndSettle();
  return result as T;
}

/// Unmounts the app (cancelling database streams) and closes [services].
/// The database must be closed outside the fake-async zone or it never
/// completes.
Future<void> disposeApp(WidgetTester tester, AppServices services) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
  await tester.runAsync(services.db.close);
}
