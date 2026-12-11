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
  dailyLimit,
  busy,
  refused,
  failed,
}

class CloudException implements Exception {
  const CloudException(this.error);
  final CloudError error;
  @override
  String toString() => 'CloudException($error)';
}

/// The only door to the network. Nothing calls it unless the user turns on
/// a cloud feature (AI advisor or sync). Identity is an anonymous Supabase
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

  /// Asks the advisor. [facts] must be the exact map the user previewed.
  Future<({String answer, int left})> ask({
    required String question,
    required Map<String, Object?> facts,
    required String language,
  }) async {
    final c = await signedIn();
    try {
      final r = await c.functions.invoke(
        'ai-advisor',
        body: {'question': question, 'facts': facts, 'language': language},
      );
      final data = r.data as Map<String, dynamic>;
      if (data['refused'] == true) {
        throw const CloudException(CloudError.refused);
      }
      return (
        answer: (data['answer'] as String?) ?? '',
        left: (data['left'] as num?)?.toInt() ?? 0,
      );
    } on FunctionException catch (e) {
      final code = e.details is Map ? (e.details as Map)['error'] : null;
      throw CloudException(switch ((e.status, code)) {
        (503, 'not_configured') => CloudError.notConfigured,
        (429, _) => CloudError.dailyLimit,
        (401, _) => CloudError.unauthorized,
        (503, _) => CloudError.busy,
        _ => CloudError.failed,
      });
    } on CloudException {
      rethrow;
    } catch (e) {
      debugPrint('MIZAN ask: $e');
      throw const CloudException(CloudError.offline);
    }
  }
}
