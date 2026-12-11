import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/sync/supabase_transport.dart';
import '../data/sync/sync_engine.dart';
import '../data/sync/sync_transport.dart';
import '../security/vault_crypto.dart';
import 'providers.dart';

/// libsodium is loaded once, the first time backup or sync needs it.
final vaultCryptoProvider = Provider<Future<VaultCrypto>>((ref) => VaultCrypto.create());

final syncTransportProvider = Provider<SyncTransport>((ref) => SupabaseTransport());

final syncEngineProvider = Provider<SyncEngine>((ref) {
  final services = ref.watch(servicesProvider);
  return SyncEngine(
    db: services.db,
    keyStore: services.keyStore,
    stamp: services.journal.stamp,
    transport: ref.watch(syncTransportProvider),
    crypto: () => ref.read(vaultCryptoProvider),
  );
});

/// Whether this device belongs to a vault. Refresh after changes.
final syncStateProvider = FutureProvider.autoDispose<VaultState?>((ref) => ref.watch(syncEngineProvider).state());

final syncConflictsProvider = FutureProvider.autoDispose<List<SyncConflict>>((ref) => ref.watch(syncEngineProvider).conflicts());

/// Syncs in the background when the app opens or comes back, if sync is on.
/// Failures are quiet: data stays safe on the device and the next try
/// picks up where this one stopped.
Future<void> syncQuietly(SyncEngine engine) async {
  try {
    if (await engine.state() == null) return;
    await engine.sync();
  } on SyncException catch (e) {
    debugPrint('MIZAN background sync: $e');
  } catch (e) {
    debugPrint('MIZAN background sync: $e');
  }
}
