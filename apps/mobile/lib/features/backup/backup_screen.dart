import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/providers.dart';
import '../../app/sync_providers.dart';
import '../../data/backup/auto_backup.dart';
import '../../data/backup/backup_service.dart';
import '../../design/formats.dart';
import '../../design/spacing.dart';
import '../../design/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/file_limits.dart';
import '../common/pickers.dart';

const backupLastKey = 'backup.last';

/// Encrypted backup files (PRD §18). The file is created on the device and
/// handed to the share sheet; MIZAN itself uploads nothing.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _busy = false;
  DateTime? _last;

  @override
  void initState() {
    super.initState();
    ref.read(servicesProvider).settings.readAll().then((s) {
      if (mounted) setState(() => _last = DateTime.tryParse(s[backupLastKey] ?? ''));
    });
  }

  Future<BackupService> _service() async =>
      BackupService(ref.read(servicesProvider).db, await ref.read(vaultCryptoProvider));

  String _error(AppLocalizations l, Object e) => switch (e) {
        BackupException(reason: 'password') => l.backupWrongPassword,
        BackupException(reason: 'newer') => l.backupNewer,
        BackupException() => l.backupBadFile,
        FileRejected() => fileRejectedText(l, e),
        _ => l.syncErrFailed,
      };

  Future<void> _create() async {
    final l = AppLocalizations.of(context);
    final password = await _askPassword(confirm: true);
    if (password == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final bytes = await (await _service()).create(password);
      final dir = Directory('${(await getTemporaryDirectory()).path}/backup');
      if (await dir.exists()) await dir.delete(recursive: true);
      await dir.create(recursive: true);
      final stamp = DateTime.now().toIso8601String().substring(0, 10);
      final file = File('${dir.path}/mizan-backup-$stamp.mizanbak');
      await file.writeAsBytes(bytes, flush: true);
      final now = DateTime.now().toUtc();
      await ref.read(servicesProvider).settings.write(backupLastKey, now.toIso8601String());
      if (mounted) setState(() => _last = now);
      messenger.showSnackBar(SnackBar(content: Text(l.backupReady)));
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], subject: l.backupShareText));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(_error(l, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    final l = AppLocalizations.of(context);
    final picked = await FilePicker.pickFiles(type: FileType.any);
    final file = picked.firstOrNull;
    if (file == null || !mounted) return;
    // Type and size are checked before the password is asked for.
    try {
      await FileLimits.check(file.xFile, file.name,
          extensions: FileLimits.backupExtensions, maxBytes: FileLimits.backupBytes);
    } on FileRejected catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_error(l, e))));
      return;
    }
    if (!mounted) return;
    final password = await _askPassword(confirm: false);
    if (password == null || !mounted) return;
    if (!await confirm(context, l.backupRestoreWarning, action: l.backupRestoreConfirm) || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await (await _service()).restore(
          await FileLimits.read(file.xFile, file.name,
              extensions: FileLimits.backupExtensions, maxBytes: FileLimits.backupBytes),
          password);
      // Restored records reach other devices on the next sync.
      final engine = ref.read(syncEngineProvider);
      if (await engine.state() != null) await engine.enqueueAll();
      ref.invalidate(settingsProvider);
      messenger.showSnackBar(SnackBar(content: Text(l.backupRestored)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(_error(l, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _askPassword({required bool confirm}) {
    final l = AppLocalizations.of(context);
    final a = TextEditingController();
    final b = TextEditingController();
    String? error;
    return showDialog<String>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, setLocal) => AlertDialog(
          title: Text(l.backupPassword),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const ValueKey('backup-password'),
                controller: a,
                obscureText: true,
                autofocus: true,
                decoration: InputDecoration(labelText: l.backupPassword),
              ),
              if (confirm)
                TextField(
                  key: const ValueKey('backup-password-again'),
                  controller: b,
                  obscureText: true,
                  decoration: InputDecoration(labelText: l.backupPasswordAgain),
                ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: Space.sm),
                  child: Text(error!, style: TextStyle(color: Theme.of(d).colorScheme.error)),
                ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d), child: Text(l.commonCancel)),
            FilledButton(
              key: const ValueKey('backup-password-ok'),
              onPressed: () {
                if (confirm && a.text.length < BackupService.minPasswordLength) {
                  return setLocal(() => error = l.backupPasswordShort(BackupService.minPasswordLength));
                }
                if (confirm && a.text != b.text) return setLocal(() => error = l.backupPasswordMismatch);
                Navigator.pop(d, a.text);
              },
              child: Text(l.commonConfirm),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.backupTitle)),
      body: ReadableWidth(
        child: ListView(
          padding: const EdgeInsets.all(Space.lg),
          children: [
            SectionCard(
              icon: Icons.enhanced_encryption_rounded,
              title: l.backupTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.backupIntro),
                  const SizedBox(height: Space.sm),
                  EmptyHint(l.backupPasswordWarning),
                  const SizedBox(height: Space.sm),
                  Text(_last == null ? l.backupNever : l.backupLast(formatDateTime(context, _last!))),
                  const SizedBox(height: Space.md),
                  FilledButton.icon(
                    key: const ValueKey('backup-create'),
                    onPressed: _busy ? null : _create,
                    icon: _busy
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.save_alt_rounded),
                    label: Text(_busy ? l.backupWorking : l.backupCreate),
                  ),
                  const SizedBox(height: Space.sm),
                  OutlinedButton.icon(
                    key: const ValueKey('backup-restore'),
                    onPressed: _busy ? null : _restore,
                    icon: const Icon(Icons.restore_rounded),
                    label: Text(l.backupRestore),
                  ),
                  const SizedBox(height: Space.sm),
                  EmptyHint(l.backupRemind),
                ],
              ),
            ),
            const SizedBox(height: Space.md),
            const _AutoBackupCard(),
          ],
        ),
      ),
    );
  }
}

/// Daily automatic backups kept on this device.
class _AutoBackupCard extends ConsumerStatefulWidget {
  const _AutoBackupCard();

  @override
  ConsumerState<_AutoBackupCard> createState() => _AutoBackupCardState();
}

class _AutoBackupCardState extends ConsumerState<_AutoBackupCard> {
  AutoBackup? _auto;
  bool _loaded = false;
  bool _enabled = true;
  bool _busy = false;
  List<File> _files = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final auto = await ref.read(autoBackupProvider);
    if (auto == null) {
      if (mounted) setState(() => _loaded = true);
      return;
    }
    final (enabled, files) = await (auto.enabled(), auto.list()).wait;
    if (mounted) {
      setState(() {
        _auto = auto;
        _enabled = enabled;
        _files = files;
        _loaded = true;
      });
    }
  }

  Future<void> _toggle(bool on) async {
    await _auto!.setEnabled(on);
    setState(() => _enabled = on);
  }

  Future<void> _backupNow() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await _auto!.runNow();
      messenger.showSnackBar(SnackBar(content: Text(l.autoBackupDone)));
    } catch (e) {
      debugPrint('MIZAN auto backup: $e');
      messenger.showSnackBar(SnackBar(content: Text(l.syncErrFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
      await _load();
    }
  }

  Future<void> _restore(File file) async {
    final l = AppLocalizations.of(context);
    if (!await confirm(context, l.backupRestoreWarning, action: l.backupRestoreConfirm) || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await _auto!.restore(file);
      final engine = ref.read(syncEngineProvider);
      if (await engine.state() != null) await engine.enqueueAll();
      ref.invalidate(settingsProvider);
      messenger.showSnackBar(SnackBar(content: Text(l.backupRestored)));
    } catch (e) {
      debugPrint('MIZAN auto restore: $e');
      messenger.showSnackBar(SnackBar(content: Text(l.backupBadFile)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _auto == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    return SectionCard(
      icon: Icons.history_rounded,
      title: l.autoBackupTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            key: const ValueKey('auto-backup-switch'),
            contentPadding: EdgeInsets.zero,
            value: _enabled,
            onChanged: _busy ? null : _toggle,
            title: Text(l.autoBackupSwitch),
          ),
          EmptyHint(l.autoBackupIntro),
          const SizedBox(height: Space.sm),
          OutlinedButton.icon(
            onPressed: _busy ? null : _backupNow,
            icon: const Icon(Icons.backup_rounded),
            label: Text(l.autoBackupNow),
          ),
          const SizedBox(height: Space.sm),
          if (_files.isEmpty)
            Text(l.backupNever)
          else
            for (final f in _files)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.lock_clock_rounded),
                title: Text(formatDateTime(context, (AutoBackup.createdAt(f) ?? DateTime.now()).toLocal())),
                trailing: TextButton(
                  onPressed: _busy ? null : () => _restore(f),
                  child: Text(l.autoBackupRestore),
                ),
              ),
        ],
      ),
    );
  }
}
