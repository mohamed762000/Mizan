import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../design/money_text.dart';
import '../../design/spacing.dart';
import '../../design/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import 'account_type_ui.dart';

/// Accounts list (PRD screen 16). Adding and editing accounts arrive with
/// the financial engine in Phase 2.
class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final hidden = ref.watch(settingsProvider).hideBalances;
    final accounts = ref.watch(accountsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.moreAccounts)),
      body: accounts.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: EmptyHint(l.commonError)),
        data: (items) => items.isEmpty
            ? Center(child: EmptyHint(l.cardAccountsCount(0)))
            : ListView.separated(
                padding: const EdgeInsets.all(Space.lg),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: Space.xs),
                itemBuilder: (context, i) {
                  final account = items[i];
                  return ListTile(
                    tileColor: Theme.of(context).colorScheme.surface,
                    leading: CircleAvatar(child: Icon(account.type.icon)),
                    title: Text(account.name),
                    subtitle: Text(account.type.label(l)),
                    trailing: MoneyText(account.openingBalance, hidden: hidden),
                  );
                },
              ),
      ),
    );
  }
}
