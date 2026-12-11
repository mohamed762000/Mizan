import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan_core/mizan_core.dart';

import '../../app/providers.dart';
import '../../data/models.dart';
import '../../design/amount_field.dart';
import '../../design/money_text.dart';
import '../../design/spacing.dart';
import '../../design/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/errors.dart';
import 'account_type_ui.dart';

/// Accounts list (PRD screen 16) with current balances.
class AccountsScreen extends ConsumerStatefulWidget {
  const AccountsScreen({super.key});

  @override
  ConsumerState<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends ConsumerState<AccountsScreen> {
  bool _showArchived = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final hidden = ref.watch(settingsProvider).hideBalances;
    final accounts = ref.watch(allAccountsProvider);
    final balances = ref.watch(balancesProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.moreAccounts),
        actions: [
          IconButton(
            key: const ValueKey('account-add-top'),
            tooltip: l.accountAdd,
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () => showAccountEditor(context, ref),
          ),
          IconButton(
            tooltip: l.commonShowArchived,
            icon: Icon(_showArchived ? Icons.inventory_2_rounded : Icons.inventory_2_outlined),
            onPressed: () => setState(() => _showArchived = !_showArchived),
          ),
        ],
      ),
      // Start side, so it never covers the shell's (+) button.
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('account-add'),
        onPressed: () => showAccountEditor(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: Text(l.accountAdd),
      ),
      body: accounts.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: EmptyHint(l.commonError)),
        data: (all) {
          final items = all.where((a) => _showArchived || !a.archived).toList();
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  EmptyHint(l.cardAccountsCount(0)),
                  const SizedBox(height: Space.md),
                  FilledButton.icon(
                    onPressed: () => showAccountEditor(context, ref),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l.accountAdd),
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 96),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: Space.xs),
            itemBuilder: (context, i) {
              final account = items[i];
              return ListTile(
                tileColor: Theme.of(context).colorScheme.surface,
                leading: CircleAvatar(child: Icon(account.type.icon)),
                title: Text(account.name),
                subtitle: Text(account.archived ? '${account.type.label(l)} · ${l.commonArchived}' : account.type.label(l)),
                trailing: MoneyText(balances[account.id] ?? account.openingBalance, hidden: hidden),
                onTap: () => context.push('/more/accounts/${account.id}'),
              );
            },
          );
        },
      ),
    );
  }
}

/// Add a new account, or rename / retype [account].
Future<void> showAccountEditor(BuildContext context, WidgetRef ref, {Account? account}) async {
  final l = AppLocalizations.of(context);
  final name = TextEditingController(text: account?.name);
  final opening = TextEditingController();
  var type = account?.type ?? AccountType.cash;
  var currency = account?.currency ?? ref.read(settingsProvider).baseCurrency;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheet) => StatefulBuilder(
      builder: (sheet, setState) => Padding(
        padding: EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, MediaQuery.viewInsetsOf(sheet).bottom + Space.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(account == null ? l.accountAdd : l.accountEdit, style: Theme.of(sheet).textTheme.titleLarge),
            const SizedBox(height: Space.md),
            TextField(
              key: const ValueKey('account-editor-name'),
              controller: name,
              decoration: InputDecoration(labelText: l.accountName, hintText: l.accountNameHint),
            ),
            const SizedBox(height: Space.sm),
            DropdownButtonFormField<AccountType>(
              initialValue: type,
              decoration: InputDecoration(labelText: l.accountType),
              items: [
                for (final t in AccountType.values)
                  DropdownMenuItem(value: t, child: Row(children: [Icon(t.icon, size: 18), const SizedBox(width: Space.sm), Text(t.label(l))])),
              ],
              onChanged: (v) => setState(() => type = v ?? type),
            ),
            if (account == null) ...[
              const SizedBox(height: Space.sm),
              DropdownButtonFormField<Currency>(
                initialValue: currency,
                decoration: InputDecoration(labelText: l.accountCurrency),
                items: [for (final c in Currencies.all) DropdownMenuItem(value: c, child: Text(c.code))],
                onChanged: (v) => setState(() => currency = v ?? currency),
              ),
              const SizedBox(height: Space.sm),
              AmountField(controller: opening, label: l.openingBalance, currency: currency),
            ],
            const SizedBox(height: Space.lg),
            FilledButton(
              key: const ValueKey('account-editor-save'),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(sheet);
                final repo = ref.read(servicesProvider).accounts;
                try {
                  if (account == null) {
                    final money = opening.text.trim().isEmpty ? Money.zero(currency) : Money.parse(opening.text, currency);
                    await repo.create(name: name.text, type: type, openingBalance: money);
                  } else {
                    await repo.update(account.id, name: name.text, type: type);
                  }
                  if (sheet.mounted) Navigator.pop(sheet);
                } on ArgumentError {
                  messenger.showSnackBar(SnackBar(content: Text(l.commonRequired)));
                } catch (e) {
                  messenger.showSnackBar(SnackBar(content: Text(errorText(e, l))));
                }
              },
              child: Text(l.commonSave),
            ),
          ],
        ),
      ),
    ),
  );
  name.dispose();
  opening.dispose();
}
