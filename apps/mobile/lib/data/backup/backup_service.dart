import 'dart:convert';
import 'dart:io' show gzip;
import 'dart:typed_data';


import '../../security/vault_crypto.dart';
import '../db/database.dart';

/// Thrown when a backup file cannot be opened. [reason] is one of
/// `format`, `password` (wrong password or a changed file) or `newer`.
class BackupException implements Exception {
  const BackupException(this.reason);
  final String reason;
  @override
  String toString() => 'BackupException($reason)';
}

/// Encrypted backup files (PRD §18, Phase 0 §6.5).
///
/// The file is a snapshot of every table, compressed, then encrypted with
/// XChaCha20-Poly1305 under a key made from the backup password with
/// Argon2id. The password is separate from the recovery key: one never
/// opens what the other protects. Device secrets (the database key, PIN,
/// sync keys) are never in the file.
class BackupService {
  BackupService(this.db, this.crypto, {this.opsLimit = 3, this.memLimit = 64 * 1024 * 1024});

  final MizanDatabase db;
  final VaultCrypto crypto;
  final int opsLimit;
  final int memLimit;

  static const _magic = 'MIZANBK1';
  static const minPasswordLength = 8;

  /// Tables and settings that describe this device, not the person's data.
  static const _skipTables = {'sync_outbox'};
  static bool _skipSetting(String key) => key.startsWith('sync.') || key.startsWith('vault.');

  Future<Map<String, Object?>> _snapshot() async {
    final tables = <String, Object?>{};
    for (final t in db.allTables) {
      final name = t.actualTableName;
      if (_skipTables.contains(name)) continue;
      final rows = await db.customSelect('SELECT * FROM "$name"').get();
      tables[name] = [
        for (final r in rows)
          if (!(name == 'app_settings' && _skipSetting(r.data['key'] as String)))
            {for (final e in r.data.entries) e.key: _encodeValue(e.value)},
      ];
    }
    return {
      'format': 1,
      'schema': db.schemaVersion,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'tables': tables,
    };
  }

  static Object? _encodeValue(Object? v) => v is Uint8List ? {r'$b64': base64.encode(v)} : v;
  static Object? _decodeValue(Object? v) =>
      v is Map && v.containsKey(r'$b64') ? base64.decode(v[r'$b64'] as String) : v;

  Future<Uint8List> create(String password) async {
    if (password.length < minPasswordLength) throw const BackupException('password');
    final plain = gzip.encode(utf8.encode(jsonEncode(await _snapshot())));
    final salt = crypto.randomBytes(crypto.saltBytes);
    final key = crypto.passwordKey(password, salt, opsLimit: opsLimit, memLimit: memLimit);
    final sealed = crypto.encrypt(Uint8List.fromList(plain), key, _context(opsLimit, memLimit, salt));
    final header = BytesBuilder()
      ..add(ascii.encode(_magic))
      ..add(_u32(opsLimit))
      ..add(_u32(memLimit))
      ..addByte(salt.length)
      ..add(salt)
      ..add(sealed.nonce);
    return (header..add(sealed.cipherText)).toBytes();
  }

  static String _context(int ops, int mem, Uint8List salt) => 'mizan.backup.v1:$ops:$mem:${base64.encode(salt)}';

  static Uint8List _u32(int v) => (ByteData(4)..setUint32(0, v)).buffer.asUint8List();

  /// Decrypts and checks a backup without changing anything.
  Future<Map<String, Object?>> open(Uint8List file, String password) async {
    try {
      if (file.length < 8 + 4 + 4 + 1 + 24 + 17 || ascii.decode(file.sublist(0, 8)) != _magic) {
        throw const BackupException('format');
      }
      final view = ByteData.sublistView(file);
      final ops = view.getUint32(8);
      final mem = view.getUint32(12);
      final saltLen = file[16];
      var p = 17;
      final salt = file.sublist(p, p += saltLen);
      final nonce = file.sublist(p, p += 24);
      final cipherText = file.sublist(p);
      final key = crypto.passwordKey(password, salt, opsLimit: ops, memLimit: mem);
      final Uint8List plain;
      try {
        plain = crypto.decrypt(cipherText, nonce, key, _context(ops, mem, salt));
      } catch (_) {
        throw const BackupException('password');
      }
      final data = jsonDecode(utf8.decode(gzip.decode(plain))) as Map<String, Object?>;
      if (data['format'] != 1 || data['tables'] is! Map) throw const BackupException('format');
      if ((data['schema'] as int) > db.schemaVersion) throw const BackupException('newer');
      return data;
    } on BackupException {
      rethrow;
    } catch (_) {
      throw const BackupException('format');
    }
  }

  /// Replaces all data on this device with the backup. Runs in one
  /// transaction: if anything is wrong, nothing changes.
  Future<void> restore(Uint8List file, String password) async {
    final data = await open(file, password);
    final tables = (data['tables'] as Map).cast<String, Object?>();
    final known = {for (final t in db.allTables) t.actualTableName};
    await db.customStatement('PRAGMA foreign_keys = OFF');
    try {
      await db.transaction(() async {
        for (final name in known) {
          if (_skipTables.contains(name)) continue;
          if (name == 'app_settings') {
            final keep = await db.customSelect('SELECT key FROM app_settings').get();
            for (final r in keep) {
              final k = r.data['key'] as String;
              if (!_skipSetting(k)) await db.customStatement('DELETE FROM app_settings WHERE key = ?', [k]);
            }
          } else {
            await db.customStatement('DELETE FROM "$name"');
          }
        }
        for (final entry in tables.entries) {
          if (!known.contains(entry.key) || _skipTables.contains(entry.key)) continue;
          for (final row in (entry.value as List).cast<Map<String, Object?>>()) {
            if (entry.key == 'app_settings' && _skipSetting(row['key'] as String)) continue;
            final cols = row.keys.toList();
            await db.customStatement(
              'INSERT OR REPLACE INTO "${entry.key}" (${cols.map((c) => '"$c"').join(', ')}) '
              'VALUES (${List.filled(cols.length, '?').join(', ')})',
              [for (final c in cols) _decodeValue(row[c])],
            );
          }
        }
        final broken = await db.customSelect('PRAGMA foreign_key_check').get();
        if (broken.isNotEmpty) throw const BackupException('format');
      });
    } finally {
      await db.customStatement('PRAGMA foreign_keys = ON');
    }
  }
}
