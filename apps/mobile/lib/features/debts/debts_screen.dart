import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan_core/mizan_core.dart';

import '../../app/planning_providers.dart';
import '../../app/providers.dart';
import '../../data/repositories/planning_repository.dart';
import '../../design/amount_field.dart';
import '../../design/formats.dart';
import '../../design/money_text.dart';
import '../../design/spacing.dart';
import '../../design/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/pickers.dart';

/// Debts & installments tab (PRD §7).
class DebtsScreen extends ConsumerWidget {
  const DebtsScreen({super.key, this.initialTab = 0});
  final int initialTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      initialIndex: initialTab,
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: Text(l.debtsTitle),
            // Same place and icon as the accounts screen: add sits in the top bar.
            actions: [
              IconButton(
                key: const ValueKey('debt-add'),
                tooltip: l.debtAdd,
                icon: const Icon(Icons.add_circle_outline_rounded),
                onPressed: () => createDebt(
                  context,
                  ref,
                  DefaultTabController.of(context).index == 0 ? DebtDirection.payable : DebtDirection.receivable,
                ),
              ),
            ],
            bottom: TabBar(tabs: [Tab(text: l.debtPayable), Tab(text: l.debtReceivable)]),
          ),
          body: const TabBarView(
            children: [_DebtList(DebtDirection.payable), _DebtList(DebtDirection.receivable)],
          ),
        ),
      ),
    );
  }
}

class _DebtList extends ConsumerWidget {
  const _DebtList(this.direction);
  final DebtDirection direction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final hidden = ref.watch(settingsProvider.select((s) => s.hideBalances));
    final debts = ref.watch(debtsProvider);
    return debts.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(child: EmptyHint(l.commonError)),
      data: (all) {
        final items = all.where((d) => d.direction == direction).toList()
          ..sort((a, b) => a.closed == b.closed ? 0 : (a.closed ? 1 : -1));
        if (items.isEmpty) return Center(child: EmptyHint(l.debtsEmpty));
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 96),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: Space.sm),
          itemBuilder: (context, i) {
            final d = items[i];
            final next = d.nextInstallment;
            final overdue = next?.dueDate != null && next!.dueDate!.isBefore(today());
            final paidRatio = d.total.isZero ? 1.0 : (d.paid.minor / d.total.minor).clamp(0.0, 1.0);
            return Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => context.push('/debts/${d.id}'),
                child: Padding(
                  padding: const EdgeInsets.all(Space.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(d.counterparty, style: Theme.of(context).textTheme.titleMedium)),
                          if (d.closed)
                            Chip(label: Text(l.debtClosed))
                          else if (overdue)
                            Chip(
                              label: Text(l.debtOverdue),
                              backgroundColor: Theme.of(context).colorScheme.errorContainer,
                            ),
                        ],
                      ),
                      Text(l.debtRemaining(moneyLabel(context, d.remaining, hidden: hidden))),
                      const SizedBox(height: Space.xs),
                      LinearProgressIndicator(value: paidRatio),
                      if (!d.closed && next?.dueDate != null) ...[
                        const SizedBox(height: Space.xs),
                        EmptyHint(l.debtNext(
                          moneyLabel(context, next!.amount - next.paid, hidden: hidden),
                          formatDate(context, next.dueDate!),
                        )),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class DebtDetailsScreen extends ConsumerWidget {
  const DebtDetailsScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final hidden = ref.watch(settingsProvider.select((s) => s.hideBalances));
    final debt = ref.watch(debtsProvider).value?.where((d) => d.id == id).firstOrNull;
    if (debt == null) return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
    final payable = debt.direction == DebtDirection.payable;
    return Scaffold(
      appBar: AppBar(
        title: Text(debt.counterparty),
        actions: [
          IconButton(
            tooltip: l.debtDelete,
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () async {
              if (!await confirm(context, l.debtDelete, action: l.commonDelete)) return;
              if (!context.mounted) return;
              final ok = await guarded(context, () => ref.read(servicesProvider).planning.deleteDebt(debt.id));
              if (ok && context.mounted) context.pop();
            },
          ),
        ],
      ),
      // A full-width action pinned under the page, like the save button on
      // forms, instead of a floating pill over the content.
      bottomNavigationBar: debt.closed
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.lg),
              child: FilledButton.icon(
                key: const ValueKey('debt-pay'),
                onPressed: () => recordDebtPayment(context, ref, debt),
                icon: Icon(payable ? Icons.payments_rounded : Icons.call_received_rounded),
                label: Text(payable ? l.debtPay : l.debtCollect),
              ),
            ),
      body: ListView(
        padding: const EdgeInsets.all(Space.lg),
        children: [
          SectionCard(
            icon: Icons.handshake_rounded,
            title: payable ? l.debtPayable : l.debtReceivable,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${l.debtTotal}: ${moneyLabel(context, debt.total, hidden: hidden)}'),
                Text(l.debtPaid(moneyLabel(context, debt.paid, hidden: hidden))),
                Text(
                  l.debtRemaining(moneyLabel(context, debt.remaining, hidden: hidden)),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (debt.note != null && debt.note!.isNotEmpty) EmptyHint(debt.note!),
              ],
            ),
          ),
          if (debt.installments.length > 1 || debt.installments.any((i) => i.dueDate != null)) ...[
            const SizedBox(height: Space.md),
            SectionCard(
              icon: Icons.event_repeat_rounded,
              title: l.debtInstallments,
              child: Column(
                children: [
                  for (final i in debt.installments)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(child: Text('${i.seq}')),
                      title: Text(moneyLabel(context, i.amount, hidden: hidden)),
                      subtitle: i.dueDate == null ? null : Text(formatDate(context, i.dueDate!)),
                      trailing: i.settled
                          ? const Icon(Icons.check_circle_rounded, color: Colors.green)
                          : (i.dueDate != null && i.dueDate!.isBefore(today()))
                              ? Text(l.debtOverdue, style: TextStyle(color: Theme.of(context).colorScheme.error))
                              : null,
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: Space.md),
          SectionCard(
            icon: Icons.history_rounded,
            title: l.debtPayments,
            child: debt.payments.isEmpty
                ? EmptyHint(l.txEmpty)
                : Column(
                    children: [
                      for (final p in debt.payments)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(moneyLabel(context, p.amount, hidden: hidden)),
                          subtitle: Text(formatDateTime(context, p.paidAt)),
                          onTap: p.transactionId == null ? null : () => context.push('/tx/${p.transactionId}'),
                          trailing: IconButton(
                            tooltip: l.debtUndoPayment,
                            icon: const Icon(Icons.undo_rounded),
                            onPressed: () async {
                              if (!await confirm(context, l.debtUndoPayment)) return;
                              if (context.mounted) {
                                await guarded(context, () => ref.read(servicesProvider).planning.undoDebtPayment(p.id));
                              }
                            },
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

Future<void> createDebt(BuildContext context, WidgetRef ref, DebtDirection direction) async {
  final l = AppLocalizations.of(context);
  var currency = ref.read(settingsProvider).baseCurrency;
  final who = TextEditingController();
  final total = TextEditingController();
  final installment = TextEditingController();
  final count = TextEditingController();
  final note = TextEditingController();
  var dir = direction;
  var split = false;
  var byAmount = true;
  DateTime? firstDue;
  var frequency = Frequency.monthly;
  await showFormSheet<void>(
    context,
    (sheet, setState) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.debtAdd, style: Theme.of(sheet).textTheme.titleLarge),
        const SizedBox(height: Space.md),
        SegmentedButton<DebtDirection>(
          segments: [
            ButtonSegment(value: DebtDirection.payable, label: Text(l.debtPayable)),
            ButtonSegment(value: DebtDirection.receivable, label: Text(l.debtReceivable)),
          ],
          selected: {dir},
          onSelectionChanged: (s) => setState(() => dir = s.first),
        ),
        const SizedBox(height: Space.sm),
        TextField(key: const ValueKey('debt-who'), controller: who, decoration: InputDecoration(labelText: l.debtCounterparty)),
        const SizedBox(height: Space.sm),
        Row(
          children: [
            Expanded(
              child: AmountField(key: const ValueKey('debt-total'), controller: total, label: l.debtTotal, currency: currency),
            ),
            const SizedBox(width: Space.sm),
            DropdownButton<Currency>(
              value: currency,
              items: [for (final c in Currencies.all) DropdownMenuItem(value: c, child: Text(c.code))],
              onChanged: (v) => setState(() => currency = v ?? currency),
            ),
          ],
        ),
        SwitchListTile(
          key: const ValueKey('debt-split'),
          contentPadding: EdgeInsets.zero,
          title: Text(l.debtHasInstallments),
          value: split,
          onChanged: (v) => setState(() => split = v),
        ),
        if (split) ...[
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: true, label: Text(l.debtInstallmentAmount)),
              ButtonSegment(value: false, label: Text(l.debtInstallmentCount)),
            ],
            selected: {byAmount},
            onSelectionChanged: (s) => setState(() => byAmount = s.first),
          ),
          const SizedBox(height: Space.sm),
          if (byAmount)
            AmountField(controller: installment, label: l.debtInstallmentAmount, currency: currency)
          else
            TextField(
              controller: count,
              keyboardType: TextInputType.number,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(labelText: l.debtInstallmentCount),
            ),
          DropdownButtonFormField<Frequency>(
            isExpanded: true,
            initialValue: frequency,
            decoration: InputDecoration(labelText: l.debtFrequency),
            items: [
              for (final f in Frequency.values.where((f) => f != Frequency.custom && f != Frequency.once))
                DropdownMenuItem(value: f, child: Text(f.label(l))),
            ],
            onChanged: (v) => setState(() => frequency = v ?? frequency),
          ),
        ],
        DateField(label: l.debtFirstDue, value: firstDue, optional: true, onChanged: (v) => setState(() => firstDue = v)),
        TextField(controller: note, decoration: InputDecoration(labelText: l.txNote)),
        const SizedBox(height: Space.lg),
        FilledButton(
          key: const ValueKey('debt-save'),
          onPressed: () async {
            final value = tryParseMoney(total.text, currency);
            if (value == null || !value.isPositive) {
              ScaffoldMessenger.of(sheet).showSnackBar(SnackBar(content: Text(l.commonInvalidAmount)));
              return;
            }
            final inst = split && byAmount ? tryParseMoney(installment.text, currency) : null;
            final n = split && !byAmount ? int.tryParse(count.text.trim()) : null;
            final ok = await guarded(
              sheet,
              () => ref.read(servicesProvider).planning.createDebt(
                    direction: dir,
                    counterparty: who.text,
                    total: value,
                    installment: inst,
                    count: n,
                    firstDue: firstDue,
                    frequency: split ? frequency : Frequency.once,
                    note: note.text.trim().isEmpty ? null : note.text.trim(),
                  ),
            );
            if (ok && sheet.mounted) Navigator.pop(sheet);
          },
          child: Text(l.commonSave),
        ),
      ],
    ),
  );
}

/// Pays a payable debt or collects a receivable one. Records one expense or
/// income transaction on the chosen account.
Future<void> recordDebtPayment(BuildContext context, WidgetRef ref, Debt debt) async {
  final l = AppLocalizations.of(context);
  final next = debt.nextInstallment;
  final suggested = next == null ? debt.remaining : next.amount - next.paid;
  final amount = TextEditingController(text: suggested.toDecimal().toString());
  String? accountId;
  final payable = debt.direction == DebtDirection.payable;
  await showFormSheet<void>(
    context,
    (sheet, setState) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(payable ? l.debtPay : l.debtCollect, style: Theme.of(sheet).textTheme.titleLarge),
        const SizedBox(height: Space.sm),
        EmptyHint(l.debtRemaining(moneyLabel(sheet, debt.remaining))),
        const SizedBox(height: Space.md),
        AmountField(key: const ValueKey('debt-pay-amount'), controller: amount, label: l.txAmount, currency: debt.total.currency),
        const SizedBox(height: Space.sm),
        AccountDropdown(
          value: accountId,
          currency: debt.total.currency,
          onChanged: (v) => setState(() => accountId = v),
        ),
        const SizedBox(height: Space.lg),
        FilledButton(
          key: const ValueKey('debt-pay-save'),
          onPressed: () async {
            final value = tryParseMoney(amount.text, debt.total.currency);
            if (value == null || !value.isPositive) {
              ScaffoldMessenger.of(sheet).showSnackBar(SnackBar(content: Text(l.commonInvalidAmount)));
              return;
            }
            if (accountId == null) {
              ScaffoldMessenger.of(sheet).showSnackBar(SnackBar(content: Text(l.errNoAccount)));
              return;
            }
            final base = ref.read(settingsProvider).baseCurrency;
            final services = ref.read(servicesProvider);
            final rate = debt.total.currency == base ? null : await services.rates.latest(debt.total.currency, base);
            if (!sheet.mounted) return;
            final ok = await guarded(
              sheet,
              () => services.planning.recordDebtPayment(
                    debtId: debt.id,
                    amount: value,
                    accountId: accountId!,
                    baseCurrency: base,
                    installmentId: next?.id,
                    rate: rate,
                  ),
            );
            if (ok && sheet.mounted) Navigator.pop(sheet);
          },
          child: Text(l.commonSave),
        ),
      ],
    ),
  );
}

/// From the quick-add menu: pick a debt of [direction], then pay or collect.
Future<void> pickDebtAndPay(BuildContext context, WidgetRef ref, DebtDirection direction) async {
  final l = AppLocalizations.of(context);
  final debts = (ref.read(debtsProvider).value ?? await ref.read(servicesProvider).planning.watchDebts().first)
      .where((d) => d.direction == direction && !d.closed)
      .toList();
  if (!context.mounted) return;
  if (debts.isEmpty) {
    context.go(direction == DebtDirection.payable ? '/debts' : '/debts?tab=1');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.debtsEmpty)));
    return;
  }
  final chosen = debts.length == 1
      ? debts.single
      : await showModalBottomSheet<Debt>(
          useRootNavigator: true,
          context: context,
          showDragHandle: true,
          builder: (sheet) => ListView(
            shrinkWrap: true,
            children: [
              for (final d in debts)
                ListTile(
                  title: Text(d.counterparty),
                  subtitle: Text(l.debtRemaining(moneyLabel(sheet, d.remaining))),
                  onTap: () => Navigator.pop(sheet, d),
                ),
            ],
          ),
        );
  if (chosen != null && context.mounted) await recordDebtPayment(context, ref, chosen);
}
