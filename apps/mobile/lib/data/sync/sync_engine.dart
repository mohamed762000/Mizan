import 'dart:convert';

import 'package:crypto/crypto.dart' show sha256;
import 'package:drift/drift.dart';
import 'package:mizan_core/mizan_core.dart';

import '../../security/vault_crypto.dart';
import '../db/database.dart';
import '../db/key_store.dart';
import '../sync_stamp.dart';
import 'sync_transport.dart';

/// A synced record and the rows that belong to it.
class _Group {
  const _Group(this.table, this.children);
  final String table;

  /// child table -> column pointing at the parent id.
  final Map<String, String> children;
}

const _groups = <String, _Group>{
  'account': _Group('accounts', {}),
  'category': _Group('categories', {}),
  'exchange_rate': _Group('exchange_rates', {}),
  'transaction': _Group('transactions', {'postings': 'transaction_id', 'splits': 'transaction_id'}),
  'budget': _Group('budgets', {'budget_alerts': 'budget_id'}),
  'goal': _Group('goals', {'goal_moves': 'goal_id'}),
  'debt': _Group('debts', {'installments': 'debt_id', 'debt_payments': 'debt_id'}),
  'bill': _Group('bills', {'bill_dues': 'bill_id'}),
  'recurrence': _Group('recurrences', {'recurrence_runs': 'recurrence_id'}),
};

/// Keys and identity of this device in its vault, kept in secure storage.
class VaultState {
  VaultState({
    required this.vaultId,
    required this.userId,
    required this.publicKey,
    required this.secretKey,
    required this.keys,
  });

  final String vaultId;
  final String userId;
  final Uint8List publicKey;
  final Uint8List secretKey;

  /// Vault key per epoch. Old epochs are kept to read older changes.
  final Map<int, Uint8List> keys;

  int get epoch => keys.keys.reduce((a, b) => a > b ? a : b);

  String toJson() => jsonEncode({
        'vault': vaultId,
        'user': userId,
        'pk': base64.encode(publicKey),
        'sk': base64.encode(secretKey),
        'keys': {for (final e in keys.entries) '${e.key}': base64.encode(e.value)},
      });

  static VaultState fromJson(String text) {
    final m = jsonDecode(text) as Map<String, Object?>;
    return VaultState(
      vaultId: m['vault']! as String,
      userId: m['user']! as String,
      publicKey: base64.decode(m['pk']! as String),
      secretKey: base64.decode(m['sk']! as String),
      keys: {
        for (final e in (m['keys']! as Map).entries) int.parse(e.key as String): base64.decode(e.value as String),
      },
    );
  }
}

/// A transaction changed on this device and on another one before they
/// synced. The person chooses which version to keep (Phase 0 §6.3).
class SyncConflict {
  const SyncConflict({required this.entity, required this.id, required this.remote});
  final String entity;
  final String id;
  final Map<String, Object?> remote;

  Map<String, Object?> toJson() => {'entity': entity, 'id': id, 'remote': remote};
  static SyncConflict fromJson(Map<String, Object?> m) =>
      SyncConflict(entity: m['entity']! as String, id: m['id']! as String, remote: (m['remote']! as Map).cast());
}

class SyncResult {
  const SyncResult({required this.pushed, required this.pulled, required this.conflicts, required this.skipped});
  final int pushed;
  final int pulled;
  final int conflicts;
  final int skipped;
}

/// End-to-end encrypted sync (PRD §18, Phase 0 §6.3).
///
/// Every change is encrypted on the device with the vault key before it is
/// uploaded; Supabase only stores ciphertext. Balances are never synced:
/// each device computes them from the synced transactions.
class SyncEngine {
  SyncEngine({
    required this.db,
    required this.keyStore,
    required this.stamp,
    required this.transport,
    required Future<VaultCrypto> Function() crypto,
  }) : _cryptoFactory = crypto;

  final MizanDatabase db;
  final KeyStore keyStore;
  final SyncStamp stamp;
  final SyncTransport transport;
  final Future<VaultCrypto> Function() _cryptoFactory;
  Future<VaultCrypto>? _crypto;
  Future<VaultCrypto> get crypto => _crypto ??= _cryptoFactory();

  static const _stateKey = 'vault.v1';
  static const cursorKey = 'sync.cursor';
  static const lastSyncKey = 'sync.last';
  static const conflictsKey = 'sync.conflicts';
  static const pendingCodeKey = 'sync.pairing';

  // ---- Local state -------------------------------------------------------

  Future<VaultState?> state() async {
    final raw = await keyStore.secret(_stateKey);
    return raw == null ? null : VaultState.fromJson(raw);
  }

  Future<void> _saveState(VaultState? s) => keyStore.setSecret(_stateKey, s?.toJson());

  Future<String?> _setting(String key) async =>
      (await (db.select(db.appSettings)..where((t) => t.key.equals(key))).getSingleOrNull())?.value;

  Future<void> _setSetting(String key, String? value) async {
    if (value == null) {
      await (db.delete(db.appSettings)..where((t) => t.key.equals(key))).go();
    } else {
      await db.into(db.appSettings).insertOnConflictUpdate(AppSettingsCompanion.insert(key: key, value: value));
    }
  }

  Future<DateTime?> lastSync() async {
    final v = await _setting(lastSyncKey);
    return v == null ? null : DateTime.tryParse(v);
  }

  Future<List<SyncConflict>> conflicts() async {
    final raw = await _setting(conflictsKey);
    if (raw == null) return const [];
    return [for (final c in jsonDecode(raw) as List) SyncConflict.fromJson((c as Map).cast())];
  }

  Future<void> _saveConflicts(List<SyncConflict> list) =>
      _setSetting(conflictsKey, list.isEmpty ? null : jsonEncode([for (final c in list) c.toJson()]));

  // ---- Setting up --------------------------------------------------------

  /// Creates the vault on this device. Returns the recovery key text, which
  /// is shown once and never stored.
  Future<String> createVault() async {
    if (await state() != null) throw const SyncException(SyncFailure.conflict);
    final c = await crypto;
    final userId = await transport.signIn();
    final (pk, sk) = c.newDeviceKeyPair();
    final vaultKey = c.randomBytes(VaultCrypto.keyBytes);
    final recovery = c.randomBytes(VaultCrypto.keyBytes);
    final (recoveryPk, _) = c.recoveryKeyPair(recovery);
    final vaultId = await transport.createVault(
      recoveryPublicKey: recoveryPk,
      // The server keeps only SHA-256 of the token and compares with pgcrypto.
      recoveryVerifier: Uint8List.fromList(sha256.convert(c.recoveryToken(recovery)).bytes),
      devicePublicKey: pk,
      deviceWrappedKey: c.seal(vaultKey, pk),
      recoveryWrappedKey: c.seal(vaultKey, recoveryPk),
    );
    await _saveState(VaultState(vaultId: vaultId, userId: userId, publicKey: pk, secretKey: sk, keys: {1: vaultKey}));
    await _setSetting(cursorKey, '0');
    await enqueueAll();
    return RecoveryKeyText.encode(recovery, c.hash);
  }

  /// Puts every record in the outbox, so this device's data reaches the vault.
  Future<void> enqueueAll() async {
    await db.transaction(() async {
      for (final entry in _groups.entries) {
        final rows = await db.customSelect('SELECT id, hlc FROM "${entry.value.table}"').get();
        for (final r in rows) {
          await stamp.record(
            entity: entry.key,
            entityId: r.data['id']! as String,
            hlc: Hlc.parse(r.data['hlc']! as String),
            payload: const {'action': 'snapshot'},
          );
        }
      }
    });
  }

  // ---- Pairing (Phase 0 §6.4) --------------------------------------------

  /// Existing device: opens a session and returns the QR text.
  Future<({String sessionId, Uint8List secret, String qr})> startPairing() async {
    final c = await crypto;
    await transport.signIn();
    final secret = c.randomBytes(32);
    final sessionId = await transport.startPairing(c.hash(c.pairingProof(secret)));
    return (sessionId: sessionId, secret: secret, qr: 'mizan-pair:1:$sessionId:${base64Url.encode(secret)}');
  }

  /// Existing device: the check code once a device has joined, else null.
  Future<({String code, Uint8List joinerPublicKey})?> pairingCheck(String sessionId, Uint8List secret) async {
    final s = await transport.pairingStatus(sessionId);
    if (s.joinerPublicKey == null) return null;
    final c = await crypto;
    return (code: c.pairingCheckCode(secret, s.joinerPublicKey!), joinerPublicKey: s.joinerPublicKey!);
  }

  /// Existing device, after the person saw the same code on both screens.
  Future<void> approvePairing(String sessionId, Uint8List joinerPublicKey) async {
    final st = await state();
    if (st == null) throw const SyncException(SyncFailure.unauthorized);
    final c = await crypto;
    final epochs = st.keys.keys.toList()..sort();
    await transport.approvePairing(sessionId, epochs, [for (final e in epochs) c.seal(st.keys[e]!, joinerPublicKey)]);
  }

  /// New device: answers a scanned code and returns the check code to show.
  Future<String> joinPairing(String qr) async {
    final parts = qr.trim().split(':');
    if (parts.length != 4 || parts[0] != 'mizan-pair' || parts[1] != '1') {
      throw const SyncException(SyncFailure.invalidCode);
    }
    final Uint8List secret;
    try {
      secret = base64Url.decode(parts[3]);
    } on FormatException {
      throw const SyncException(SyncFailure.invalidCode);
    }
    final c = await crypto;
    final userId = await transport.signIn();
    final (pk, sk) = c.newDeviceKeyPair();
    await transport.joinPairing(parts[2], c.hash(c.pairingProof(secret)), pk);
    await keyStore.setSecret(pendingCodeKey, jsonEncode({'user': userId, 'pk': base64.encode(pk), 'sk': base64.encode(sk)}));
    return c.pairingCheckCode(secret, pk);
  }

  /// New device: true once the other device approved and the keys arrived.
  Future<bool> finishPairing() async {
    final raw = await keyStore.secret(pendingCodeKey);
    if (raw == null) return await state() != null;
    final p = jsonDecode(raw) as Map<String, Object?>;
    final pk = base64.decode(p['pk']! as String);
    final sk = base64.decode(p['sk']! as String);
    final wrapped = await transport.myWrappedKeys();
    if (wrapped.isEmpty) return false;
    final c = await crypto;
    final keys = {for (final w in wrapped) w.epoch: c.openSealed(w.cipherText, pk, sk)};
    await _saveState(VaultState(vaultId: wrapped.first.vaultId, userId: p['user']! as String, publicKey: pk, secretKey: sk, keys: keys));
    await keyStore.setSecret(pendingCodeKey, null);
    await _setSetting(cursorKey, '0');
    await enqueueAll();
    return true;
  }

  // ---- Recovery ----------------------------------------------------------

  /// Joins the vault on a new device with the recovery key text.
  Future<void> recover(String recoveryText) async {
    final c = await crypto;
    final recovery = RecoveryKeyText.decode(recoveryText, c.hash);
    if (recovery == null) throw const SyncException(SyncFailure.invalidCode);
    final userId = await transport.signIn();
    final (pk, sk) = c.newDeviceKeyPair();
    final (rpk, rsk) = c.recoveryKeyPair(recovery);
    final wrapped = await transport.recoverVault(c.recoveryToken(recovery), pk);
    if (wrapped.isEmpty) throw const SyncException(SyncFailure.invalidCode);
    final keys = {for (final w in wrapped) w.epoch: c.openSealed(w.cipherText, rpk, rsk)};
    final epochs = keys.keys.toList()..sort();
    await transport.storeMyKeys(epochs, [for (final e in epochs) c.seal(keys[e]!, pk)]);
    await _saveState(VaultState(vaultId: wrapped.first.vaultId, userId: userId, publicKey: pk, secretKey: sk, keys: keys));
    await _setSetting(cursorKey, '0');
    await enqueueAll();
  }

  // ---- Devices -----------------------------------------------------------

  Future<List<VaultMember>> members() async {
    final st = await state();
    if (st == null) return const [];
    return transport.members(st.vaultId);
  }

  /// Removes a device and moves the vault to a new key that it never gets.
  /// Data it already downloaded cannot be erased remotely.
  Future<void> revoke(String userId) async {
    final st = await state();
    if (st == null) throw const SyncException(SyncFailure.unauthorized);
    final c = await crypto;
    await transport.revokeMember(userId);
    final remaining = (await transport.members(st.vaultId)).where((m) => m.active).toList();
    final newKey = c.randomBytes(VaultCrypto.keyBytes);
    final current = await transport.currentEpoch(st.vaultId);
    final recoveryPk = await transport.recoveryPublicKey(st.vaultId);
    await transport.rotateKey(
      current + 1,
      [for (final m in remaining) m.userId],
      [for (final m in remaining) c.seal(newKey, m.publicKey)],
      c.seal(newKey, recoveryPk),
    );
    await _saveState(VaultState(
      vaultId: st.vaultId,
      userId: st.userId,
      publicKey: st.publicKey,
      secretKey: st.secretKey,
      keys: {...st.keys, current + 1: newKey},
    ));
  }

  /// Deletes the vault and every encrypted change from the server. Data on
  /// this device stays.
  Future<void> deleteCloudData() async {
    if (await state() == null) return;
    await transport.deleteVault();
    await forget();
  }

  /// Stops syncing on this device (also used after it was removed).
  Future<void> forget() async {
    await _saveState(null);
    await keyStore.setSecret(pendingCodeKey, null);
    for (final k in [cursorKey, lastSyncKey, conflictsKey]) {
      await _setSetting(k, null);
    }
  }

  // ---- Sync --------------------------------------------------------------

  /// Pulls first, so changes made here and elsewhere are seen as conflicts
  /// before anything is uploaded.
  Future<SyncResult> sync() async {
    var st = await state();
    if (st == null) throw const SyncException(SyncFailure.unauthorized);
    await transport.signIn();
    st = await _refreshKeys(st);
    final pulled = await _pull(st);
    final pushed = await _push(st);
    await _setSetting(lastSyncKey, DateTime.now().toUtc().toIso8601String());
    return SyncResult(pushed: pushed, pulled: pulled.applied, conflicts: (await conflicts()).length, skipped: pulled.skipped);
  }

  Future<VaultState> _refreshKeys(VaultState st) async {
    final wrapped = await transport.myWrappedKeys();
    final missing = wrapped.where((w) => !st.keys.containsKey(w.epoch)).toList();
    if (missing.isEmpty) {
      if (wrapped.isEmpty) {
        // This device was removed from the vault.
        await forget();
        throw const SyncException(SyncFailure.unauthorized);
      }
      return st;
    }
    final c = await crypto;
    final next = VaultState(
      vaultId: st.vaultId,
      userId: st.userId,
      publicKey: st.publicKey,
      secretKey: st.secretKey,
      keys: {...st.keys, for (final w in missing) w.epoch: c.openSealed(w.cipherText, st.publicKey, st.secretKey)},
    );
    await _saveState(next);
    return next;
  }

  String _context(String vaultId, int epoch) => 'mizan.sync.v1:$vaultId:$epoch';

  Future<int> _push(VaultState st) async {
    final c = await crypto;
    final waiting = await (db.select(db.syncOutbox)..orderBy([(t) => OrderingTerm.asc(t.createdAt)])).get();
    if (waiting.isEmpty) return 0;
    final blocked = {for (final x in await conflicts()) '${x.entity}:${x.id}'};
    final latest = <String, OutboxRow>{};
    for (final row in waiting) {
      final k = '${row.entity}:${row.entityId}';
      final prev = latest[k];
      if (prev == null || Hlc.parse(row.hlc).compareTo(Hlc.parse(prev.hlc)) >= 0) latest[k] = row;
    }
    final ops = <OutgoingOp>[];
    final done = <String>[];
    for (final entry in latest.entries) {
      if (blocked.contains(entry.key)) continue;
      final row = entry.value;
      done.addAll(waiting.where((w) => '${w.entity}:${w.entityId}' == entry.key).map((w) => w.opId));
      final bundle = await _readBundle(row.entity, row.entityId, row.hlc);
      if (bundle == null) continue;
      final sealed = c.encrypt(Uint8List.fromList(utf8.encode(jsonEncode(bundle))), st.keys[st.epoch]!, _context(st.vaultId, st.epoch));
      ops.add(OutgoingOp(opId: row.opId, epoch: st.epoch, nonce: sealed.nonce, cipherText: sealed.cipherText));
    }
    for (var i = 0; i < ops.length; i += 100) {
      await transport.push(st.vaultId, ops.sublist(i, i + 100 > ops.length ? ops.length : i + 100));
    }
    await (db.delete(db.syncOutbox)..where((t) => t.opId.isIn(done))).go();
    return ops.length;
  }

  /// The record and its child rows, stamped with the change's clock.
  Future<Map<String, Object?>?> _readBundle(String entity, String id, String hlc) async {
    final group = _groups[entity];
    if (group == null) return null;
    final parent = await db.customSelect('SELECT * FROM "${group.table}" WHERE id = ?', variables: [Variable(id)]).get();
    if (parent.isEmpty) return null;
    final local = parent.single.data['hlc']! as String;
    // Mark the record with the newest clock, so all devices compare the same value.
    final version = Hlc.parse(hlc).compareTo(Hlc.parse(local)) > 0 ? hlc : local;
    if (version != local) {
      await db.customStatement('UPDATE "${group.table}" SET hlc = ? WHERE id = ?', [version, id]);
    }
    final tables = <String, Object?>{
      group.table: [
        {...parent.single.data, 'hlc': version},
      ],
    };
    for (final child in group.children.entries) {
      final rows = await db.customSelect('SELECT * FROM "${child.key}" WHERE "${child.value}" = ?', variables: [Variable(id)]).get();
      tables[child.key] = [for (final r in rows) r.data];
    }
    return {'v': 1, 'entity': entity, 'id': id, 'hlc': version, 'tables': tables};
  }

  Future<({int applied, int skipped})> _pull(VaultState st) async {
    final c = await crypto;
    var cursor = int.tryParse(await _setting(cursorKey) ?? '0') ?? 0;
    var applied = 0;
    var skipped = 0;
    while (true) {
      final ops = await transport.pull(st.vaultId, cursor);
      if (ops.isEmpty) break;
      for (final op in ops) {
        cursor = op.seq;
        if (op.authorId == st.userId) continue;
        final key = st.keys[op.epoch];
        try {
          if (key == null) throw StateError('missing key ${op.epoch}');
          final plain = c.decrypt(op.cipherText, op.nonce, key, _context(st.vaultId, op.epoch));
          final bundle = (jsonDecode(utf8.decode(plain)) as Map).cast<String, Object?>();
          if (await _apply(bundle)) applied++;
        } catch (_) {
          // A change that cannot be read or applied is skipped, not fatal.
          skipped++;
        }
      }
      await _setSetting(cursorKey, '$cursor');
    }
    return (applied: applied, skipped: skipped);
  }

  /// Last writer wins for the record group, by clock. A transaction edited
  /// here and remotely before syncing becomes a conflict for the person.
  Future<bool> _apply(Map<String, Object?> bundle, {bool force = false}) async {
    final entity = bundle['entity']! as String;
    final id = bundle['id']! as String;
    final group = _groups[entity];
    if (group == null) return false;
    final remote = Hlc.parse(bundle['hlc']! as String);
    await stamp.observe(remote);
    if (!force) {
      final local = await db.customSelect('SELECT hlc FROM "${group.table}" WHERE id = ?', variables: [Variable(id)]).get();
      final localNewer = local.isNotEmpty && Hlc.parse(local.single.data['hlc']! as String).compareTo(remote) >= 0;
      final pending = await (db.select(db.syncOutbox)
            ..where((t) => t.entity.equals(entity) & t.entityId.equals(id)))
          .get();
      final newest = pending.map((p) => Hlc.parse(p.hlc)).fold<Hlc?>(null, (a, b) => a == null || b.compareTo(a) > 0 ? b : a);
      if (newest == null && localNewer) return false;
      if (newest != null) {
        // Money fields are never merged automatically, whichever clock is newer.
        if (entity != 'transaction' && newest.compareTo(remote) >= 0) return false;
        if (entity == 'transaction') {
          final list = [...await conflicts()]..removeWhere((x) => x.entity == entity && x.id == id);
          await _saveConflicts([...list, SyncConflict(entity: entity, id: id, remote: bundle)]);
          return false;
        }
      }
    }
    final tables = (bundle['tables']! as Map).cast<String, Object?>();
    await db.transaction(() async {
      await db.customStatement('PRAGMA defer_foreign_keys = ON');
      for (final row in (tables[group.table]! as List).cast<Map<String, Object?>>()) {
        await _upsert(group.table, row);
      }
      for (final child in group.children.entries) {
        await db.customStatement('DELETE FROM "${child.key}" WHERE "${child.value}" = ?', [id]);
        for (final row in ((tables[child.key] as List?) ?? const []).cast<Map<String, Object?>>()) {
          await _upsert(child.key, row);
        }
      }
      await (db.delete(db.syncOutbox)..where((t) => t.entity.equals(entity) & t.entityId.equals(id))).go();
    });
    return true;
  }

  Future<void> _upsert(String table, Map<String, Object?> row) async {
    final cols = row.keys.toList();
    final quoted = cols.map((c) => '"$c"').join(', ');
    final updates = cols.where((c) => c != 'id').map((c) => '"$c" = excluded."$c"').join(', ');
    await db.customStatement(
      'INSERT INTO "$table" ($quoted) VALUES (${List.filled(cols.length, '?').join(', ')}) '
      'ON CONFLICT(id) DO UPDATE SET $updates',
      [for (final c in cols) row[c]],
    );
  }

  /// Resolves a conflict: keep this device's version (it is sent again with
  /// a newer clock) or take the other device's version.
  Future<void> resolve(SyncConflict conflict, {required bool keepMine}) async {
    final rest = [...await conflicts()]..removeWhere((x) => x.entity == conflict.entity && x.id == conflict.id);
    if (keepMine) {
      final hlc = await stamp.next();
      final group = _groups[conflict.entity];
      if (group == null) {
        // A record type this version no longer has (e.g. a closed period).
        await _saveConflicts(rest);
        return;
      }
      await db.customStatement('UPDATE "${group.table}" SET hlc = ? WHERE id = ?', [hlc.toString(), conflict.id]);
      await stamp.record(entity: conflict.entity, entityId: conflict.id, hlc: hlc, payload: const {'action': 'keep_mine'});
    } else {
      await _apply(conflict.remote, force: true);
    }
    await _saveConflicts(rest);
  }
}
