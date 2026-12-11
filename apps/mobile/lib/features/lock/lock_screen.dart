import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../design/mizan_logo.dart';
import '../../design/spacing.dart';
import '../../l10n/gen/app_localizations.dart';
import 'pin_pad.dart';

/// Lock screen (PRD screen 47). Shows no financial data.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  static const _maxAttempts = 5;
  static const _lockout = Duration(seconds: 30);

  final _pad = GlobalKey<PinPadState>();
  int _failures = 0;
  DateTime? _lockedUntil;
  String? _error;
  Timer? _ticker;
  int? _pinLength;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _loadPinLength();
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryBiometrics());
  }

  Future<void> _loadPinLength() async {
    final settings = await ref.read(servicesProvider).settings.readAll();
    if (mounted) setState(() => _pinLength = int.tryParse(settings['security.pin_length'] ?? '') ?? 6);
  }

  Future<void> _tryBiometrics() async {
    final state = ref.read(settingsProvider);
    if (!state.biometricsEnabled || !mounted) return;
    final services = ref.read(servicesProvider);
    final reason = AppLocalizations.of(context).biometricReason;
    if (await services.biometrics.authenticate(reason)) {
      ref.read(lockProvider.notifier).unlock();
    }
  }

  Future<void> _check(String pin) async {
    if (_checking) return;
    setState(() => _checking = true);
    final services = ref.read(servicesProvider);
    final hash = await services.keyStore.pinHash();
    final ok = hash != null && await (await services.pinHasher()).verify(pin, hash);
    if (!mounted) return;
    if (ok) {
      ref.read(lockProvider.notifier).unlock();
      return;
    }
    final l = AppLocalizations.of(context);
    _failures++;
    _pad.currentState?.clear();
    setState(() {
      _checking = false;
      _error = l.pinWrong;
      if (_failures >= _maxAttempts) {
        _failures = 0;
        _lockedUntil = DateTime.now().add(_lockout);
        _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
        _tick();
      }
    });
  }

  void _tick() {
    final until = _lockedUntil;
    if (until == null) return;
    final left = until.difference(DateTime.now()).inSeconds;
    setState(() {
      if (left <= 0) {
        _lockedUntil = null;
        _error = null;
        _ticker?.cancel();
      } else {
        _error = AppLocalizations.of(context).pinLockedOut(left);
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final length = _pinLength;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Space.xl),
            child: Column(
              children: [
                const MizanLogo(size: 72),
                const SizedBox(height: Space.lg),
                Text(l.unlockTitle, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: Space.xl),
                if (length != null)
                  PinPad(
                    key: _pad,
                    length: length,
                    title: l.pinEnter,
                    errorText: _error,
                    enabled: _lockedUntil == null && !_checking,
                    onCompleted: _check,
                    extraAction: settings.biometricsEnabled
                        ? IconButton(
                            onPressed: _tryBiometrics,
                            icon: const Icon(Icons.fingerprint_rounded, size: 32),
                            tooltip: l.useBiometrics,
                          )
                        : null,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
