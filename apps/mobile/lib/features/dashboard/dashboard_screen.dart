import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan_core/mizan_core.dart';

import '../../app/planning_providers.dart';
import '../../app/providers.dart';
import '../../app/router.dart';
import '../../data/repositories/planning_repository.dart';
import '../../design/colors.dart';
import '../../design/formats.dart';
import '../../design/mizan_logo.dart';
import '../budgets/budgets_screen.dart';
import '../recurring/recurring_screen.dart';
import '../../data/models.dart';
import '../../design/money_text.dart';
import '../../design/spacing.dart';
import '../../design/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import 'dashboard_customize_sheet.dart';

/// Dashboard (PRD §4). Cards for features built in later phases show an
/// honest empty state rather than made-up numbers.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final prefs = ref.watch(dashboardPrefsProvider).value;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: Space.lg,
        title: const _BrandTitle(),
        actions: [
          IconButton(
            key: const ValueKey('open-search'),
            tooltip: l.searchTitle,
            icon: const Icon(Icons.search_rounded),
            onPressed: () => context.push(Routes.search),
          ),
          IconButton(
            key: const ValueKey('open-notifications'),
            tooltip: l.notificationsTitle,
            icon: Badge(
              isLabelVisible: ref.watch(alertsProvider).isNotEmpty,
              label: Text('${ref.watch(alertsProvider).length}'),
              child: const Icon(Icons.notifications_rounded),
            ),
            onPressed: () => context.push(Routes.notifications),
          ),
          IconButton(
            key: const ValueKey('toggle-balances'),
            tooltip: settings.hideBalances ? l.dashboardShowBalances : l.dashboardHideBalances,
            icon: Icon(settings.hideBalances ? Icons.visibility_off_rounded : Icons.visibility_rounded),
            onPressed: () => ref.read(settingsProvider.notifier).toggleHideBalances(),
          ),
          IconButton(
            key: const ValueKey('customize-dashboard'),
            tooltip: l.dashboardCustomize,
            icon: const Icon(Icons.tune_rounded),
            onPressed: prefs == null ? null : () => showDashboardCustomizeSheet(context, prefs),
          ),
        ],
      ),
      body: prefs == null
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                final cards = [
                  for (final pref in prefs)
                    if (pref.visible) _DashboardCardView(card: pref.card),
                ];
                final columns = constraints.maxWidth >= kTabletBreakpoint ? 2 : 1;
                if (columns == 1) {
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 96),
                    itemCount: cards.length,
                    separatorBuilder: (_, _) => const SizedBox(height: Space.md),
                    itemBuilder: (_, i) => cards[i],
                  );
                }
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(Space.lg),
                  child: Wrap(
                    spacing: Space.md,
                    runSpacing: Space.md,
                    children: [
                      for (final card in cards)
                        SizedBox(width: (constraints.maxWidth - Space.lg * 2 - Space.md) / 2, child: card),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class _DashboardCardView extends ConsumerWidget {
  const _DashboardCardView({required this.card});

  final DashboardCard card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final (icon, title, empty) = cardInfo(card, l);
    if (card == DashboardCard.totalBalance) return const _TotalBalanceCard();
    if (card == DashboardCard.monthlyIncome || card == DashboardCard.monthlyExpenses) {
      return _MonthTotalCard(income: card == DashboardCard.monthlyIncome);
    }
    final hidden = ref.watch(settingsProvider.select((s) => s.hideBalances));
    String m(Money v) => moneyLabel(context, v, hidden: hidden);
    final child = switch (card) {
      DashboardCard.budgetRemaining => () {
          final status = ref.watch(monthlyBudgetStatusProvider);
          if (status == null) return EmptyHint(empty);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                status.remaining.isNegative ? l.budgetOver(m(-status.remaining)) : l.budgetRemaining(m(status.remaining)),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: Space.xs),
              BudgetBar(status),
              const SizedBox(height: Space.xs),
              EmptyHint(l.budgetSpentOf(m(status.spent), m(status.limit))),
            ],
          );
        }(),
      DashboardCard.dueBills => () {
          final soon = ref
              .watch(alertsProvider)
              .where((a) => a.kind == AlertKind.billDue || a.kind == AlertKind.billOverdue)
              .toList();
          if ((ref.watch(billsProvider).value ?? const []).isEmpty) return EmptyHint(empty);
          if (soon.isEmpty) return EmptyHint(l.cardNoBillsDue);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final a in soon.take(3)) Text(alertText(context, a))],
          );
        }(),
      DashboardCard.upcomingDebts => () {
          final debts = (ref.watch(debtsProvider).value ?? const <Debt>[]).where((d) => !d.closed).toList();
          if (debts.isEmpty) return EmptyHint(empty);
          final limit = DateTime(today().year, today().month, today().day + 30);
          final next = [
            for (final d in debts)
              if (d.nextInstallment?.dueDate != null && !d.nextInstallment!.dueDate!.isAfter(limit)) d,
          ]..sort((a, b) => a.nextInstallment!.dueDate!.compareTo(b.nextInstallment!.dueDate!));
          if (next.isEmpty) return EmptyHint(l.cardNoDebtsDue);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final d in next.take(3))
                Text('${d.counterparty} · ${l.debtNext(m(d.nextInstallment!.amount - d.nextInstallment!.paid), formatDate(context, d.nextInstallment!.dueDate!))}'),
            ],
          );
        }(),
      DashboardCard.savingsGoals => () {
          final goals = (ref.watch(goalsProvider).value ?? const <Goal>[]).where((g) => !g.archived && !g.isEmergencyFund).toList();
          if (goals.isEmpty) return EmptyHint(empty);
          final target = goals.fold<int>(0, (s, g) => s + g.target.minor);
          final saved = goals.fold<int>(0, (s, g) => s + g.saved.minor.clamp(0, g.target.minor));
          final percent = target == 0 ? 100 : saved * 100 ~/ target;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.cardGoalsSummary(goals.length, percent)),
              const SizedBox(height: Space.xs),
              LinearProgressIndicator(value: percent / 100),
            ],
          );
        }(),
      DashboardCard.emergencyFund => () {
          final fund = (ref.watch(goalsProvider).value ?? const <Goal>[]).where((g) => g.isEmergencyFund && !g.archived).firstOrNull;
          if (fund == null) return EmptyHint(empty);
          final p = GoalProgress(target: fund.target, saved: fund.saved);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.goalSaved(m(fund.saved), m(fund.target), p.percent)),
              const SizedBox(height: Space.xs),
              LinearProgressIndicator(value: p.percent / 100),
            ],
          );
        }(),
      DashboardCard.alerts => () {
          final alerts = ref.watch(alertsProvider);
          if (alerts.isEmpty) return EmptyHint(l.notificationsEmpty);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final a in alerts.take(3)) Text('• ${alertText(context, a)}')],
          );
        }(),
      _ => EmptyHint(empty),
    };
    final route = switch (card) {
      DashboardCard.budgetRemaining => Routes.budgets,
      DashboardCard.dueBills => '/budgets/bills',
      DashboardCard.upcomingDebts => Routes.debts,
      DashboardCard.savingsGoals => '/budgets/goals',
      DashboardCard.emergencyFund => '/budgets/emergency',
      DashboardCard.alerts => Routes.notifications,
      _ => null,
    };
    final section = SectionCard(icon: icon, title: title, child: child);
    if (route == null) return section;
    return GestureDetector(
      // Tab roots switch tabs; other screens open on top.
      onTap: () => route == Routes.budgets || route == Routes.debts ? context.go(route) : context.push(route),
      child: section,
    );
  }
}

(IconData, String, String) cardInfo(DashboardCard card, AppLocalizations l) => switch (card) {
      DashboardCard.totalBalance => (Icons.account_balance_wallet_rounded, l.cardTotalBalance, ''),
      DashboardCard.monthlyIncome => (Icons.south_west_rounded, l.cardMonthlyIncome, l.cardEmptyTransactions),
      DashboardCard.monthlyExpenses => (Icons.north_east_rounded, l.cardMonthlyExpenses, l.cardEmptyTransactions),
      DashboardCard.budgetRemaining => (Icons.pie_chart_rounded, l.cardBudgetRemaining, l.cardEmptyBudget),
      DashboardCard.upcomingDebts => (Icons.handshake_rounded, l.cardUpcomingDebts, l.cardEmptyDebts),
      DashboardCard.dueBills => (Icons.receipt_rounded, l.cardDueBills, l.cardEmptyBills),
      DashboardCard.savingsGoals => (Icons.flag_rounded, l.cardSavingsGoals, l.cardEmptyGoals),
      DashboardCard.emergencyFund => (Icons.health_and_safety_rounded, l.cardEmergencyFund, l.cardEmptyEmergency),
      DashboardCard.charts => (Icons.show_chart_rounded, l.cardCharts, l.cardEmptyTransactions),
      DashboardCard.healthScore => (Icons.favorite_rounded, l.cardHealthScore, l.cardEmptyHealth),
      DashboardCard.alerts => (Icons.notifications_rounded, l.cardAlerts, l.cardEmptyAlerts),
    };

/// Sum of account balances per currency. Accounts in other currencies are
/// listed separately rather than converted with a guessed rate.
class _TotalBalanceCard extends ConsumerWidget {
  const _TotalBalanceCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);
    final accounts = ref.watch(accountsProvider).value ?? const <Account>[];
    final balances = ref.watch(balancesProvider);

    final totals = <Currency, Money>{};
    for (final account in accounts) {
      final balance = balances[account.id] ?? account.openingBalance;
      totals[account.currency] = (totals[account.currency] ?? Money.zero(account.currency)) + balance;
    }
    final base = totals.remove(settings.baseCurrency) ?? Money.zero(settings.baseCurrency);

    return Card(
      color: theme.colorScheme.secondary,
      child: Padding(
        padding: const EdgeInsets.all(Space.xl),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: theme.colorScheme.onSecondary),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.cardTotalBalance, style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSecondary)),
              const SizedBox(height: Space.sm),
              MoneyText(
                base,
                hidden: settings.hideBalances,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: theme.colorScheme.onSecondary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              for (final other in totals.values)
                MoneyText(
                  other,
                  hidden: settings.hideBalances,
                  style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSecondary),
                ),
              const SizedBox(height: Space.sm),
              Text(
                l.cardAccountsCount(accounts.length),
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSecondary.withValues(alpha: 0.75)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Income or expenses of the current financial month, in the base currency.
class _MonthTotalCard extends ConsumerWidget {
  const _MonthTotalCard({required this.income});

  final bool income;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final hidden = ref.watch(settingsProvider.select((s) => s.hideBalances));
    final period = ref.watch(currentPeriodProvider);
    final totals = ref.watch(periodTotalsProvider(period)).value;
    final card = income ? DashboardCard.monthlyIncome : DashboardCard.monthlyExpenses;
    final (icon, title, _) = cardInfo(card, l);
    final value = totals == null ? null : (income ? totals.income : totals.expenses);
    return SectionCard(
      icon: icon,
      title: title,
      child: value == null
          ? const LinearProgressIndicator()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MoneyText(value, hidden: hidden, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                if (!income)
                  Text(
                    l.cardNet(hidden ? '••••' : formatMoney(totals!.net, arabic: Localizations.localeOf(context).languageCode == 'ar')),
                    style: theme.textTheme.bodyMedium,
                  ),
              ],
            ),
    );
  }
}


/// The app name as the home screen title: the mark next to a bold,
/// gradient wordmark in the brand colours. Shrinks to fit narrow screens.
class _BrandTitle extends StatelessWidget {
  const _BrandTitle();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final gradient = LinearGradient(
      colors: dark ? const [MizanColors.white, Color(0xFF93C5FD)] : const [MizanColors.navy, MizanColors.blue],
    );
    final latin = Localizations.localeOf(context).languageCode != 'ar';
    return Semantics(
      header: true,
      label: l.appName,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          MizanLogo(size: 36, onDark: dark),
          const SizedBox(width: Space.sm),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (bounds) => gradient.createShader(Offset.zero & bounds.size),
                child: Text(
                  l.appName,
                  key: const ValueKey('brand-title'),
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                    letterSpacing: latin ? 3 : 0,
                    color: MizanColors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
