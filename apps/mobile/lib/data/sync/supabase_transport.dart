
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../cloud/cloud.dart';
import 'sync_transport.dart';

/// [SyncTransport] over Supabase. Every call goes through row-level
/// security or the security-definer functions in supabase/migrations.
class SupabaseTransport implements SyncTransport {
  SupabaseTransport([Cloud? cloud]) : _cloud = cloud ?? Cloud.instance;
  final Cloud _cloud;

  static String _hex(Uint8List b) =>
      '\\x${b.map((x) => x.toRadixString(16).padLeft(2, '0')).join()}';

  static Uint8List _bytes(Object? v) {
    final s = v! as String;
    final h = s.startsWith('\\x') ? s.substring(2) : s;
    return Uint8List.fromList([for (var i = 0; i < h.length; i += 2) int.parse(h.substring(i, i + 2), radix: 16)]);
  }

  Future<T> _run<T>(Future<T> Function(SupabaseClient c) body) async {
    try {
      return await body(await _cloud.signedIn());
    } on CloudException catch (e) {
      throw SyncException(switch (e.error) {
        CloudError.notConfigured => SyncFailure.notConfigured,
        CloudError.unauthorized => SyncFailure.unauthorized,
        _ => SyncFailure.offline,
      }, e);
    } on PostgrestException catch (e) {
      debugPrint('MIZAN sync: ${e.code} ${e.message}');
      throw SyncException(switch (e.code) {
        '28000' || '42501' || 'PGRST301' => SyncFailure.unauthorized,
        '22023' => SyncFailure.invalidCode,
        '23505' || '40001' => SyncFailure.conflict,
        _ => SyncFailure.failed,
      }, e);
    } on AuthException catch (e) {
      throw SyncException(SyncFailure.unauthorized, e);
    } on SyncException {
      rethrow;
    } catch (e) {
      debugPrint('MIZAN sync: $e');
      throw SyncException(SyncFailure.offline, e);
    }
  }

  @override
  Future<String> signIn() => _run((c) async => c.auth.currentUser!.id);

  @override
  Future<String> createVault({
    required Uint8List recoveryPublicKey,
    required Uint8List recoveryVerifier,
    required Uint8List devicePublicKey,
    required Uint8List deviceWrappedKey,
    required Uint8List recoveryWrappedKey,
  }) =>
      _run((c) async => await c.rpc('create_vault', params: {
            'recovery_public_key': _hex(recoveryPublicKey),
            'recovery_verifier': _hex(recoveryVerifier),
            'device_public_key': _hex(devicePublicKey),
            'device_wrapped_key': _hex(deviceWrappedKey),
            'recovery_wrapped_key': _hex(recoveryWrappedKey),
          }) as String);

  @override
  Future<List<WrappedKey>> myWrappedKeys() => _run((c) async {
        final rows = await c
            .from('wrapped_keys')
            .select('vault_id, key_epoch, ciphertext')
            .eq('recipient_kind', 'device')
            .eq('recipient_id', c.auth.currentUser!.id);
        return [
          for (final r in rows)
            WrappedKey(vaultId: r['vault_id'] as String, epoch: r['key_epoch'] as int, cipherText: _bytes(r['ciphertext'])),
        ];
      });

  @override
  Future<int> currentEpoch(String vaultId) => _run((c) async {
        final r = await c.from('vaults').select('current_key_epoch').eq('id', vaultId).single();
        return r['current_key_epoch'] as int;
      });

  @override
  Future<Uint8List> recoveryPublicKey(String vaultId) => _run((c) async {
        final r = await c.from('vaults').select('recovery_public_key').eq('id', vaultId).single();
        return _bytes(r['recovery_public_key']);
      });

  @override
  Future<void> push(String vaultId, List<OutgoingOp> ops) => _run((c) async {
        if (ops.isEmpty) return;
        // op_id is unique: a retried upload is ignored instead of duplicated.
        await c.from('sync_ops').upsert(
          [
            for (final o in ops)
              {
                'vault_id': vaultId,
                'op_id': o.opId,
                'key_epoch': o.epoch,
                'nonce': _hex(o.nonce),
                'ciphertext': _hex(o.cipherText),
              },
          ],
          onConflict: 'op_id',
          ignoreDuplicates: true,
        );
      });

  @override
  Future<List<RemoteOp>> pull(String vaultId, int afterSeq, {int limit = 200}) => _run((c) async {
        final rows = await c
            .from('sync_ops')
            .select('seq, op_id, author_id, key_epoch, nonce, ciphertext')
            .eq('vault_id', vaultId)
            .gt('seq', afterSeq)
            .order('seq')
            .limit(limit);
        return [
          for (final r in rows)
            RemoteOp(
              seq: r['seq'] as int,
              opId: r['op_id'] as String,
              authorId: r['author_id'] as String,
              epoch: r['key_epoch'] as int,
              nonce: _bytes(r['nonce']),
              cipherText: _bytes(r['ciphertext']),
            ),
        ];
      });

  @override
  Future<String> startPairing(Uint8List proof) =>
      _run((c) async => await c.rpc('start_pairing', params: {'secret_hash': _hex(proof)}) as String);

  @override
  Future<void> joinPairing(String sessionId, Uint8List proof, Uint8List devicePublicKey) => _run((c) async {
        await c.rpc('join_pairing', params: {
          'session_id': sessionId,
          'secret_hash': _hex(proof),
          'device_public_key': _hex(devicePublicKey),
        });
      });

  @override
  Future<({String? joinerId, Uint8List? joinerPublicKey})> pairingStatus(String sessionId) => _run((c) async {
        final rows = await c.rpc('pairing_status', params: {'session_id': sessionId}) as List;
        if (rows.isEmpty || (rows.first as Map)['joiner_id'] == null) return (joinerId: null, joinerPublicKey: null);
        final r = rows.first as Map;
        return (joinerId: r['joiner_id'] as String, joinerPublicKey: _bytes(r['joiner_public_key']));
      });

  @override
  Future<void> approvePairing(String sessionId, List<int> epochs, List<Uint8List> cipherTexts) => _run((c) async {
        await c.rpc('approve_pairing', params: {
          'session_id': sessionId,
          'epochs': epochs,
          'ciphertexts': [for (final x in cipherTexts) _hex(x)],
        });
      });

  @override
  Future<List<WrappedKey>> recoverVault(Uint8List recoveryToken, Uint8List devicePublicKey) => _run((c) async {
        final rows = await c.rpc('recover_vault', params: {
          'recovery_token': _hex(recoveryToken),
          'device_public_key': _hex(devicePublicKey),
        }) as List;
        return [
          for (final r in rows.cast<Map>())
            WrappedKey(vaultId: r['vault_id'] as String, epoch: r['key_epoch'] as int, cipherText: _bytes(r['ciphertext'])),
        ];
      });

  @override
  Future<void> storeMyKeys(List<int> epochs, List<Uint8List> cipherTexts) => _run((c) async {
        await c.rpc('store_my_keys', params: {'epochs': epochs, 'ciphertexts': [for (final x in cipherTexts) _hex(x)]});
      });

  @override
  Future<List<VaultMember>> members(String vaultId) => _run((c) async {
        final rows = await c.from('vault_members').select('user_id, device_public_key, status, added_at').eq('vault_id', vaultId);
        return [
          for (final r in rows)
            VaultMember(
              userId: r['user_id'] as String,
              publicKey: _bytes(r['device_public_key']),
              active: r['status'] == 'active',
              addedAt: DateTime.parse(r['added_at'] as String),
            ),
        ];
      });

  @override
  Future<void> revokeMember(String userId) => _run((c) async {
        await c.rpc('revoke_member', params: {'member_id': userId});
      });

  @override
  Future<void> rotateKey(int newEpoch, List<String> recipients, List<Uint8List> cipherTexts, Uint8List recoveryCipherText) =>
      _run((c) async {
        await c.rpc('rotate_vault_key', params: {
          'new_epoch': newEpoch,
          'recipients': recipients,
          'ciphertexts': [for (final x in cipherTexts) _hex(x)],
          'recovery_ciphertext': _hex(recoveryCipherText),
        });
      });

  @override
  Future<void> deleteVault() => _run((c) async {
        await c.rpc('delete_my_vault');
        // The server also deleted this anonymous identity; drop the local
        // session so a later cloud feature starts with a fresh one.
        try {
          await c.auth.signOut(scope: SignOutScope.local);
        } catch (_) {}
      });
}
