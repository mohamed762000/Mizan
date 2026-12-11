import 'dart:convert';
import 'dart:io';
import 'dart:math';

import '../db/key_store.dart';
import '../repositories/settings_repository.dart';
import 'backup_service.dart';

/// Daily automatic backups kept on this device (owner's checklist).
///
/// Once a day, when the app is open, an encrypted backup file is written to
/// the app's private folder; the newest [keep] are kept. Each file uses the
/// same format as a manual backup, encrypted with a random password that
/// stays in this device's Keystore/Keychain. So these copies protect against
/// mistakes and a damaged database on this phone; they cannot be opened on
/// another device. For a lost or new phone, use a manual backup file or sync.
class AutoBackup {
  AutoBackup({
    required this.service,
    required this.keyStore,
    required this.settings,
    required this.directory,
    DateTime Function()? clock,
    this.keep = 7,
  }) : _clock = clock ?? DateTime.now;

  final BackupService service;
  final KeyStore keyStore;
  final SettingsRepository settings;
  final Directory directory;
  final DateTime Function() _clock;
  final int keep;

  static const enabledKey = 'backup.auto.enabled';
  static const lastKey = 'backup.auto.last';
  static const _secretName = 'auto_backup_password';
  static const _prefix = 'mizan-auto-';
  static const _suffix = '.mizanbak';
  static const interval = Duration(hours: 23);

  Future<bool> enabled() async => (await settings.readAll())[enabledKey] != 'false';

  Future<void> setEnabled(bool on) => settings.write(enabledKey, '$on');

  Future<String> _password() async {
    final existing = await keyStore.secret(_secretName);
    if (existing != null) return existing;
    final random = Random.secure();
    final value = base64Url.encode(List<int>.generate(32, (_) => random.nextInt(256)));
    await keyStore.setSecret(_secretName, value);
    return value;
  }

  /// Writes a backup when automatic backups are on and the last one is older
  /// than [interval]. Returns the new file, or null when nothing was due.
  Future<File?> runIfDue() async {
    final all = await settings.readAll();
    if (all[enabledKey] == 'false') return null;
    final now = _clock().toUtc();
    final last = DateTime.tryParse(all[lastKey] ?? '');
    if (last != null && now.difference(last) < interval && (await list()).isNotEmpty) return null;
    return runNow();
  }

  /// Writes a backup now and removes the oldest beyond [keep].
  Future<File> runNow() async {
    final now = _clock().toUtc();
    final bytes = await service.create(await _password());
    await directory.create(recursive: true);
    final stamp = now.toIso8601String().replaceAll(RegExp(r'[^0-9]'), '').substring(0, 14);
    final file = File('${directory.path}/$_prefix$stamp$_suffix');
    // Write then rename, so a crash never leaves a half-written newest copy.
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsBytes(bytes, flush: true);
    await tmp.rename(file.path);
    final files = await list();
    for (final old in files.skip(keep)) {
      await old.delete();
    }
    await settings.write(lastKey, now.toIso8601String());
    return file;
  }

  /// Automatic backups on this device, newest first.
  Future<List<File>> list() async {
    if (!await directory.exists()) return const [];
    final files = [
      await for (final e in directory.list())
        if (e is File && e.uri.pathSegments.last.startsWith(_prefix) && e.path.endsWith(_suffix)) e,
    ]..sort((a, b) => b.path.compareTo(a.path));
    return files;
  }

  /// When [file] was written, from its name.
  static DateTime? createdAt(File file) {
    final name = file.uri.pathSegments.last;
    final digits = name.substring(_prefix.length, name.length - _suffix.length);
    if (digits.length != 14) return null;
    return DateTime.utc(
      int.parse(digits.substring(0, 4)),
      int.parse(digits.substring(4, 6)),
      int.parse(digits.substring(6, 8)),
      int.parse(digits.substring(8, 10)),
      int.parse(digits.substring(10, 12)),
      int.parse(digits.substring(12, 14)),
    );
  }

  /// Replaces this device's data with [file] (one of [list]).
  Future<void> restore(File file) async => service.restore(await file.readAsBytes(), await _password());
}
