import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import '../transactions/tx_ui.dart';
import 'account_type_ui.dart';
import 'accounts_screen.dart';

/// One account (PRD screen 17): balance, its transactions, edit, archive
/// and logged balance adjustments.
class AccountDetailsScreen extends ConsumerWidget {
  const AccountDetailsScreen({super.key, required this.id});

  final String id;

  Future<void> _adjust(BuildContext context, WidgetRef ref, Account account, Money current) async {
    final l = AppLocalizations.of(context);
    final actual = TextEditingController(text: current.toFixedString());
    final note = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.accountAdjust),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.accountAdjustHint),
            const SizedBox(height: Space.md),
            AmountField(controller: actual, label: l.accountActualBalance, currency: account.currency, allowNegative: true),
            TextField(controller: note, decoration: InputDecoration(labelText: l.txNote)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.commonCancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.commonSave)),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      final messenger = ScaffoldMessenger.of(context);
      try {
        final target = Money.parse(actual.text, account.currency);
        final diff = target - current;
        if (!diff.isZero) {
          await ref.read(servicesProvider).transactions.save(
                TxInput(
                  kind: TxKind.adjustment,
                  amount: diff,
                  occurredAt: DateTime.now(),
                  legs: [(accountId: account.id, share: diff.abs(), accountAmount: null)],
                  note: note.text,
                  rate: await _rateFor(ref, account.currency),
                ),
                baseCurrency: ref.read(settingsProvider).baseCurrency,
              );
        }
      } catch (e) {
        messenger.showSnackBar(SnackBar(content: Text(errorText(e, l))));
      }
    }
    // No dispose(): the closing animation still draws the field after the
    // await returns; the controller is freed with the form.
  }

  Future<ExchangeRate?> _rateFor(WidgetRef ref, Currency currency) {
    final base = ref.read(settingsProvider).baseCurrency;
    if (currency == base) return Future.value();
    return ref.read(servicesProvider).rates.latest(currency, base);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final hidden = ref.watch(settingsProvider.select((s) => s.hideBalances));
    final account = (ref.watch(allAccountsProvider).value ?? const <Account>[]).where((a) => a.id == id).firstOrNull;
    if (account == null) return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    final balance = ref.watch(balancesProvider)[id] ?? account.openingBalance;
    final txs = ref.watch(accountTxProvider(id)).value ?? const <Tx>[];
    final repo = ref.read(servicesProvider).accounts;

    return Scaffold(
      appBar: AppBar(
        title: Text(account.name),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) => switch (v) {
              'edit' => showAccountEditor(context, ref, account: account),
              'adjust' => _adjust(context, ref, account, balance),
              _ => repo.setArchived(account.id, !account.archived),
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'edit', child: Text(l.accountEdit)),
              PopupMenuItem(value: 'adjust', child: Text(l.accountAdjust)),
              PopupMenuItem(value: 'archive', child: Text(account.archived ? l.accountUnarchive : l.accountArchive)),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          Padding(
            padding: const EdgeInsets.all(Space.lg),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(Space.xl),
                child: Column(
                  children: [
                    CircleAvatar(radius: 26, child: Icon(account.type.icon)),
                    const SizedBox(height: Space.sm),
                    Text(account.type.label(l)),
                    const SizedBox(height: Space.sm),
                    Text(l.accountBalance, style: theme.textTheme.bodyMedium),
                    MoneyText(balance, hidden: hidden, style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                    if (account.archived) ...[
                      const SizedBox(height: Space.sm),
                      Chip(label: Text(l.commonArchived)),
                      EmptyHint(l.accountArchiveHint),
                    ],
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.lg),
            child: Text(l.accountTransactions, style: theme.textTheme.titleMedium),
          ),
          if (txs.isEmpty) Padding(padding: const EdgeInsets.all(Space.lg), child: EmptyHint(l.txEmpty)),
          for (final tx in txs) TxTile(tx),
        ],
      ),
    );
  }
}
