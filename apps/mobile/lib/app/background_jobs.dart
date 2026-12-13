import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan_core/mizan_core.dart';

import '../data/repositories/planning_repository.dart';
import '../design/formats.dart';
import '../l10n/gen/app_localizations.dart';
import 'ads.dart';
import 'planning_providers.dart';
import 'providers.dart';
import 'sync_providers.dart';
import 'reminders.dart';

const notificationsKey = 'notify.enabled';

/// Whether reminder notifications are on (off until the user turns them on
/// and grants permission).
class NotificationsEnabled extends Notifier<bool> {
  @override
  bool build() => ref.read(servicesProvider).initialSettings[notificationsKey] == 'true';

  /// Returns false if the system permission was refused.
  Future<bool> set(bool on) async {
    if (on && !await ref.read(remindersProvider).requestPermission()) return false;
    state = on;
    await ref.read(servicesProvider).settings.write(notificationsKey, '$on');
    if (!on) await ref.read(remindersProvider).replaceAll(const [], channelName: '');
    return true;
  }
}

final notificationsEnabledProvider = NotifierProvider<NotificationsEnabled, bool>(NotificationsEnabled.new);

/// Work that runs while the app is open: records due recurring items once
/// per start, raises budget alerts, and keeps reminders in step with data.
class BackgroundJobs extends ConsumerStatefulWidget {
  const BackgroundJobs({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<BackgroundJobs> createState() => _BackgroundJobsState();
}

class _BackgroundJobsState extends ConsumerState<BackgroundJobs> {
  bool _ranRecurring = false;
  bool _scheduling = false;
  bool _again = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_ranRecurring) {
      _ranRecurring = true;
      _runRecurring();
      _runAutoBackup();
      // After unlock, so Google's consent form never covers the PIN screen.
      unawaited(Ads.start());
    }
  }

  Future<void> _runRecurring() async {
    final services = ref.read(servicesProvider);
    final base = ref.read(settingsProvider).baseCurrency;
    final created = await services.planning.runDueRecurrences(
      today: DateTime.now(),
      baseCurrency: base,
      rateFor: (from) => services.rates.latest(from, base),
    );
    if (created > 0 && mounted) {
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).recurringCreated(created))));
    }
  }

  /// Once a day, a short while after the app opens, so it never slows the
  /// start. A failure is retried on the next start; the person is not told
  /// unless they open the backup screen.
  Future<void> _runAutoBackup() async {
    try {
      final auto = await ref.read(autoBackupProvider);
      if (auto == null) return;
      await Future<void>.delayed(const Duration(seconds: 10));
      if (!mounted) return;
      await auto.runIfDue();
    } catch (e) {
      debugPrint('MIZAN auto backup: $e');
    }
  }

  Future<void> _checkBudgets() async {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final services = ref.read(servicesProvider);
    final budgets = ref.read(budgetsProvider).value;
    final period = ref.read(currentPeriodProvider);
    final totals = ref.read(periodTotalsProvider(period)).value;
    final spending = ref.read(categorySpendingProvider(period)).value;
    final categories = ref.read(categoriesProvider).value ?? const [];
    final base = ref.read(settingsProvider).baseCurrency;
    if (budgets == null || totals == null || spending == null) return;
    for (final b in budgets.where((b) => b.scope == 'month')) {
      final spent = b.categoryId == null ? totals.expenses : Money(spending[b.categoryId] ?? 0, base);
      final status = BudgetStatus(limit: b.amount, spent: spent);
      if (status.reached.isEmpty) continue;
      final fresh = await services.planning.takeNewAlerts(b.id, period.start, status);
      if (fresh.isEmpty || !mounted) continue;
      final name = b.categoryId == null ? l.budgetMonthly : (findCategory(categories, b.categoryId!)?.name(lang) ?? '');
      final text = l.budgetAlert(name, fresh.last);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(text)));
      if (ref.read(notificationsEnabledProvider)) {
        await ref.read(remindersProvider).showNow(b.id.hashCode & 0x7fffffff, l.notificationsTitle, text, channelName: l.notifChannelName);
      }
    }
  }

  Future<void> _reschedule() async {
    if (_scheduling) {
      _again = true;
      return;
    }
    _scheduling = true;
    try {
      do {
        _again = false;
        if (!mounted || !ref.read(notificationsEnabledProvider)) return;
        final l = AppLocalizations.of(context);
        final ctx = context;
        final items = buildReminders(
          now: DateTime.now(),
          bills: ref.read(billsProvider).value ?? const [],
          dues: ref.read(duesProvider).value ?? const [],
          debts: ref.read(debtsProvider).value ?? const <Debt>[],
          recurrences: ref.read(recurrencesProvider).value ?? const [],
          texts: ReminderTexts(
            title: l.notificationsTitle,
            billDue: l.alertBillDue,
            installmentDue: l.notifInstallmentDue,
            recurring: (name, date) => l.alertRecurring(name.isEmpty ? l.recurringTitle : name, date),
            formatDate: (d) => formatDate(ctx, d),
          ),
        );
        await ref.read(remindersProvider).replaceAll(items, channelName: l.notifChannelName);
      } while (_again);
    } catch (e) {
      debugPrint('MIZAN reminders: $e');
    } finally {
      _scheduling = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    void budgets(_, _) => _checkBudgets();
    ref.listen(budgetsProvider, budgets);
    ref.listen(periodTotalsProvider(ref.watch(currentPeriodProvider)), budgets);
    ref.listen(categorySpendingProvider(ref.watch(currentPeriodProvider)), budgets);
    void plan(_, _) => _reschedule();
    ref.listen(duesProvider, plan);
    ref.listen(debtsProvider, plan);
    ref.listen(recurrencesProvider, plan);
    ref.listen(notificationsEnabledProvider, plan);
    return widget.child;
  }
}
