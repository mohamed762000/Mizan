import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan_core/mizan_core.dart';

import '../data/models.dart';
import 'services.dart';

/// Overridden in `main` with the real services.
final servicesProvider = Provider<AppServices>((ref) => throw UnimplementedError('servicesProvider not overridden'));

@immutable
class AppSettingsState {
  const AppSettingsState({
    required this.languageCode,
    required this.themeMode,
    required this.baseCurrency,
    required this.onboardingDone,
    required this.hideBalances,
    required this.lockEnabled,
    required this.biometricsEnabled,
  });

  final String languageCode;
  final ThemeMode themeMode;
  final Currency baseCurrency;
  final bool onboardingDone;
  final bool hideBalances;
  final bool lockEnabled;
  final bool biometricsEnabled;

  Locale get locale => Locale(languageCode);

  AppSettingsState copyWith({
    String? languageCode,
    ThemeMode? themeMode,
    Currency? baseCurrency,
    bool? onboardingDone,
    bool? hideBalances,
    bool? lockEnabled,
    bool? biometricsEnabled,
  }) =>
      AppSettingsState(
        languageCode: languageCode ?? this.languageCode,
        themeMode: themeMode ?? this.themeMode,
        baseCurrency: baseCurrency ?? this.baseCurrency,
        onboardingDone: onboardingDone ?? this.onboardingDone,
        hideBalances: hideBalances ?? this.hideBalances,
        lockEnabled: lockEnabled ?? this.lockEnabled,
        biometricsEnabled: biometricsEnabled ?? this.biometricsEnabled,
      );
}

abstract final class SettingKeys {
  static const language = 'app.language';
  static const theme = 'app.theme';
  static const baseCurrency = 'app.base_currency';
  static const onboardingDone = 'app.onboarding_done';
  static const hideBalances = 'app.hide_balances';
  static const biometrics = 'security.biometrics';
}

class SettingsController extends Notifier<AppSettingsState> {
  AppServices get _services => ref.read(servicesProvider);

  @override
  AppSettingsState build() {
    final services = ref.watch(servicesProvider);
    final s = services.initialSettings;
    return AppSettingsState(
      // Arabic is the default language (PRD §2).
      languageCode: s[SettingKeys.language] ?? 'ar',
      themeMode: ThemeMode.values.asNameMap()[s[SettingKeys.theme]] ?? ThemeMode.system,
      baseCurrency: Currencies.all.firstWhere(
        (c) => c.code == s[SettingKeys.baseCurrency],
        orElse: () => Currencies.egp,
      ),
      onboardingDone: s[SettingKeys.onboardingDone] == 'true',
      hideBalances: s[SettingKeys.hideBalances] == 'true',
      lockEnabled: services.hasPin,
      biometricsEnabled: s[SettingKeys.biometrics] == 'true',
    );
  }

  Future<void> setLanguage(String code) async {
    state = state.copyWith(languageCode: code);
    await _services.settings.write(SettingKeys.language, code);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _services.settings.write(SettingKeys.theme, mode.name);
  }

  Future<void> setBaseCurrency(Currency currency) async {
    state = state.copyWith(baseCurrency: currency);
    await _services.settings.write(SettingKeys.baseCurrency, currency.code);
  }

  Future<void> toggleHideBalances() async {
    state = state.copyWith(hideBalances: !state.hideBalances);
    await _services.settings.write(SettingKeys.hideBalances, '${state.hideBalances}');
  }

  /// Stores a PIN hash (or removes the lock when [pin] is null).
  Future<void> setPin(String? pin, {required bool biometrics}) async {
    final hash = pin == null ? null : await (await _services.pinHasher()).hash(pin);
    await _services.keyStore.setPinHash(hash);
    await _services.settings.write(SettingKeys.biometrics, '${pin != null && biometrics}');
    state = state.copyWith(lockEnabled: pin != null, biometricsEnabled: pin != null && biometrics);
  }

  Future<void> completeOnboarding() async {
    await _services.settings.write(SettingKeys.onboardingDone, 'true');
    state = state.copyWith(onboardingDone: true);
  }
}

final settingsProvider = NotifierProvider<SettingsController, AppSettingsState>(SettingsController.new);

/// Whether the app is unlocked for this session.
class LockController extends Notifier<bool> {
  @override
  bool build() => !ref.read(settingsProvider).lockEnabled;

  void unlock() => state = true;
  void lock() {
    if (ref.read(settingsProvider).lockEnabled) state = false;
  }
}

final lockProvider = NotifierProvider<LockController, bool>(LockController.new);

final accountsProvider = StreamProvider<List<Account>>(
  (ref) => ref.watch(servicesProvider).accounts.watchAll(),
);

final dashboardPrefsProvider = StreamProvider<List<DashboardCardPref>>(
  (ref) => ref.watch(servicesProvider).dashboard.watch(),
);
