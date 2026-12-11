import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../design/spacing.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/coming_soon_screen.dart';

/// "More" tab (PRD §3).
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = [
      (Icons.account_balance_wallet_rounded, l.moreAccounts, Routes.accounts),
      (Icons.category_rounded, l.moreCategories, Routes.categories),
      (Icons.currency_exchange_rounded, l.moreRates, Routes.rates),
      (Icons.volunteer_activism_rounded, l.moreZakat, Routes.soon(Feature.zakat)),
      (Icons.bar_chart_rounded, l.moreReports, Routes.reports),
      (Icons.search_rounded, l.moreSearch, Routes.search),
      (Icons.upload_file_rounded, l.moreImport, Routes.import),
      (Icons.fact_check_rounded, l.moreReconcile, Routes.reconcile),
      (Icons.auto_awesome_rounded, l.moreAiAdvisor, Routes.soon(Feature.aiAdvisor)),
      (Icons.settings_rounded, l.moreSettings, Routes.settings),
      (Icons.history_rounded, l.moreActivity, Routes.activity),
      (Icons.delete_outline_rounded, l.moreTrash, Routes.trash),
      (Icons.help_rounded, l.moreHelp, Routes.soon(Feature.help)),
      (Icons.backup_rounded, l.moreBackup, Routes.soon(Feature.backup)),
      (Icons.devices_rounded, l.moreDevices, Routes.soon(Feature.devices)),
      (Icons.info_rounded, l.moreAbout, Routes.about),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.navMore)),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 96),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: Space.xs),
        itemBuilder: (context, i) {
          final (icon, label, route) = items[i];
          return ListTile(
            tileColor: Theme.of(context).colorScheme.surface,
            leading: Icon(icon),
            title: Text(label),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(route),
          );
        },
      ),
    );
  }
}
