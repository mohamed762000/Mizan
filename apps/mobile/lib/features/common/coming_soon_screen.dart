import 'package:material_ui/material_ui.dart';

import '../../design/spacing.dart';
import '../../l10n/gen/app_localizations.dart';

/// Features whose screens arrive in later phases (Phase 0 §7).
enum Feature {
  transactions,
  budgets,
  debts,
  expense,
  income,
  transfer,
  payInstallment,
  collectDebt,
  zakat,
  reports,
  aiAdvisor,
  help,
  backup,
  devices,
  smart,
  generic;

  String title(AppLocalizations l) => switch (this) {
        transactions => l.navTransactions,
        budgets => l.navBudgets,
        debts => l.navDebts,
        expense => l.actionExpense,
        income => l.actionIncome,
        transfer => l.actionTransfer,
        payInstallment => l.actionPayInstallment,
        collectDebt => l.actionCollectDebt,
        zakat => l.moreZakat,
        reports => l.moreReports,
        aiAdvisor => l.moreAiAdvisor,
        help => l.moreHelp,
        backup => l.moreBackup,
        devices => l.moreDevices,
        smart => l.actionSmart,
        generic => l.comingSoonTitle,
      };
}

class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.feature, this.inShell = false});

  final Feature feature;

  /// Tab roots have no back button.
  final bool inShell;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(feature.title(l)), automaticallyImplyLeading: !inShell),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(Space.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.construction_rounded, size: 48, color: theme.colorScheme.primary),
              const SizedBox(height: Space.lg),
              Text(l.comingSoonTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: Space.sm),
              Text(
                l.comingSoonBody,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
