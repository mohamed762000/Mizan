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
    this.monthStartDay = 1,
    this.lockTimeoutSeconds = 60,
    this.secureScreen = true,
  });

  final String languageCode;
  final ThemeMode themeMode;
  final Currency baseCurrency;
  final bool onboardingDone;
  final bool hideBalances;
  final bool lockEnabled;
  final bool biometricsEnabled;

  /// First day of the financial month, 1..28 (PRD §10).
  final int monthStartDay;

  /// How long the app may stay in the background before it asks for the
  /// PIN again. 0 = immediately.
  final int lockTimeoutSeconds;

  /// Android: block screenshots and hide previews (FLAG_SECURE).
  final bool secureScreen;

  Locale get locale => Locale(languageCode);

  AppSettingsState copyWith({
    String? languageCode,
    ThemeMode? themeMode,
    Currency? baseCurrency,
    bool? onboardingDone,
    bool? hideBalances,
    bool? lockEnabled,
    bool? biometricsEnabled,
    int? monthStartDay,
    int? lockTimeoutSeconds,
    bool? secureScreen,
  }) =>
      AppSettingsState(
        languageCode: languageCode ?? this.languageCode,
        themeMode: themeMode ?? this.themeMode,
        baseCurrency: baseCurrency ?? this.baseCurrency,
        onboardingDone: onboardingDone ?? this.onboardingDone,
        hideBalances: hideBalances ?? this.hideBalances,
        lockEnabled: lockEnabled ?? this.lockEnabled,
        biometricsEnabled: biometricsEnabled ?? this.biometricsEnabled,
        monthStartDay: monthStartDay ?? this.monthStartDay,
        lockTimeoutSeconds: lockTimeoutSeconds ?? this.lockTimeoutSeconds,
        secureScreen: secureScreen ?? this.secureScreen,
      );
}

abstract final class SettingKeys {
  static const language = 'app.language';
  static const theme = 'app.theme';
  static const baseCurrency = 'app.base_currency';
  static const onboardingDone = 'app.onboarding_done';
  static const hideBalances = 'app.hide_balances';
  static const biometrics = 'security.biometrics';
  static const monthStartDay = 'budget.month_start_day';
  static const lockTimeout = 'security.lock_timeout';
  static const secureScreen = 'security.secure_screen';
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
      monthStartDay: (int.tryParse(s[SettingKeys.monthStartDay] ?? '') ?? 1).clamp(1, 28),
      lockTimeoutSeconds: int.tryParse(s[SettingKeys.lockTimeout] ?? '') ?? 60,
      secureScreen: s[SettingKeys.secureScreen] != 'false',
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

  /// Only changes how future periods are drawn; no stored record changes.
  Future<void> setMonthStartDay(int day) async {
    final value = day.clamp(1, 28);
    state = state.copyWith(monthStartDay: value);
    await _services.settings.write(SettingKeys.monthStartDay, '$value');
  }

  Future<void> setLockTimeout(int seconds) async {
    state = state.copyWith(lockTimeoutSeconds: seconds);
    await _services.settings.write(SettingKeys.lockTimeout, '$seconds');
  }

  Future<void> setSecureScreen(bool on) async {
    state = state.copyWith(secureScreen: on);
    await _services.settings.write(SettingKeys.secureScreen, '$on');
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

final categoriesProvider = StreamProvider<List<Category>>(
  (ref) => ref.watch(servicesProvider).categories.watchAll(includeArchived: true),
);

final allAccountsProvider = StreamProvider<List<Account>>(
  (ref) => ref.watch(servicesProvider).accounts.watchAll(includeArchived: true),
);

final _postingTotalsProvider = StreamProvider<Map<String, int>>(
  (ref) => ref.watch(servicesProvider).transactions.watchPostingTotals(),
);

/// Current balance of every account (PRD §26.1).
final balancesProvider = Provider<Map<String, Money>>((ref) {
  final accounts = ref.watch(allAccountsProvider).value ?? const <Account>[];
  final totals = ref.watch(_postingTotalsProvider).value ?? const <String, int>{};
  return {
    for (final a in accounts) a.id: a.openingBalance + Money(totals[a.id] ?? 0, a.currency),
  };
});

/// The financial month that contains today.
final currentPeriodProvider = Provider<FinancialPeriod>((ref) {
  final startDay = ref.watch(settingsProvider.select((s) => s.monthStartDay));
  return FinancialPeriod.containing(DateTime.now(), startDay);
});

final periodTotalsProvider = StreamProvider.family<PeriodTotals, FinancialPeriod>((ref, period) {
  final base = ref.watch(settingsProvider.select((s) => s.baseCurrency));
  return ref.watch(servicesProvider).transactions.watchTotals(period.start, period.end, base);
});

class TxFilterController extends Notifier<TxFilter> {
  @override
  TxFilter build() {
    final p = ref.read(currentPeriodProvider);
    return TxFilter(from: p.start, to: p.end);
  }

  void set(TxFilter filter) => state = filter;
}

final txFilterProvider = NotifierProvider<TxFilterController, TxFilter>(TxFilterController.new);

final txListProvider = StreamProvider<List<Tx>>(
  (ref) => ref.watch(servicesProvider).transactions.watch(ref.watch(txFilterProvider)),
);

final txByIdProvider = StreamProvider.family<Tx?, String>(
  (ref, id) => ref.watch(servicesProvider).transactions.watchById(id),
);

final txChildrenProvider = StreamProvider.family<List<Tx>, String>(
  (ref, id) => ref.watch(servicesProvider).transactions.watchChildren(id),
);

final accountTxProvider = StreamProvider.family<List<Tx>, String>(
  (ref, accountId) => ref.watch(servicesProvider).transactions.watch(TxFilter(accountId: accountId), limit: 200),
);

final trashProvider = StreamProvider<List<Tx>>((ref) => ref.watch(servicesProvider).transactions.watchTrash());

final activityProvider = StreamProvider<List<ActivityEntry>>((ref) => ref.watch(servicesProvider).activity.watch());

final ratesProvider = StreamProvider<List<ExchangeRate>>((ref) => ref.watch(servicesProvider).rates.watchAll());

/// Looks up a category by id from the loaded list.
Category? findCategory(List<Category> all, String id) {
  for (final c in all) {
    if (c.id == id) return c;
  }
  return null;
}
