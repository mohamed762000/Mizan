import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan_core/mizan_core.dart';

import '../../app/providers.dart';
import '../../data/models.dart';
import '../../design/amount_field.dart';
import '../../design/formats.dart';
import '../../design/money_text.dart';
import '../../design/spacing.dart';
import '../../design/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/errors.dart';
import 'tx_ui.dart';

/// Transaction details (PRD screen 13) with refunds (screen 15).
class TransactionDetailsScreen extends ConsumerWidget {
  const TransactionDetailsScreen({super.key, required this.id});

  final String id;

  Future<void> _delete(BuildContext context, WidgetRef ref, Tx tx) async {
    final l = AppLocalizations.of(context);
    final linked = const {'bill', 'installment'}.contains(tx.origin);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(linked ? l.txDeleteLinkedConfirm : l.txDeleteConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.commonCancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.txDelete)),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final services = ref.read(servicesProvider);
    final repo = services.transactions;
    try {
      if (linked) {
        // Undo the bill or debt payment too, so they stay consistent.
        if (!await services.planning.deleteLinkedTransaction(tx.id)) {
          await repo.delete(tx.id, allowLinked: true);
        }
        if (context.mounted) context.pop();
        messenger.showSnackBar(SnackBar(content: Text(l.txDeleted)));
        return;
      }
      await repo.delete(tx.id);
      if (context.mounted) context.pop();
      messenger.showSnackBar(SnackBar(
        content: Text(l.txDeleted),
        action: SnackBarAction(label: l.txUndo, onPressed: () => repo.restore(tx.id)),
      ));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorText(e, l))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final hidden = ref.watch(settingsProvider.select((s) => s.hideBalances));
    final txAsync = ref.watch(txByIdProvider(id));
    final categories = ref.watch(categoriesProvider).value ?? const <Category>[];
    final accounts = ref.watch(allAccountsProvider).value ?? const <Account>[];
    final tx = txAsync.value;

    if (tx == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.txDetails)),
        body: txAsync.isLoading ? const Center(child: CircularProgressIndicator()) : Center(child: EmptyHint(l.commonError)),
      );
    }
    final children = ref.watch(txChildrenProvider(id)).value ?? const <Tx>[];
    final linked = const {'bill', 'installment'}.contains(tx.origin);
    String accountName(String accountId) => accounts.where((a) => a.id == accountId).firstOrNull?.name ?? '—';

    Widget row(String label, Widget value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.xs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 112, child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
              Expanded(child: value),
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(
        title: Text(l.txDetails),
        actions: [
          if (!linked && tx.deletedAt == null && tx.kind != TxKind.adjustment)
            IconButton(
              tooltip: l.commonEdit,
              icon: const Icon(Icons.edit_rounded),
              onPressed: () => context.push('/tx/${tx.id}/edit'),
            ),
          if (tx.deletedAt == null)
            IconButton(
              key: const ValueKey('tx-delete'),
              tooltip: l.txDelete,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => _delete(context, ref, tx),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(Space.lg),
        children: [
          ReadableWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(Space.xl),
                    child: Column(
                      children: [
                        Icon(tx.kind.icon, size: 32, color: txColor(tx.kind, theme)),
                        const SizedBox(height: Space.sm),
                        Text(tx.isTip ? l.txTip : tx.kind.label(l), style: theme.textTheme.titleMedium),
                        const SizedBox(height: Space.sm),
                        MoneyText(
                          tx.kind == TxKind.expense ? -tx.amount : tx.amount,
                          hidden: hidden,
                          style: theme.textTheme.headlineMedium?.copyWith(color: txColor(tx.kind, theme), fontWeight: FontWeight.w800),
                        ),
                        if (tx.amount.currency != tx.baseAmount.currency)
                          Text(l.txInBase(hidden ? '••••' : formatMoney(tx.baseAmount, arabic: lang == 'ar'))),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: Space.md),
                SectionCard(
                  title: tx.description ?? tx.kind.label(l),
                  child: Column(
                    children: [
                      row(l.txDate, Text(formatDateTime(context, tx.occurredAt))),
                      for (final leg in tx.legs)
                        row(
                          tx.kind == TxKind.transfer
                              ? (leg == tx.legs.first ? l.txFromAccount : l.txToAccount)
                              : l.txAccount,
                          Row(children: [
                            Expanded(child: Text(accountName(leg.accountId))),
                            const SizedBox(width: Space.sm),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerEnd,
                                child: MoneyText(leg.delta, hidden: hidden),
                              ),
                            ),
                          ]),
                        ),
                      for (final split in tx.splits)
                        row(
                          l.txCategory,
                          Row(children: [
                            Expanded(child: Text(findCategory(categories, split.categoryId)?.name(lang) ?? '—')),
                            if (tx.splits.length > 1) ...[
                              const SizedBox(width: Space.sm),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: MoneyText(split.amount, hidden: hidden),
                                ),
                              ),
                            ],
                          ]),
                        ),
                      if (tx.necessity != null) row(l.txNecessity, Text(tx.necessity!.label(l))),
                      if (tx.rate != null)
                        row(
                          l.ratesValue,
                          Text(
                            l.txRateInfo(
                              tx.rate!,
                              tx.rateSource == 'manual' ? l.ratesManual : (tx.rateSource ?? ''),
                              tx.rateAsOf == null ? '' : formatDate(context, tx.rateAsOf!),
                            ),
                            textDirection: TextDirection.ltr,
                          ),
                        ),
                      if (tx.note != null) row(l.txNote, Text(tx.note!)),
                    ],
                  ),
                ),
                if (tx.kind == TxKind.expense && !tx.isTip && tx.deletedAt == null) ...[
                  const SizedBox(height: Space.md),
                  OutlinedButton.icon(
                    key: const ValueKey('tx-refund'),
                    onPressed: () => showRefundSheet(context, ref, tx),
                    icon: const Icon(Icons.undo_rounded),
                    label: Text(l.txRefund),
                  ),
                ],
                if (children.isNotEmpty) ...[
                  const SizedBox(height: Space.md),
                  SectionCard(
                    title: l.txRefunds,
                    child: Column(children: [for (final c in children) TxTile(c)]),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Records a full or partial refund linked to [expense] (PRD §6).
Future<void> showRefundSheet(BuildContext context, WidgetRef ref, Tx expense) async {
  final l = AppLocalizations.of(context);
  final lang = Localizations.localeOf(context).languageCode;
  final services = ref.read(servicesProvider);
  final base = ref.read(settingsProvider).baseCurrency;
  final ctx = await services.transactions.refundContext(expense.id);
  if (!context.mounted) return;
  final amount = TextEditingController(text: ctx.refundable.toFixedString());
  var accountId = expense.legs.first.accountId;
  final accounts = (ref.read(accountsProvider).value ?? const <Account>[])
      .where((a) => a.currency == expense.amount.currency)
      .toList();
  if (accounts.every((a) => a.id != accountId) && accounts.isNotEmpty) accountId = accounts.first.id;

  await showModalBottomSheet<void>(
    useRootNavigator: true,
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheet) => StatefulBuilder(
      builder: (sheet, setState) => Padding(
        padding: EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, MediaQuery.viewInsetsOf(sheet).bottom + Space.lg),
        child: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.txRefund, style: Theme.of(sheet).textTheme.titleLarge),
            const SizedBox(height: Space.xs),
            Text(l.txRefundable(formatMoney(ctx.refundable, arabic: lang == 'ar'))),
            const SizedBox(height: Space.md),
            AmountField(key: const ValueKey('refund-amount'), controller: amount, label: l.txAmount, currency: expense.amount.currency),
            const SizedBox(height: Space.sm),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: accountId,
              decoration: InputDecoration(labelText: l.txAccount),
              items: [for (final a in accounts) DropdownMenuItem(value: a.id, child: Text(a.name))],
              onChanged: (v) => setState(() => accountId = v ?? accountId),
            ),
            const SizedBox(height: Space.lg),
            FilledButton(
              key: const ValueKey('refund-save'),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(sheet);
                try {
                  final value = Money.parse(amount.text, expense.amount.currency);
                  await services.transactions.save(
                    TxInput(
                      kind: TxKind.refund,
                      amount: value,
                      occurredAt: DateTime.now(),
                      legs: [(accountId: accountId, share: value, accountAmount: null)],
                      parentId: expense.id,
                      // A refund uses the original expense's rate, so the
                      // base-currency totals net out exactly.
                      rate: expense.rate == null
                          ? null
                          : ExchangeRate(
                              from: expense.amount.currency,
                              to: base,
                              rate: Decimal.parse(expense.rate!),
                              source: expense.rateSource ?? 'manual',
                              asOf: expense.rateAsOf ?? DateTime.now(),
                            ),
                    ),
                    baseCurrency: base,
                  );
                  if (sheet.mounted) Navigator.pop(sheet);
                  messenger.showSnackBar(SnackBar(content: Text(l.txSaved)));
                } catch (e) {
                  messenger.showSnackBar(SnackBar(content: Text(errorText(e, l))));
                }
              },
              child: Text(l.commonSave),
            ),
          ],
        )),
      ),
    ),
  );
  // No dispose(): the closing animation still draws the field after the
  // await returns; the controller is freed with the form.
}
