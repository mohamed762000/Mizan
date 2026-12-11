import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

/// Thrown instead of silently storing financial data unencrypted.
final class EncryptionUnavailableError extends StateError {
  EncryptionUnavailableError() : super('SQLite was built without encryption support');
}

/// Opens the encrypted database file with [key].
///
/// The app bundles SQLite3MultipleCiphers (see the `hooks` section of the
/// workspace pubspec). If that build is missing, opening fails rather than
/// writing plaintext.
Future<QueryExecutor> openEncryptedDatabase(String key) async {
  final dir = await getApplicationSupportDirectory();
  final file = File(p.join(dir.path, 'mizan.db'));
  return NativeDatabase.createInBackground(
    file,
    setup: (raw) => applyEncryptionKey(raw, key),
  );
}

/// Applies [key] to a freshly opened connection. Must run before any query.
void applyEncryptionKey(Database raw, String key) {
  if (raw.select('PRAGMA cipher;').isEmpty) {
    throw EncryptionUnavailableError();
  }
  if (!RegExp(r'^[A-Za-z0-9_-]{32,}$').hasMatch(key)) {
    throw ArgumentError('Database key has an unexpected format');
  }
  raw.execute("PRAGMA key = '$key';");
  // Fails here (not later) when the key is wrong.
  raw.select('SELECT count(*) FROM sqlite_master;');
}
