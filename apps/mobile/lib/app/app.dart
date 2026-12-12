import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../design/arabic_material_localizations.dart';
import '../design/mizan_logo.dart';
import '../design/theme.dart';
import '../l10n/gen/app_localizations.dart';
import 'providers.dart';
import 'router.dart';
import 'sync_providers.dart';

class MizanApp extends ConsumerStatefulWidget {
  const MizanApp({super.key});

  @override
  ConsumerState<MizanApp> createState() => _MizanAppState();
}

class _MizanAppState extends ConsumerState<MizanApp> with WidgetsBindingObserver {
  static const _privacy = MethodChannel('mizan/privacy');

  /// True while the app is in the background: a cover hides balances in the
  /// app switcher (iOS cannot block screenshots; Android also uses
  /// FLAG_SECURE). Never shown for screenshots the person takes.
  bool _covered = false;
  DateTime? _leftAt;
  Timer? _startSync;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _applySecure(ref.read(settingsProvider).secureScreen);
    // Catch up with other devices shortly after start, without delaying it.
    _startSync = Timer(const Duration(seconds: 3), () {
      if (mounted) unawaited(syncQuietly(ref.read(syncEngineProvider)));
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _startSync?.cancel();
    super.dispose();
  }

  Future<void> _applySecure(bool on) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _privacy.invokeMethod<void>('setSecure', {'on': on});
    } on MissingPluginException {
      // Not running on a device (tests).
    } on PlatformException catch (e) {
      debugPrint('MIZAN privacy: $e');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        final left = _leftAt;
        _leftAt = null;
        final timeout = ref.read(settingsProvider).lockTimeoutSeconds;
        if (left != null && DateTime.now().difference(left).inSeconds >= timeout) {
          ref.read(lockProvider.notifier).lock();
        }
        setState(() => _covered = false);
        unawaited(syncQuietly(ref.read(syncEngineProvider)));
      case AppLifecycleState.inactive:
        // On Android a screenshot or the notification shade also makes the
        // app briefly inactive; covering then put the logo in screenshots.
        // Android hides the app switcher preview with FLAG_SECURE (or the
        // cover below on pause), so it is only needed here on iOS, where the
        // switcher snapshot is taken while inactive.
        if (defaultTargetPlatform != TargetPlatform.android) setState(() => _covered = true);
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        _leftAt ??= DateTime.now();
        setState(() => _covered = true);
      case AppLifecycleState.detached:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    ref.listen(settingsProvider.select((s) => s.secureScreen), (_, on) => _applySecure(on));
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: MizanTheme.light(),
      darkTheme: MizanTheme.dark(),
      themeMode: settings.themeMode,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      // Ours first, so Arabic date fields accept typed dates.
      localizationsDelegates: const [
        ArabicMaterialLocalizationsDelegate(),
        ...AppLocalizations.localizationsDelegates,
      ],
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => Stack(
        children: [
          ?child,
          if (_covered)
            Positioned.fill(
              child: ColoredBox(
                key: const ValueKey('privacy-cover'),
                color: Theme.of(context).colorScheme.surface,
                child: const Center(child: MizanLogo(size: 72)),
              ),
            ),
        ],
      ),
    );
  }
}

/// Shown when startup fails (for example the encrypted database cannot be
/// opened). Uses no localizations because they may not be loaded.
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: MizanTheme.light(),
      home: const Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'تعذر فتح بيانات ميزان بأمان. أعد تشغيل التطبيق.\n\n'
              'MIZAN could not open your data securely. Please restart the app.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
