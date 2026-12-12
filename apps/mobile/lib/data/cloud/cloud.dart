import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app/env.dart';

/// Keeps the Supabase session in the platform keychain/keystore rather than
/// plain preferences.
class SecureSessionStorage extends LocalStorage {
  const SecureSessionStorage();
  static const _key = 'mizan.supabase.session';
  static const _storage = FlutterSecureStorage();

  @override
  Future<void> initialize() async {}
  @override
  Future<bool> hasAccessToken() async =>
      (await _storage.read(key: _key)) != null;
  @override
  Future<String?> accessToken() => _storage.read(key: _key);
  @override
  Future<void> removePersistedSession() => _storage.delete(key: _key);
  @override
  Future<void> persistSession(String persistSessionString) =>
      _storage.write(key: _key, value: persistSessionString);
}

enum CloudError {
  notConfigured,
  offline,
  unauthorized,
}

class CloudException implements Exception {
  const CloudException(this.error);
  final CloudError error;
  @override
  String toString() => 'CloudException($error)';
}

/// The only door to the network. Nothing calls it unless the user turns on
/// a cloud feature (sync). Identity is an anonymous Supabase
/// user per device: no email or password (PRD §18).
class Cloud {
  Cloud._();
  static final instance = Cloud._();
  bool _ready = false;

  bool get available => Env.hasSupabase;

  Future<SupabaseClient> client() async {
    if (!available) throw const CloudException(CloudError.notConfigured);
    if (!_ready) {
      await Supabase.initialize(
        url: Env.supabaseUrl,
        publishableKey: Env.supabasePublishableKey,
        authOptions: const FlutterAuthClientOptions(
          localStorage: SecureSessionStorage(),
          detectSessionInUri: false,
        ),
      );
      _ready = true;
    }
    return Supabase.instance.client;
  }

  Future<SupabaseClient> signedIn() async {
    final c = await client();
    if (c.auth.currentSession == null) {
      try {
        await c.auth.signInAnonymously();
      } on AuthException catch (e) {
        debugPrint('MIZAN auth: ${e.message}');
        throw const CloudException(CloudError.unauthorized);
      } catch (e) {
        debugPrint('MIZAN auth: $e');
        throw const CloudException(CloudError.offline);
      }
    }
    return c;
  }
}
