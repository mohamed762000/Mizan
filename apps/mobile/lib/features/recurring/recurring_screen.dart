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
import '../transactions/tx_ui.dart';

/// Recurring income and expenses (PRD §9). Due items are recorded when the
/// app opens; each date is recorded once.
class RecurringScreen extends ConsumerWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final hidden = ref.watch(settingsProvider.select((s) => s.hideBalances));
    final categories = ref.watch(categoriesProvider).value ?? const <Category>[];
    final items = ref.watch(recurrencesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.recurringTitle)),
      // Start side, so it never covers the shell's (+) button.
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('recurring-add'),
        onPressed: () => editRecurrence(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: Text(l.recurringAdd),
      ),
      body: items.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: EmptyHint(l.commonError)),
        data: (all) => ListView(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 96),
          children: [
            EmptyHint(l.recurringBillHint),
            const SizedBox(height: Space.md),
            if (all.isEmpty) EmptyHint(l.recurringEmpty),
            for (final r in all)
              Card(
                child: ListTile(
                  leading: CircleAvatar(child: Icon(r.kind.icon, color: txColor(r.kind, Theme.of(context)))),
                  title: Text(r.description?.isNotEmpty == true
                      ? r.description!
                      : findCategory(categories, r.categoryId)?.name(lang) ?? ''),
                  subtitle: Text(
                    '${moneyLabel(context, r.amount, hidden: hidden)} · ${r.frequency.label(l)}\n'
                    '${r.paused ? l.recurringPaused : l.recurringNext(formatDate(context, r.nextDate))}',
                  ),
                  isThreeLine: true,
                  onTap: () => editRecurrence(context, ref, item: r),
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) async {
                      final repo = ref.read(servicesProvider).planning;
                      if (v == 'pause') await guarded(context, () => repo.setRecurrencePaused(r.id, !r.paused));
                      if (v == 'delete' && context.mounted && await confirm(context, l.commonDelete, action: l.commonDelete)) {
                        if (context.mounted) await guarded(context, () => repo.deleteRecurrence(r.id));
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(value: 'pause', child: Text(r.paused ? l.recurringResume : l.recurringPause)),
                      PopupMenuItem(value: 'delete', child: Text(l.commonDelete)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

Future<void> editRecurrence(BuildContext context, WidgetRef ref, {Recurrence? item}) async {
  final l = AppLocalizations.of(context);
  var kind = item?.kind ?? TxKind.expense;
  String? accountId = item?.accountId;
  String? categoryId = item?.categoryId;
  final accounts = ref.read(accountsProvider).value ?? const <Account>[];
  Currency currencyOf(String? id) =>
      accounts.where((a) => a.id == id).firstOrNull?.currency ?? ref.read(settingsProvider).baseCurrency;
  final amount = TextEditingController(text: item?.amount.toDecimal().toString() ?? '');
  final description = TextEditingController(text: item?.description);
  final days = TextEditingController(text: item?.customDays?.toString() ?? '');
  var frequency = item?.frequency ?? Frequency.monthly;
  DateTime? start = item?.startDate ?? today();
  DateTime? end = item?.endDate;
  var remind = item?.remindDaysBefore ?? 1;
  await showFormSheet<void>(
    context,
    (sheet, setState) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(item == null ? l.recurringAdd : l.commonEdit, style: Theme.of(sheet).textTheme.titleLarge),
        const SizedBox(height: Space.md),
        SegmentedButton<TxKind>(
          segments: [
            ButtonSegment(value: TxKind.expense, label: Text(l.txKindExpense)),
            ButtonSegment(value: TxKind.income, label: Text(l.txKindIncome)),
          ],
          selected: {kind},
          onSelectionChanged: (s) => setState(() {
            kind = s.first;
            categoryId = null;
          }),
        ),
        const SizedBox(height: Space.sm),
        AccountDropdown(value: accountId, onChanged: (v) => setState(() => accountId = v)),
        const SizedBox(height: Space.sm),
        AmountField(key: const ValueKey('recurring-amount'), controller: amount, label: l.txAmount, currency: currencyOf(accountId)),
        const SizedBox(height: Space.sm),
        CategoryDropdown(
          kind: kind == TxKind.income ? CategoryKind.income : CategoryKind.expense,
          value: categoryId,
          onChanged: (v) => setState(() => categoryId = v),
        ),
        const SizedBox(height: Space.sm),
        TextField(controller: description, decoration: InputDecoration(labelText: l.txDescription)),
        const SizedBox(height: Space.sm),
        DropdownButtonFormField<Frequency>(
          initialValue: frequency,
          decoration: InputDecoration(labelText: l.debtFrequency),
          items: [
            for (final f in Frequency.values.where((f) => f != Frequency.once))
              DropdownMenuItem(value: f, child: Text(f.label(l))),
          ],
          onChanged: (v) => setState(() => frequency = v ?? frequency),
        ),
        if (frequency == Frequency.custom)
          TextField(
            controller: days,
            keyboardType: TextInputType.number,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(labelText: l.freqEveryDays),
          ),
        DateField(label: l.recurringStart, value: start, onChanged: (v) => setState(() => start = v)),
        DateField(label: l.recurringEnd, value: end, optional: true, onChanged: (v) => setState(() => end = v)),
        Row(
          children: [
            Expanded(child: Text(l.recurringRemind)),
            DropdownButton<int>(
              value: remind,
              items: [for (final d in const [0, 1, 2, 3, 7]) DropdownMenuItem(value: d, child: Text('$d'))],
              onChanged: (v) => setState(() => remind = v ?? remind),
            ),
          ],
        ),
        const SizedBox(height: Space.lg),
        FilledButton(
          key: const ValueKey('recurring-save'),
          onPressed: () async {
            final currency = currencyOf(accountId);
            final value = tryParseMoney(amount.text, currency);
            if (value == null || !value.isPositive) {
              ScaffoldMessenger.of(sheet).showSnackBar(SnackBar(content: Text(l.commonInvalidAmount)));
              return;
            }
            if (accountId == null || categoryId == null) {
              ScaffoldMessenger.of(sheet).showSnackBar(SnackBar(content: Text(l.commonRequired)));
              return;
            }
            final ok = await guarded(
              sheet,
              () => ref.read(servicesProvider).planning.saveRecurrence(
                    id: item?.id,
                    kind: kind,
                    amount: value,
                    accountId: accountId!,
                    categoryId: categoryId!,
                    frequency: frequency,
                    customDays: int.tryParse(days.text.trim()),
                    startDate: start ?? today(),
                    endDate: end,
                    description: description.text.trim().isEmpty ? null : description.text.trim(),
                    remindDaysBefore: remind,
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

/// Close or reopen financial periods (PRD §10).
class PeriodCloseScreen extends ConsumerWidget {
  const PeriodCloseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final hidden = ref.watch(settingsProvider.select((s) => s.hideBalances));
    final base = ref.watch(settingsProvider.select((s) => s.baseCurrency));
    final previous = ref.watch(currentPeriodProvider).previous();
    final closes = ref.watch(closesProvider).value ?? const <PeriodClose>[];
    final alreadyClosed = closes.any((c) => c.reopenedAt == null && c.start == previous.start);
    String sum(Object? minor) => moneyLabel(context, Money((minor as num?)?.toInt() ?? 0, base), hidden: hidden);
    return Scaffold(
      appBar: AppBar(title: Text(l.periodCloseTitle)),
      body: ListView(
        padding: const EdgeInsets.all(Space.lg),
        children: [
          EmptyHint(l.periodCloseHint),
          const SizedBox(height: Space.md),
          FilledButton.icon(
            key: const ValueKey('period-close'),
            onPressed: alreadyClosed
                ? null
                : () async {
                    final label = formatMonth(context, previous.start);
                    if (!await confirm(context, l.periodCloseCurrent(label))) return;
                    if (context.mounted) await guarded(context, () => ref.read(servicesProvider).planning.closePeriod(previous, base));
                  },
            icon: const Icon(Icons.lock_rounded),
            label: Text(l.periodCloseCurrent(formatMonth(context, previous.start))),
          ),
          const SizedBox(height: Space.lg),
          for (final c in closes)
            Card(
              child: ListTile(
                leading: Icon(c.reopenedAt == null ? Icons.lock_rounded : Icons.lock_open_rounded),
                title: Text('${formatDate(context, c.start)} – ${formatDate(context, c.end.subtract(const Duration(days: 1)))}'),
                subtitle: Text(
                  '${c.reopenedAt == null ? l.periodClosed : l.periodReopened}\n'
                  '${l.periodSummary(sum(c.summary['income_minor']), sum(c.summary['expenses_minor']), sum(c.summary['net_minor']))}',
                ),
                isThreeLine: true,
                trailing: c.reopenedAt != null
                    ? null
                    : TextButton(
                        onPressed: () async {
                          if (!await confirm(context, l.periodReopenConfirm)) return;
                          if (context.mounted) await guarded(context, () => ref.read(servicesProvider).planning.reopenPeriod(c.id));
                        },
                        child: Text(l.periodReopen),
                      ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Notification center: computed reminders and warnings (PRD §21).
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final alerts = ref.watch(alertsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.notificationsTitle)),
      body: alerts.isEmpty
          ? Center(child: EmptyHint(l.notificationsEmpty))
          : ListView.separated(
              padding: const EdgeInsets.all(Space.lg),
              itemCount: alerts.length,
              separatorBuilder: (_, _) => const SizedBox(height: Space.xs),
              itemBuilder: (context, i) {
                final a = alerts[i];
                final (icon, color) = alertStyle(a.kind, Theme.of(context));
                return Card(
                  child: ListTile(
                    leading: Icon(icon, color: color),
                    title: Text(alertText(context, a)),
                    onTap: () => context.push(a.route),
                  ),
                );
              },
            ),
    );
  }
}

(IconData, Color) alertStyle(AlertKind kind, ThemeData theme) => switch (kind) {
      AlertKind.billOverdue || AlertKind.installmentOverdue => (Icons.error_rounded, theme.colorScheme.error),
      AlertKind.billDue => (Icons.receipt_rounded, theme.colorScheme.primary),
      AlertKind.installmentDue => (Icons.event_repeat_rounded, theme.colorScheme.primary),
      AlertKind.recurring => (Icons.repeat_rounded, theme.colorScheme.primary),
      AlertKind.goalDone => (Icons.emoji_events_rounded, Colors.green),
      AlertKind.emergencyLow => (Icons.health_and_safety_rounded, Colors.orange),
      AlertKind.budget => (Icons.pie_chart_rounded, Colors.orange),
    };

String alertText(BuildContext context, AppAlert a) {
  final l = AppLocalizations.of(context);
  final date = formatDate(context, a.date);
  return switch (a.kind) {
    AlertKind.billDue => l.alertBillDue(a.name, date),
    AlertKind.billOverdue => l.alertBillOverdue(a.name, date),
    AlertKind.installmentDue => l.alertInstallmentDue(a.name, a.amount == null ? '' : moneyLabel(context, a.amount!), date),
    AlertKind.installmentOverdue => l.alertInstallmentOverdue(a.name, date),
    AlertKind.recurring => l.alertRecurring(a.name.isEmpty ? l.recurringTitle : a.name, date),
    AlertKind.goalDone => l.alertGoalDone(a.name),
    AlertKind.emergencyLow => l.emergencyLow,
    AlertKind.budget => l.budgetAlert(l.budgetMonthly, a.percent ?? 0),
  };
}
