import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:crypto/crypto.dart' show sha256;
import 'package:mizan/data/sync/sync_transport.dart';

/// In-memory stand-in for the Supabase functions and row-level security in
/// supabase/migrations. It stores exactly what the real server stores.
class FakeSyncServer {
  final vaults = <String, ({Uint8List recoveryPk, Uint8List verifier, int epoch})>{};
  final members = <String, Map<String, ({Uint8List pk, bool active, DateTime addedAt})>>{};
  final wrapped = <({String vault, int epoch, String? recipient, Uint8List ct})>[];
  final ops = <({int seq, String vault, String opId, String author, int epoch, Uint8List nonce, Uint8List ct})>[];
  final pairing = <String, ({String vault, String by, Uint8List proof, String? joiner, Uint8List? joinerPk, bool approved})>{};
  var _seq = 0;
  var _ids = 0;

  String _id() => 'id-${++_ids}';

  String? vaultOf(String user) =>
      members.entries.firstWhereOrNull((e) => e.value[user]?.active ?? false)?.key;

  SyncTransport as(String user) => _FakeTransport(this, user);
}

class _FakeTransport implements SyncTransport {
  _FakeTransport(this.s, this.user);
  final FakeSyncServer s;
  final String user;

  String _vault() => s.vaultOf(user) ?? (throw const SyncException(SyncFailure.unauthorized));

  @override
  Future<String> signIn() async => user;

  @override
  Future<String> createVault({
    required Uint8List recoveryPublicKey,
    required Uint8List recoveryVerifier,
    required Uint8List devicePublicKey,
    required Uint8List deviceWrappedKey,
    required Uint8List recoveryWrappedKey,
  }) async {
    if (s.vaultOf(user) != null) throw const SyncException(SyncFailure.conflict);
    final id = s._id();
    s.vaults[id] = (recoveryPk: recoveryPublicKey, verifier: recoveryVerifier, epoch: 1);
    s.members[id] = {user: (pk: devicePublicKey, active: true, addedAt: DateTime.now())};
    s.wrapped
      ..add((vault: id, epoch: 1, recipient: user, ct: deviceWrappedKey))
      ..add((vault: id, epoch: 1, recipient: null, ct: recoveryWrappedKey));
    return id;
  }

  @override
  Future<List<WrappedKey>> myWrappedKeys() async {
    final v = s.vaultOf(user);
    if (v == null) return const [];
    return [
      for (final w in s.wrapped.where((w) => w.vault == v && w.recipient == user))
        WrappedKey(vaultId: v, epoch: w.epoch, cipherText: w.ct),
    ];
  }

  @override
  Future<int> currentEpoch(String vaultId) async => s.vaults[_vault()]!.epoch;

  @override
  Future<Uint8List> recoveryPublicKey(String vaultId) async => s.vaults[_vault()]!.recoveryPk;

  @override
  Future<void> push(String vaultId, List<OutgoingOp> list) async {
    final v = _vault();
    for (final o in list) {
      if (s.ops.any((x) => x.opId == o.opId)) continue; // op_id is unique
      s.ops.add((seq: ++s._seq, vault: v, opId: o.opId, author: user, epoch: o.epoch, nonce: o.nonce, ct: o.cipherText));
    }
  }

  @override
  Future<List<RemoteOp>> pull(String vaultId, int afterSeq, {int limit = 200}) async {
    final v = _vault();
    return [
      for (final o in s.ops.where((o) => o.vault == v && o.seq > afterSeq).take(limit))
        RemoteOp(seq: o.seq, opId: o.opId, authorId: o.author, epoch: o.epoch, nonce: o.nonce, cipherText: o.ct),
    ];
  }

  @override
  Future<String> startPairing(Uint8List proof) async {
    final id = s._id();
    s.pairing[id] = (vault: _vault(), by: user, proof: proof, joiner: null, joinerPk: null, approved: false);
    return id;
  }

  @override
  Future<void> joinPairing(String sessionId, Uint8List proof, Uint8List devicePublicKey) async {
    final p = s.pairing[sessionId];
    if (p == null || p.joiner != null || !const ListEquality<int>().equals(p.proof, proof)) {
      throw const SyncException(SyncFailure.invalidCode);
    }
    s.pairing[sessionId] = (vault: p.vault, by: p.by, proof: p.proof, joiner: user, joinerPk: devicePublicKey, approved: false);
  }

  @override
  Future<({String? joinerId, Uint8List? joinerPublicKey})> pairingStatus(String sessionId) async {
    final p = s.pairing[sessionId];
    if (p == null || p.by != user) return (joinerId: null, joinerPublicKey: null);
    return (joinerId: p.joiner, joinerPublicKey: p.joinerPk);
  }

  @override
  Future<void> approvePairing(String sessionId, List<int> epochs, List<Uint8List> cipherTexts) async {
    final p = s.pairing[sessionId];
    if (p == null || p.by != user || p.joiner == null || p.approved) throw const SyncException(SyncFailure.invalidCode);
    s.members[p.vault]![p.joiner!] = (pk: p.joinerPk!, active: true, addedAt: DateTime.now());
    for (var i = 0; i < epochs.length; i++) {
      s.wrapped.add((vault: p.vault, epoch: epochs[i], recipient: p.joiner, ct: cipherTexts[i]));
    }
    s.pairing[sessionId] = (vault: p.vault, by: p.by, proof: p.proof, joiner: p.joiner, joinerPk: p.joinerPk, approved: true);
  }

  @override
  Future<List<WrappedKey>> recoverVault(Uint8List recoveryToken, Uint8List devicePublicKey) async {
    final digest = sha256.convert(recoveryToken).bytes;
    final v = s.vaults.entries.firstWhereOrNull((e) => const ListEquality<int>().equals(e.value.verifier, digest))?.key;
    if (v == null) throw const SyncException(SyncFailure.invalidCode);
    s.members[v]![user] = (pk: devicePublicKey, active: true, addedAt: DateTime.now());
    return [
      for (final w in s.wrapped.where((w) => w.vault == v && w.recipient == null)) WrappedKey(vaultId: v, epoch: w.epoch, cipherText: w.ct),
    ];
  }

  @override
  Future<void> storeMyKeys(List<int> epochs, List<Uint8List> cipherTexts) async {
    final v = _vault();
    for (var i = 0; i < epochs.length; i++) {
      s.wrapped.add((vault: v, epoch: epochs[i], recipient: user, ct: cipherTexts[i]));
    }
  }

  @override
  Future<List<VaultMember>> members(String vaultId) async => [
        for (final e in s.members[_vault()]!.entries)
          VaultMember(userId: e.key, publicKey: e.value.pk, active: e.value.active, addedAt: e.value.addedAt),
      ];

  @override
  Future<void> revokeMember(String userId) async {
    final v = _vault();
    final m = s.members[v]![userId];
    if (m != null) s.members[v]![userId] = (pk: m.pk, active: false, addedAt: m.addedAt);
    s.wrapped.removeWhere((w) => w.vault == v && w.recipient == userId);
  }

  @override
  Future<void> rotateKey(int newEpoch, List<String> recipients, List<Uint8List> cipherTexts, Uint8List recoveryCipherText) async {
    final v = _vault();
    final vault = s.vaults[v]!;
    if (newEpoch != vault.epoch + 1) throw const SyncException(SyncFailure.conflict);
    final active = s.members[v]!.entries.where((e) => e.value.active).map((e) => e.key).toSet();
    if (!active.every(recipients.contains)) throw const SyncException(SyncFailure.failed);
    for (var i = 0; i < recipients.length; i++) {
      s.wrapped.add((vault: v, epoch: newEpoch, recipient: recipients[i], ct: cipherTexts[i]));
    }
    s.wrapped.add((vault: v, epoch: newEpoch, recipient: null, ct: recoveryCipherText));
    s.vaults[v] = (recoveryPk: vault.recoveryPk, verifier: vault.verifier, epoch: newEpoch);
  }

  @override
  Future<void> deleteVault() async {
    final v = _vault();
    s.vaults.remove(v);
    s.members.remove(v);
    s.wrapped.removeWhere((w) => w.vault == v);
    s.ops.removeWhere((o) => o.vault == v);
  }
}
