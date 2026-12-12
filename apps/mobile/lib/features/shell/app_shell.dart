import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan_core/mizan_core.dart';

import '../../app/router.dart';
import '../capture/smart_entry.dart';
import '../../design/spacing.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../data/repositories/planning_repository.dart';
import '../common/coming_soon_screen.dart';
import '../debts/debts_screen.dart';

/// Five-tab navigation (PRD §3) with the (+) button on every tab, except
/// where [showsQuickAdd] says no.
/// Phones get a bottom bar; tablets get a side rail.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell, this.location = ''});

  final StatefulNavigationShell shell;

  /// Current path, to hide the (+) button where it does not belong.
  final String location;

  static const _noQuickAdd = {
    '/budgets/emergency',
    '/budgets/close',
    '/budgets/can-buy',
  };

  /// No (+) on the screens listed above, nor on any page opened from "More"
  /// (the More list itself keeps it).
  static bool showsQuickAdd(String location) =>
      !_noQuickAdd.contains(location) && !location.startsWith('${Routes.more}/');

  void _select(int index) => shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final destinations = [
      (Icons.home_outlined, Icons.home_rounded, l.navHome),
      (Icons.receipt_long_outlined, Icons.receipt_long_rounded, l.navTransactions),
      (Icons.pie_chart_outline_rounded, Icons.pie_chart_rounded, l.navBudgets),
      (Icons.handshake_outlined, Icons.handshake_rounded, l.navDebts),
      (Icons.menu_rounded, Icons.menu_open_rounded, l.navMore),
    ];
    final showFab = showsQuickAdd(location);
    final fab = FloatingActionButton(
      key: const ValueKey('quick-add'),
      tooltip: l.quickAdd,
      onPressed: () => _showQuickAdd(context, ref),
      child: const Icon(Icons.add_rounded, size: 30),
    );

    final wide = MediaQuery.sizeOf(context).width >= kTabletBreakpoint;
    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: _select,
              labelType: NavigationRailLabelType.all,
              leading: showFab ? Padding(padding: const EdgeInsets.symmetric(vertical: Space.lg), child: fab) : null,
              destinations: [
                for (final (icon, selected, label) in destinations)
                  NavigationRailDestination(icon: Icon(icon), selectedIcon: Icon(selected), label: Text(label)),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: shell),
          ],
        ),
      );
    }
    return Scaffold(
      body: shell,
      floatingActionButton: showFab ? fab : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: _select,
        destinations: [
          for (final (icon, selected, label) in destinations)
            NavigationDestination(icon: Icon(icon), selectedIcon: Icon(selected), label: label),
        ],
      ),
    );
  }

  Future<void> _showQuickAdd(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final actions = [
      (Feature.smart, Icons.auto_fix_high_rounded, l.actionSmart),
      (Feature.expense, Icons.arrow_upward_rounded, l.actionExpense),
      (Feature.income, Icons.arrow_downward_rounded, l.actionIncome),
      (Feature.transfer, Icons.swap_horiz_rounded, l.actionTransfer),
      (Feature.payInstallment, Icons.event_repeat_rounded, l.actionPayInstallment),
      (Feature.collectDebt, Icons.call_received_rounded, l.actionCollectDebt),
    ];
    final picked = await showModalBottomSheet<Feature>(
      useRootNavigator: true,
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (feature, icon, label) in actions)
              ListTile(
                leading: Icon(icon),
                title: Text(label),
                onTap: () => Navigator.of(context).pop(feature),
              ),
            const SizedBox(height: Space.sm),
          ],
        ),
      ),
    );
    if (picked == null || !context.mounted) return;
    if (picked == Feature.smart) return showSmartEntry(context);
    if (picked == Feature.payInstallment || picked == Feature.collectDebt) {
      await pickDebtAndPay(context, ref, picked == Feature.payInstallment ? DebtDirection.payable : DebtDirection.receivable);
      return;
    }
    final route = switch (picked) {
      Feature.expense => Routes.newTx(TxKind.expense),
      Feature.income => Routes.newTx(TxKind.income),
      Feature.transfer => Routes.newTx(TxKind.transfer),
      _ => Routes.soon(picked),
    };
    context.push(route);
  }
}
