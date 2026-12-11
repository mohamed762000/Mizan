import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/background_jobs.dart';
import '../../app/providers.dart';
import '../../design/spacing.dart';
import '../../design/widgets.dart';
import '../../l10n/gen/app_localizations.dart';

/// Settings (PRD screen 46) – Phase 1 subset: language and appearance.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final arabic = settings.languageCode == 'ar';
    return Scaffold(
      appBar: AppBar(title: Text(l.moreSettings)),
      body: ListView(
        padding: const EdgeInsets.all(Space.lg),
        children: [
          SectionCard(
            icon: Icons.language_rounded,
            title: l.settingsLanguage,
            child: SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'ar', label: Text(l.languageArabic)),
                ButtonSegment(value: 'en', label: Text(l.languageEnglish)),
              ],
              selected: {settings.languageCode},
              onSelectionChanged: (s) => controller.setLanguage(s.first),
            ),
          ),
          const SizedBox(height: Space.md),
          SectionCard(
            icon: Icons.palette_rounded,
            title: l.settingsAppearance,
            child: SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(value: ThemeMode.system, label: Text(l.themeSystem)),
                ButtonSegment(value: ThemeMode.light, label: Text(l.themeLight)),
                ButtonSegment(value: ThemeMode.dark, label: Text(l.themeDark)),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (s) => controller.setThemeMode(s.first),
            ),
          ),
          const SizedBox(height: Space.md),
          SectionCard(
            icon: Icons.currency_exchange_rounded,
            title: l.settingsBaseCurrency,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${arabic ? settings.baseCurrency.nameAr : settings.baseCurrency.nameEn} (${settings.baseCurrency.code})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: Space.xs),
                EmptyHint(l.settingsBaseCurrencyLocked),
              ],
            ),
          ),
          const SizedBox(height: Space.md),
          SectionCard(
            icon: Icons.lock_rounded,
            title: l.settingsSecurity,
            child: Text(settings.lockEnabled ? l.settingsLockOn : l.settingsLockOff),
          ),
          const SizedBox(height: Space.md),
          SectionCard(
            icon: Icons.notifications_rounded,
            title: l.settingsNotifications,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  key: const ValueKey('notifications-switch'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.settingsNotificationsOn),
                  value: ref.watch(notificationsEnabledProvider),
                  onChanged: (on) async {
                    final messenger = ScaffoldMessenger.of(context);
                    final ok = await ref.read(notificationsEnabledProvider.notifier).set(on);
                    if (!ok) messenger.showSnackBar(SnackBar(content: Text(l.notifPermissionHint)));
                  },
                ),
                EmptyHint(l.notifPermissionHint),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
