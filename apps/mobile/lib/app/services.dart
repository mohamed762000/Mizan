import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/db/connection.dart';
import '../data/db/database.dart';
import '../data/db/key_store.dart';
import '../data/journal.dart';
import '../data/repositories/accounts_repository.dart';
import '../data/repositories/activity_repository.dart';
import '../data/repositories/planning_repository.dart';
import '../data/repositories/categories_repository.dart';
import '../data/repositories/rates_repository.dart';
import '../data/repositories/reports_repository.dart';
import '../data/repositories/transactions_repository.dart';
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
    required this.categories,
    required this.transactions,
    required this.rates,
    required this.activity,
    required this.journal,
    required this.planning,
    required this.reports,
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
  final CategoriesRepository categories;
  final TransactionsRepository transactions;
  final RatesRepository rates;
  final ActivityRepository activity;
  final Journal journal;
  final PlanningRepository planning;
  final ReportsRepository reports;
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
    final journal = Journal(db, SyncStamp(db, deviceId));
    final transactions = TransactionsRepository(db, journal);
    // Empty the trash of items older than 30 days (PRD §20), after startup
    // so it never delays the first screen.
    unawaited(transactions.purgeExpired().then((_) {}, onError: (Object e) => debugPrint('MIZAN purge: $e')));
    final (initialSettings, pinHash) = await (settings.readAll(), keyStore.pinHash()).wait;
    return AppServices(
      db: db,
      keyStore: keyStore,
      journal: journal,
      accounts: AccountsRepository(db, journal),
      categories: CategoriesRepository(db, journal),
      transactions: transactions,
      rates: RatesRepository(db, journal),
      activity: ActivityRepository(db),
      planning: PlanningRepository(db, journal, transactions),
      reports: ReportsRepository(db),
      settings: settings,
      dashboard: DashboardRepository(db),
      initialSettings: initialSettings,
      hasPin: pinHash != null,
      biometrics: biometrics,
      pinHasherFactory: pinHasherFactory,
    );
  }
}

/// Opens the encrypted database and loads settings before the first frame.
Future<AppServices> bootstrap() async {
  final keyStore = KeyStore();
  final (key, deviceId) = await (keyStore.databaseKey(), keyStore.deviceId()).wait;
  final db = MizanDatabase(await openEncryptedDatabase(key));
  return AppServices.fromDatabase(
    db: db,
    keyStore: keyStore,
    deviceId: deviceId,
    biometrics: DeviceBiometrics(),
    pinHasherFactory: SodiumPinHasher.create,
  );
}
