import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app/sync_providers.dart';
import '../../data/sync/sync_engine.dart';
import '../../data/sync/sync_transport.dart';
import '../../design/formats.dart';
import '../../design/spacing.dart';
import '../../design/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/pickers.dart';

String syncErrorText(AppLocalizations l, Object e) => switch (e) {
      SyncException(failure: SyncFailure.notConfigured) => l.syncErrNotConfigured,
      SyncException(failure: SyncFailure.offline) => l.syncErrOffline,
      SyncException(failure: SyncFailure.unauthorized) => l.syncErrUnauthorized,
      SyncException(failure: SyncFailure.invalidCode) => l.syncErrCode,
      SyncException(failure: SyncFailure.conflict) => l.syncErrConflict,
      _ => l.syncErrFailed,
    };

/// End-to-end encrypted sync, pairing, recovery and devices (PRD §18).
class SyncScreen extends ConsumerStatefulWidget {
  const SyncScreen({super.key});

  @override
  ConsumerState<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends ConsumerState<SyncScreen> {
  bool _busy = false;
  DateTime? _last;
  Future<List<VaultMember>>? _members;

  SyncEngine get _engine => ref.read(syncEngineProvider);

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    ref.invalidate(syncStateProvider);
    ref.invalidate(syncConflictsProvider);
    _engine.lastSync().then((d) {
      if (mounted) setState(() => _last = d);
    });
    _engine.state().then((s) {
      if (mounted && s != null) {
        final members = _engine.members();
        setState(() {
          _members = members;
        });
      }
    });
  }

  Future<void> _run(Future<void> Function() body) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await body();
    } catch (e) {
      debugPrint('MIZAN sync: $e');
      messenger.showSnackBar(SnackBar(content: Text(syncErrorText(l, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
      _reload();
    }
  }

  Future<void> _syncNow() => _run(() async {
        final l = AppLocalizations.of(context);
        final messenger = ScaffoldMessenger.of(context);
        final r = await _engine.sync();
        messenger.showSnackBar(SnackBar(
          content: Text([l.syncDone(r.pushed, r.pulled), if (r.skipped > 0) l.syncSkipped(r.skipped)].join('\n')),
        ));
      });

  Future<void> _start() => _run(() async {
        final key = await _engine.createVault();
        if (mounted) await _showRecoveryKey(key);
        await _engine.sync();
      });

  Future<void> _showRecoveryKey(String key) {
    final l = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (d) => AlertDialog(
        title: Text(l.syncRecoveryTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.syncRecoveryBody),
            const SizedBox(height: Space.md),
            SelectableText(
              key,
              key: const ValueKey('recovery-key'),
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Clipboard.setData(ClipboardData(text: key)),
            child: Text(l.syncRecoveryCopy),
          ),
          FilledButton(
            key: const ValueKey('recovery-saved'),
            onPressed: () => Navigator.pop(d),
            child: Text(l.syncRecoverySaved),
          ),
        ],
      ),
    );
  }

  Future<void> _recover() async {
    final l = AppLocalizations.of(context);
    final text = await _askText(title: l.syncRecover, hint: l.syncRecoveryHint);
    if (text == null || !mounted) return;
    await _run(() async {
      await _engine.recover(text);
      await _engine.sync();
    });
  }

  Future<String?> _askText({required String title, required String hint}) {
    final l = AppLocalizations.of(context);
    final c = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(title),
        content: TextField(
          key: const ValueKey('sync-text'),
          controller: c,
          autofocus: true,
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(hintText: hint),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: Text(l.commonCancel)),
          FilledButton(onPressed: () => Navigator.pop(d, c.text.trim()), child: Text(l.commonConfirm)),
        ],
      ),
    );
  }

  Future<void> _join() async {
    final code = await showModalBottomSheet<String>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _ScanSheet(),
    );
    if (code == null || code.isEmpty || !mounted) return;
    await _run(() async {
      final check = await _engine.joinPairing(code);
      if (!mounted) return;
      final joined = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _JoinWaitDialog(engine: _engine, code: check),
      );
      if (joined ?? false) await _engine.sync();
    });
  }

  Future<void> _addDevice() async {
    await showModalBottomSheet<void>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _AddDeviceSheet(engine: _engine),
    );
    _reload();
  }

  Future<void> _remove(VaultMember m) async {
    final l = AppLocalizations.of(context);
    if (!await confirm(context, l.syncRemoveConfirm, action: l.syncRemove) || !mounted) return;
    await _run(() => _engine.revoke(m.userId));
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    if (!await confirm(context, l.syncDeleteConfirm, action: l.syncDelete) || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    await _run(() async {
      await _engine.deleteCloudData();
      messenger.showSnackBar(SnackBar(content: Text(l.syncDeleted)));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(syncStateProvider);
    final conflicts = ref.watch(syncConflictsProvider).value ?? const <SyncConflict>[];
    final st = state.value;
    return Scaffold(
      appBar: AppBar(title: Text(l.syncTitle)),
      body: ReadableWidth(
        child: ListView(
          padding: const EdgeInsets.all(Space.lg),
          children: [
            SectionCard(
              icon: Icons.sync_lock_rounded,
              title: l.syncTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.syncIntro),
                  const SizedBox(height: Space.sm),
                  if (state.isLoading)
                    const LinearProgressIndicator()
                  else if (st == null) ...[
                    EmptyHint(l.syncOff),
                    const SizedBox(height: Space.sm),
                    FilledButton.icon(
                      key: const ValueKey('sync-start'),
                      onPressed: _busy ? null : _start,
                      icon: const Icon(Icons.cloud_sync_rounded),
                      label: Text(l.syncStart),
                    ),
                    const SizedBox(height: Space.sm),
                    OutlinedButton.icon(
                      key: const ValueKey('sync-join'),
                      onPressed: _busy ? null : _join,
                      icon: const Icon(Icons.qr_code_scanner_rounded),
                      label: Text(l.syncJoin),
                    ),
                    TextButton(onPressed: _busy ? null : _recover, child: Text(l.syncRecover)),
                  ] else ...[
                    Text(l.syncOn, style: Theme.of(context).textTheme.titleMedium),
                    if (_last != null) Text(l.syncLast(formatDateTime(context, _last!))),
                    const SizedBox(height: Space.sm),
                    FilledButton.icon(
                      key: const ValueKey('sync-now'),
                      onPressed: _busy ? null : _syncNow,
                      icon: _busy
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.sync_rounded),
                      label: Text(l.syncNow),
                    ),
                  ],
                ],
              ),
            ),
            if (conflicts.isNotEmpty) ...[
              const SizedBox(height: Space.md),
              SectionCard(
                icon: Icons.call_split_rounded,
                title: l.syncConflicts,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [for (final c in conflicts) _ConflictTile(conflict: c, onDone: _reload)],
                ),
              ),
            ],
            if (st != null) ...[
              const SizedBox(height: Space.md),
              SectionCard(
                icon: Icons.devices_rounded,
                title: l.syncDevices,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FutureBuilder<List<VaultMember>>(
                      future: _members,
                      builder: (context, snap) {
                        if (snap.hasError) return EmptyHint(syncErrorText(l, snap.error!));
                        if (!snap.hasData) return const LinearProgressIndicator();
                        return Column(
                          children: [
                            for (final m in snap.data!.where((m) => m.active))
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(m.userId == st.userId ? Icons.smartphone_rounded : Icons.devices_other_rounded),
                                title: Text(m.userId == st.userId ? l.syncThisDevice : '…${m.userId.substring(m.userId.length - 6)}'),
                                subtitle: Text(l.syncDeviceAdded(formatDate(context, m.addedAt))),
                                trailing: m.userId == st.userId
                                    ? null
                                    : TextButton(onPressed: _busy ? null : () => _remove(m), child: Text(l.syncRemove)),
                              ),
                          ],
                        );
                      },
                    ),
                    OutlinedButton.icon(
                      key: const ValueKey('sync-add-device'),
                      onPressed: _busy ? null : _addDevice,
                      icon: const Icon(Icons.qr_code_2_rounded),
                      label: Text(l.syncAddDevice),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Space.md),
              TextButton.icon(
                onPressed: _busy ? null : _delete,
                icon: Icon(Icons.delete_forever_rounded, color: Theme.of(context).colorScheme.error),
                label: Text(l.syncDelete, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ConflictTile extends ConsumerWidget {
  const _ConflictTile({required this.conflict, required this.onDone});
  final SyncConflict conflict;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final rows = ((conflict.remote['tables'] as Map?)?['transactions'] as List?) ?? const [];
    final remote = rows.isEmpty ? const <String, Object?>{} : (rows.first as Map).cast<String, Object?>();
    final text = [remote['description'], remote['amount_minor'] == null ? null : '${(remote['amount_minor']! as int) / 100}']
        .whereType<Object>()
        .join(' · ');
    Future<void> pick(bool keepMine) async {
      await ref.read(syncEngineProvider).resolve(conflict, keepMine: keepMine);
      onDone();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.syncConflictBody),
          Text(l.syncConflictTheirs(text), style: Theme.of(context).textTheme.bodySmall),
          Wrap(
            spacing: Space.sm,
            children: [
              OutlinedButton(onPressed: () => pick(true), child: Text(l.syncKeepMine)),
              OutlinedButton(onPressed: () => pick(false), child: Text(l.syncTakeTheirs)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Existing device: shows the QR code, then the check code to compare.
class _AddDeviceSheet extends StatefulWidget {
  const _AddDeviceSheet({required this.engine});
  final SyncEngine engine;

  @override
  State<_AddDeviceSheet> createState() => _AddDeviceSheetState();
}

class _AddDeviceSheetState extends State<_AddDeviceSheet> {
  ({String sessionId, Uint8List secret, String qr})? _session;
  ({String code, Uint8List joinerPublicKey})? _check;
  Object? _error;
  Timer? _poll;
  bool _approving = false;

  @override
  void initState() {
    super.initState();
    widget.engine.startPairing().then((s) {
      if (!mounted) return;
      setState(() => _session = (sessionId: s.sessionId, secret: s.secret, qr: s.qr));
      _poll = Timer.periodic(const Duration(seconds: 2), (_) => _checkJoin());
    }, onError: (Object e) {
      if (mounted) setState(() => _error = e);
    });
  }

  Future<void> _checkJoin() async {
    final s = _session;
    if (s == null || _check != null) return;
    try {
      final c = await widget.engine.pairingCheck(s.sessionId, s.secret);
      if (c != null && mounted) {
        _poll?.cancel();
        setState(() => _check = (code: c.code, joinerPublicKey: c.joinerPublicKey));
      }
    } catch (e) {
      debugPrint('MIZAN pairing: $e');
    }
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _approve() async {
    setState(() => _approving = true);
    try {
      await widget.engine.approvePairing(_session!.sessionId, _check!.joinerPublicKey);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _approving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.syncAddDevice, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: Space.sm),
            if (_error != null)
              Text(syncErrorText(l, _error!), style: TextStyle(color: Theme.of(context).colorScheme.error))
            else if (_session == null)
              const LinearProgressIndicator()
            else if (_check == null) ...[
              Text(l.syncAddScan),
              const SizedBox(height: Space.md),
              Center(
                child: ColoredBox(
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: QrImageView(data: _session!.qr, size: 220),
                  ),
                ),
              ),
              const SizedBox(height: Space.sm),
              Text(l.syncWaiting, textAlign: TextAlign.center),
            ] else ...[
              Text(l.syncCheckCode(_check!.code), textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: Space.sm),
              Text(l.syncCheckHint),
              const SizedBox(height: Space.md),
              FilledButton(onPressed: _approving ? null : _approve, child: Text(l.syncApprove)),
              TextButton(onPressed: () => Navigator.pop(context), child: Text(l.commonCancel)),
            ],
          ],
        ),
      ),
    );
  }
}

/// New device: scan the code, or paste it when there is no camera.
class _ScanSheet extends StatefulWidget {
  const _ScanSheet();

  @override
  State<_ScanSheet> createState() => _ScanSheetState();
}

class _ScanSheetState extends State<_ScanSheet> {
  final _text = TextEditingController();
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.syncScan, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: Space.sm),
            SizedBox(
              height: 260,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: MobileScanner(
                  onDetect: (capture) {
                    final value = capture.barcodes.firstOrNull?.rawValue;
                    if (_done || value == null || !value.startsWith('mizan-pair:')) return;
                    _done = true;
                    Navigator.pop(context, value);
                  },
                  errorBuilder: (context, error) => Center(child: Text(l.cameraUnavailable, textAlign: TextAlign.center)),
                ),
              ),
            ),
            const SizedBox(height: Space.md),
            TextField(
              key: const ValueKey('pair-code'),
              controller: _text,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(labelText: l.syncPasteCode),
            ),
            const SizedBox(height: Space.sm),
            FilledButton(onPressed: () => Navigator.pop(context, _text.text.trim()), child: Text(l.commonConfirm)),
          ],
        ),
      ),
    );
  }
}

/// New device: shows its check code and waits for the approval.
class _JoinWaitDialog extends StatefulWidget {
  const _JoinWaitDialog({required this.engine, required this.code});
  final SyncEngine engine;
  final String code;

  @override
  State<_JoinWaitDialog> createState() => _JoinWaitDialogState();
}

class _JoinWaitDialogState extends State<_JoinWaitDialog> {
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _poll = Timer.periodic(const Duration(seconds: 2), (_) async {
      try {
        if (await widget.engine.finishPairing() && mounted) {
          _poll?.cancel();
          Navigator.pop(context, true);
        }
      } catch (e) {
        debugPrint('MIZAN pairing: $e');
      }
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.syncCheckCode(widget.code), textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l.syncJoinWaiting),
          const SizedBox(height: Space.md),
          const LinearProgressIndicator(),
        ],
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.commonCancel))],
    );
  }
}
