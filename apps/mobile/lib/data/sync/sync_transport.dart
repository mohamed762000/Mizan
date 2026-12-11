import 'dart:typed_data';

/// One encrypted change as the server stores it.
class RemoteOp {
  const RemoteOp({
    required this.seq,
    required this.opId,
    required this.authorId,
    required this.epoch,
    required this.nonce,
    required this.cipherText,
  });

  final int seq;
  final String opId;
  final String authorId;
  final int epoch;
  final Uint8List nonce;
  final Uint8List cipherText;
}

class OutgoingOp {
  const OutgoingOp({required this.opId, required this.epoch, required this.nonce, required this.cipherText});

  final String opId;
  final int epoch;
  final Uint8List nonce;
  final Uint8List cipherText;
}

class WrappedKey {
  const WrappedKey({required this.vaultId, required this.epoch, required this.cipherText});

  final String vaultId;
  final int epoch;
  final Uint8List cipherText;
}

class VaultMember {
  const VaultMember({required this.userId, required this.publicKey, required this.active, required this.addedAt});

  final String userId;
  final Uint8List publicKey;
  final bool active;
  final DateTime addedAt;
}

/// Why a server call failed, in words the app can show.
enum SyncFailure { notConfigured, offline, unauthorized, invalidCode, conflict, failed }

class SyncException implements Exception {
  const SyncException(this.failure, [this.detail]);
  final SyncFailure failure;
  final Object? detail;
  @override
  String toString() => 'SyncException($failure, $detail)';
}

/// The blind server (Supabase in the app, a fake in tests). It only ever
/// receives public keys, hashes and ciphertext.
abstract interface class SyncTransport {
  /// Signs in this device (anonymous identity) and returns its user id.
  Future<String> signIn();

  Future<String> createVault({
    required Uint8List recoveryPublicKey,
    required Uint8List recoveryVerifier,
    required Uint8List devicePublicKey,
    required Uint8List deviceWrappedKey,
    required Uint8List recoveryWrappedKey,
  });

  Future<List<WrappedKey>> myWrappedKeys();
  Future<int> currentEpoch(String vaultId);
  Future<Uint8List> recoveryPublicKey(String vaultId);

  Future<void> push(String vaultId, List<OutgoingOp> ops);
  Future<List<RemoteOp>> pull(String vaultId, int afterSeq, {int limit = 200});

  Future<String> startPairing(Uint8List proof);
  Future<void> joinPairing(String sessionId, Uint8List proof, Uint8List devicePublicKey);
  Future<({String? joinerId, Uint8List? joinerPublicKey})> pairingStatus(String sessionId);
  Future<void> approvePairing(String sessionId, List<int> epochs, List<Uint8List> cipherTexts);

  Future<List<WrappedKey>> recoverVault(Uint8List recoveryToken, Uint8List devicePublicKey);
  Future<void> storeMyKeys(List<int> epochs, List<Uint8List> cipherTexts);

  Future<List<VaultMember>> members(String vaultId);
  Future<void> revokeMember(String userId);
  Future<void> rotateKey(int newEpoch, List<String> recipients, List<Uint8List> cipherTexts, Uint8List recoveryCipherText);
  Future<void> deleteVault();
}
