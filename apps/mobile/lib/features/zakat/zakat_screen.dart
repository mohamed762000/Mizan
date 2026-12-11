import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan_core/mizan_core.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../data/models.dart';
import '../../design/money_text.dart';
import '../../design/spacing.dart';
import '../../design/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../accounts/account_type_ui.dart';
import '../transactions/transaction_editor_screen.dart';
import '../transactions/tx_ui.dart';

/// Zakat (PRD §12). The calculation itself is locked until a documented
/// method is reviewed by the sharia authority the owner chooses (D13).
/// Until then MIZAN shows totals for information and records payments.
class ZakatScreen extends ConsumerWidget {
  const ZakatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final base = ref.watch(settingsProvider.select((s) => s.baseCurrency));
    final hidden = ref.watch(settingsProvider.select((s) => s.hideBalances));
    final accounts = ref.watch(accountsProvider).value ?? const <Account>[];
    final balances = ref.watch(balancesProvider);
    final txs = ref.watch(txListProvider).value ?? const <Tx>[];
    final paid = txs.where((t) => t.origin == 'zakat').toList();
    final byType = <AccountType, Money>{};
    for (final a in accounts) {
      if (a.currency != base || a.type == AccountType.card) continue;
      final b = balances[a.id] ?? a.openingBalance;
      byType[a.type] = (byType[a.type] ?? Money.zero(base)) + b;
    }
    final categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];
    final charity = categories
        .where((c) => c.systemKey == 'charity')
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(l.zakatTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 96),
        children: [
          Card(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.hourglass_top_rounded),
                  const SizedBox(width: Space.sm),
                  Expanded(child: Text(l.zakatPending)),
                ],
              ),
            ),
          ),
          const SizedBox(height: Space.md),
          SectionCard(
            icon: Icons.account_balance_rounded,
            title: l.zakatAssetsTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final e in byType.entries)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(e.key.icon),
                    title: Text(e.key.label(l)),
                    trailing: MoneyText(e.value, hidden: hidden),
                  ),
                EmptyHint(l.zakatAssetsHint),
              ],
            ),
          ),
          const SizedBox(height: Space.md),
          FilledButton.icon(
            key: const ValueKey('zakat-record'),
            icon: const Icon(Icons.volunteer_activism_rounded),
            label: Text(l.zakatRecordPaid),
            onPressed: () => context.push(
              Routes.newTx(TxKind.expense),
              extra: TxPrefill(
                categoryId: charity?.id,
                description: l.zakatTitle,
                origin: 'zakat',
              ),
            ),
          ),
          const SizedBox(height: Space.md),
          Text(
            l.zakatPaidHistory,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (paid.isEmpty) EmptyHint(l.zakatNone),
          for (final t in paid) TxTile(t),
        ],
      ),
    );
  }
}
