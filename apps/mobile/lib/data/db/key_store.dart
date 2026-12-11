import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Device secrets kept in Android Keystore / Apple Keychain.
///
/// The database key never leaves this device: it is not synced and not part
/// of backups (Phase 0 §6.2).
class KeyStore {
  KeyStore([FlutterSecureStorage? storage]) : _storage = storage ?? _defaultStorage;

  static const _defaultStorage = FlutterSecureStorage(
    // Never wipe silently: losing this key would make the database unreadable.
    aOptions: AndroidOptions(resetOnError: false),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
      synchronizable: false,
    ),
  );

  static const _dbKey = 'mizan.db_key.v1';
  static const _deviceId = 'mizan.device_id.v1';
  static const _pinHash = 'mizan.pin_hash.v1';

  final FlutterSecureStorage _storage;

  Future<String> databaseKey() => _readOrCreate(_dbKey, () => _randomToken(32));

  Future<String> deviceId() => _readOrCreate(_deviceId, () => _randomToken(16));

  Future<String?> pinHash() => _storage.read(key: _pinHash);

  Future<void> setPinHash(String? hash) => hash == null
      ? _storage.delete(key: _pinHash)
      : _storage.write(key: _pinHash, value: hash);

  /// Other device secrets (sync vault keys). Never synced or backed up.
  Future<String?> secret(String name) => _storage.read(key: 'mizan.secret.$name');

  Future<void> setSecret(String name, String? value) => value == null
      ? _storage.delete(key: 'mizan.secret.$name')
      : _storage.write(key: 'mizan.secret.$name', value: value);

  Future<String> _readOrCreate(String key, String Function() create) async {
    final existing = await _storage.read(key: key);
    if (existing != null) return existing;
    final value = create();
    await _storage.write(key: key, value: value);
    return value;
  }

  static String _randomToken(int bytes) {
    final random = Random.secure();
    final data = List<int>.generate(bytes, (_) => random.nextInt(256));
    return base64Url.encode(data).replaceAll('=', '');
  }
}
