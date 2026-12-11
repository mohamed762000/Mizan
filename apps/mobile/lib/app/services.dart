import '../data/db/connection.dart';
import '../data/db/database.dart';
import '../data/db/key_store.dart';
import '../data/repositories/accounts_repository.dart';
import '../data/repositories/dashboard_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/sync_stamp.dart';
import '../security/biometrics.dart';
import '../security/pin_hasher.dart';

/// Everything the app needs at runtime, created once at startup.
class AppServices {
  AppServices({
    required this.db,
    required this.keyStore,
    required this.accounts,
    required this.settings,
    required this.dashboard,
    required this.initialSettings,
    required this.hasPin,
    required this.biometrics,
    required Future<PinHasher> Function() pinHasherFactory,
  }) : _pinHasherFactory = pinHasherFactory; // ignore: prefer_initializing_formals

  final MizanDatabase db;
  final KeyStore keyStore;
  final AccountsRepository accounts;
  final SettingsRepository settings;
  final DashboardRepository dashboard;
  final Map<String, String> initialSettings;
  final bool hasPin;
  final Biometrics biometrics;
  final Future<PinHasher> Function() _pinHasherFactory;

  Future<PinHasher>? _pinHasher;

  /// libsodium is only loaded when a PIN is set or checked.
  Future<PinHasher> pinHasher() => _pinHasher ??= _pinHasherFactory();

  /// Wires services around an opened [db]. Used by [bootstrap] and tests.
  static Future<AppServices> fromDatabase({
    required MizanDatabase db,
    required KeyStore keyStore,
    required String deviceId,
    required Biometrics biometrics,
    required Future<PinHasher> Function() pinHasherFactory,
  }) async {
    final settings = SettingsRepository(db);
    return AppServices(
      db: db,
      keyStore: keyStore,
      accounts: AccountsRepository(db, SyncStamp(db, deviceId)),
      settings: settings,
      dashboard: DashboardRepository(db),
      initialSettings: await settings.readAll(),
      hasPin: await keyStore.pinHash() != null,
      biometrics: biometrics,
      pinHasherFactory: pinHasherFactory,
    );
  }
}

/// Opens the encrypted database and loads settings before the first frame.
Future<AppServices> bootstrap() async {
  final keyStore = KeyStore();
  final key = await keyStore.databaseKey();
  final deviceId = await keyStore.deviceId();
  final db = MizanDatabase(await openEncryptedDatabase(key));
  return AppServices.fromDatabase(
    db: db,
    keyStore: keyStore,
    deviceId: deviceId,
    biometrics: DeviceBiometrics(),
    pinHasherFactory: SodiumPinHasher.create,
  );
}
