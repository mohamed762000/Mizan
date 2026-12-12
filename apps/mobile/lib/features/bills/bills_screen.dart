import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan_core/mizan_core.dart';

import '../../app/planning_providers.dart';
import '../../app/providers.dart';
import '../../data/models.dart';
import '../../data/repositories/planning_repository.dart';
import '../../design/amount_field.dart';
import '../../design/formats.dart';
import '../../design/money_text.dart';
import '../../design/spacing.dart';
import '../../design/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/pickers.dart';

const billTypes = ['electricity', 'water', 'gas', 'internet', 'mobile', 'rent', 'digital', 'annual', 'other'];

String billTypeLabel(String type, AppLocalizations l) => switch (type) {
      'electricity' => l.billTypeElectricity,
      'water' => l.billTypeWater,
      'gas' => l.billTypeGas,
      'internet' => l.billTypeInternet,
      'mobile' => l.billTypeMobile,
      'rent' => l.billTypeRent,
      'digital' => l.billTypeDigital,
      'annual' => l.billTypeAnnual,
      _ => l.billTypeOther,
    };

IconData billTypeIcon(String type) => switch (type) {
      'electricity' => Icons.bolt_rounded,
      'water' => Icons.water_drop_rounded,
      'gas' => Icons.local_fire_department_rounded,
      'internet' => Icons.wifi_rounded,
      'mobile' => Icons.phone_android_rounded,
      'rent' => Icons.home_rounded,
      'digital' => Icons.subscriptions_rounded,
      'annual' => Icons.event_available_rounded,
      _ => Icons.receipt_rounded,
    };

/// Monthly cost of a bill, for the subscriptions total. Rounded down.
Money monthlyCost(Bill b) => switch (b.frequency) {
      Frequency.daily => Money(b.amount.minor * 30, b.amount.currency),
      Frequency.weekly => Money(b.amount.minor * 52 ~/ 12, b.amount.currency),
      Frequency.monthly => b.amount,
      Frequency.quarterly => Money(b.amount.minor ~/ 3, b.amount.currency),
      Frequency.semiannual => Money(b.amount.minor ~/ 6, b.amount.currency),
      Frequency.yearly => Money(b.amount.minor ~/ 12, b.amount.currency),
      Frequency.custom || Frequency.once => Money.zero(b.amount.currency),
    };

/// Bills & subscriptions (PRD §8).
class BillsScreen extends ConsumerWidget {
  const BillsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final hidden = ref.watch(settingsProvider.select((s) => s.hideBalances));
    final base = ref.watch(settingsProvider.select((s) => s.baseCurrency));
    final bills = ref.watch(billsProvider);
    final dues = ref.watch(duesProvider).value ?? const <BillDue>[];
    return Scaffold(
      appBar: AppBar(
        title: Text(l.billsTitle),
        actions: [
          IconButton(
            key: const ValueKey('bill-add'),
            tooltip: l.billAdd,
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () => editBill(context, ref),
          ),
        ],
      ),
      body: bills.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: EmptyHint(l.commonError)),
        data: (all) {
          final active = all.where((b) => b.active).toList()..sort((a, b) => a.nextDue.compareTo(b.nextDue));
          final subs = active.where((b) => b.amount.currency == base && (b.type == 'digital' || b.type == 'annual'));
          final month = Money.sum(subs.map(monthlyCost), base);
          return ListView(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 96),
            children: [
              if (subs.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: Space.md),
                  child: Text(l.billMonthlyTotal(
                    moneyLabel(context, month, hidden: hidden),
                    moneyLabel(context, Money(month.minor * 12, base), hidden: hidden),
                  )),
                ),
              if (active.isEmpty) EmptyHint(l.billsEmpty),
              for (final b in active)
                () {
                  final due = dues.where((d) => d.billId == b.id && d.status == 'due').firstOrNull;
                  final overdue = due != null && due.dueDate.isBefore(today());
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(child: Icon(billTypeIcon(b.type))),
                      title: Text(b.name),
                      subtitle: Text('${moneyLabel(context, b.amount, hidden: hidden)} · ${b.frequency.label(l)}'
                          '${due == null ? '' : '\n${overdue ? l.debtOverdue : l.billDue}: ${formatDate(context, due.dueDate)}'}'),
                      isThreeLine: due != null,
                      trailing: due == null
                          ? null
                          : FilledButton.tonal(
                              key: ValueKey('bill-pay-${b.id}'),
                              style: compactButtonStyle,
                              onPressed: () => payDue(context, ref, b, due),
                              child: Text(l.billPay),
                            ),
                      onTap: () => context.push('/budgets/bills/${b.id}'),
                    ),
                  );
                }(),
            ],
          );
        },
      ),
    );
  }
}

class BillDetailsScreen extends ConsumerWidget {
  const BillDetailsScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final hidden = ref.watch(settingsProvider.select((s) => s.hideBalances));
    final bill = ref.watch(billsProvider).value?.where((b) => b.id == id).firstOrNull;
    if (bill == null) return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
    final dues = (ref.watch(duesProvider).value ?? const <BillDue>[]).where((d) => d.billId == id).toList()
      ..sort((a, b) => b.dueDate.compareTo(a.dueDate));
    final paid = dues.where((d) => d.status == 'paid').toList();
    // Price change: compare the last two paid amounts (PRD §8).
    final priceUp = paid.length >= 2 && paid[0].amount > paid[1].amount;
    return Scaffold(
      appBar: AppBar(
        title: Text(bill.name),
        actions: [
          IconButton(tooltip: l.commonEdit, icon: const Icon(Icons.edit_rounded), onPressed: () => editBill(context, ref, bill: bill)),
          if (bill.active)
            IconButton(
              tooltip: l.billCancel,
              icon: const Icon(Icons.stop_circle_outlined),
              onPressed: () async {
                if (!await confirm(context, '${l.billCancel}\n${l.billCancelHint}')) return;
                if (context.mounted) await guarded(context, () => ref.read(servicesProvider).planning.cancelBill(bill.id));
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(Space.lg),
        children: [
          SectionCard(
            icon: billTypeIcon(bill.type),
            title: billTypeLabel(bill.type, l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${moneyLabel(context, bill.amount, hidden: hidden)} · ${bill.frequency.label(l)}'),
                if (!bill.active) Text(l.billCancelled, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                if (priceUp)
                  Padding(
                    padding: const EdgeInsets.only(top: Space.sm),
                    child: Text(
                      l.billPriceUp(moneyLabel(context, paid[1].amount, hidden: hidden), moneyLabel(context, paid[0].amount, hidden: hidden)),
                      style: const TextStyle(color: Colors.orange),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Space.md),
          SectionCard(
            icon: Icons.history_rounded,
            title: l.billHistory,
            child: Column(
              children: [
                for (final d in dues)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(formatDate(context, d.dueDate)),
                    subtitle: Text(
                      '${moneyLabel(context, d.amount, hidden: hidden)} · '
                      '${switch (d.status) { 'paid' => l.billPaid, 'cancelled' => l.billCancelled, _ => l.billDue }}',
                    ),
                    onTap: d.transactionId == null ? null : () => context.push('/tx/${d.transactionId}'),
                    trailing: switch (d.status) {
                      'due' when bill.active => FilledButton.tonal(
                        style: compactButtonStyle,
                        onPressed: () => payDue(context, ref, bill, d),
                        child: Text(l.billPay),
                      ),
                      'paid' => IconButton(
                          tooltip: l.billUndo,
                          icon: const Icon(Icons.undo_rounded),
                          onPressed: () async {
                            if (!await confirm(context, l.billUndo)) return;
                            if (context.mounted) await guarded(context, () => ref.read(servicesProvider).planning.undoBillPayment(d.id));
                          },
                        ),
                      _ => null,
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> editBill(BuildContext context, WidgetRef ref, {Bill? bill}) async {
  final l = AppLocalizations.of(context);
  var currency = bill?.amount.currency ?? ref.read(settingsProvider).baseCurrency;
  final name = TextEditingController(text: bill?.name);
  final amount = TextEditingController(text: bill?.amount.toDecimal().toString() ?? '');
  var type = bill?.type ?? 'electricity';
  var frequency = bill?.frequency ?? Frequency.monthly;
  DateTime? nextDue = bill?.nextDue ?? today();
  String? categoryId = bill?.categoryId ?? 'sys.bills';
  String? accountId = bill?.accountId;
  await showFormSheet<void>(
    context,
    (sheet, setState) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(bill == null ? l.billAdd : l.commonEdit, style: Theme.of(sheet).textTheme.titleLarge),
        const SizedBox(height: Space.md),
        TextField(key: const ValueKey('bill-name'), controller: name, decoration: InputDecoration(labelText: l.billName)),
        const SizedBox(height: Space.sm),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: type,
          decoration: InputDecoration(labelText: l.billType),
          items: [
            for (final t in billTypes)
              DropdownMenuItem(
                value: t,
                child: Row(children: [
                  Icon(billTypeIcon(t), size: 18),
                  const SizedBox(width: Space.sm),
                  Flexible(child: Text(billTypeLabel(t, l), overflow: TextOverflow.ellipsis)),
                ]),
              ),
          ],
          onChanged: (v) => setState(() {
            type = v ?? type;
            if (type == 'annual') frequency = Frequency.yearly;
          }),
        ),
        const SizedBox(height: Space.sm),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: AmountField(key: const ValueKey('bill-amount'), controller: amount, label: l.txAmount, currency: currency),
            ),
            if (bill == null) ...[
              const SizedBox(width: Space.sm),
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<Currency>(
                  isExpanded: true,
                  initialValue: currency,
                  decoration: InputDecoration(labelText: l.txCurrency),
                  items: [for (final c in Currencies.all) DropdownMenuItem(value: c, child: Text(c.code))],
                  onChanged: (v) => setState(() => currency = v ?? currency),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: Space.sm),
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
        if (bill == null) DateField(label: l.billNextDue, value: nextDue, onChanged: (v) => setState(() => nextDue = v)),
        CategoryDropdown(kind: CategoryKind.expense, value: categoryId, onChanged: (v) => setState(() => categoryId = v)),
        const SizedBox(height: Space.sm),
        AccountDropdown(value: accountId, currency: currency, onChanged: (v) => setState(() => accountId = v)),
        const SizedBox(height: Space.lg),
        FilledButton(
          key: const ValueKey('bill-save'),
          onPressed: () async {
            final value = tryParseMoney(amount.text, currency);
            if (value == null || !value.isPositive) {
              ScaffoldMessenger.of(sheet).showSnackBar(SnackBar(content: Text(l.commonInvalidAmount)));
              return;
            }
            final ok = await guarded(
              sheet,
              () => ref.read(servicesProvider).planning.saveBill(
                    id: bill?.id,
                    name: name.text,
                    type: type,
                    amount: value,
                    frequency: frequency,
                    nextDue: nextDue ?? today(),
                    categoryId: categoryId,
                    accountId: accountId,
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

/// Pays one due of [bill]. The amount can differ from the usual one
/// (variable bills such as electricity).
Future<void> payDue(BuildContext context, WidgetRef ref, Bill bill, BillDue due) async {
  final l = AppLocalizations.of(context);
  final amount = TextEditingController(text: due.amount.toDecimal().toString());
  String? accountId = bill.accountId;
  await showFormSheet<void>(
    context,
    (sheet, setState) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('${l.billPay} · ${bill.name}', style: Theme.of(sheet).textTheme.titleLarge),
        EmptyHint('${l.billDue}: ${formatDate(sheet, due.dueDate)}'),
        const SizedBox(height: Space.md),
        AmountField(key: const ValueKey('bill-pay-amount'), controller: amount, label: l.txAmount, currency: due.amount.currency),
        const SizedBox(height: Space.sm),
        AccountDropdown(value: accountId, currency: due.amount.currency, onChanged: (v) => setState(() => accountId = v)),
        const SizedBox(height: Space.lg),
        FilledButton(
          key: const ValueKey('bill-pay-save'),
          onPressed: () async {
            final value = tryParseMoney(amount.text, due.amount.currency);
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
            final rate = value.currency == base ? null : await services.rates.latest(value.currency, base);
            if (!sheet.mounted) return;
            final ok = await guarded(
              sheet,
              () => services.planning.payBill(dueId: due.id, accountId: accountId!, baseCurrency: base, amount: value, rate: rate),
            );
            if (ok && sheet.mounted) Navigator.pop(sheet);
          },
          child: Text(l.commonSave),
        ),
      ],
    ),
  );
}
