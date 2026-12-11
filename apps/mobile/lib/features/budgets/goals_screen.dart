import 'package:flutter_riverpod/flutter_riverpod.dart';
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

/// Savings goals (PRD §10). Goals are earmarks (D5): money stays in the
/// accounts and is only set aside from the spendable amount.
class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final goals = ref.watch(goalsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.goalsTitle)),
      // Start side, so it never covers the shell's (+) button.
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('goal-add'),
        onPressed: () => editGoal(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: Text(l.goalAdd),
      ),
      body: goals.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: EmptyHint(l.commonError)),
        data: (all) {
          final items = all.where((g) => !g.isEmergencyFund && !g.archived).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 96),
            children: [
              EmptyHint(l.goalEarmarkHint),
              const SizedBox(height: Space.md),
              if (items.isEmpty) EmptyHint(l.goalsEmpty),
              for (final g in items) ...[GoalCard(goal: g), const SizedBox(height: Space.md)],
            ],
          );
        },
      ),
    );
  }
}

class GoalCard extends ConsumerWidget {
  const GoalCard({super.key, required this.goal});
  final Goal goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final hidden = ref.watch(settingsProvider.select((s) => s.hideBalances));
    final p = GoalProgress(target: goal.target, saved: goal.saved, deadline: goal.deadline);
    final perMonth = p.perMonth(today());
    final perWeek = p.perWeek(today());
    return SectionCard(
      icon: goal.isEmergencyFund ? Icons.health_and_safety_rounded : Icons.flag_rounded,
      title: goal.name,
      trailing: PopupMenuButton<String>(
        onSelected: (v) async {
          if (v == 'edit') await editGoal(context, ref, goal: goal);
          if (v == 'archive' && context.mounted) {
            await guarded(context, () => ref.read(servicesProvider).planning.setGoalArchived(goal.id, true));
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(value: 'edit', child: Text(l.commonEdit)),
          if (!goal.isEmergencyFund) PopupMenuItem(value: 'archive', child: Text(l.goalArchive)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.goalSaved(moneyLabel(context, goal.saved, hidden: hidden), moneyLabel(context, goal.target, hidden: hidden), p.percent)),
          const SizedBox(height: Space.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(value: p.percent / 100, minHeight: 10),
          ),
          const SizedBox(height: Space.sm),
          if (p.done && goal.target.isPositive)
            Text(l.goalDone)
          else ...[
            if (goal.deadline != null) EmptyHint('${l.commonDate}: ${formatDate(context, goal.deadline!)}'),
            if (perMonth != null) Text(l.goalPerMonth(moneyLabel(context, perMonth, hidden: hidden))),
            if (perWeek != null) EmptyHint(l.goalPerWeek(moneyLabel(context, perWeek, hidden: hidden))),
          ],
          const SizedBox(height: Space.sm),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  key: ValueKey('goal-deposit-${goal.id}'),
                  onPressed: () => moveGoalMoney(context, ref, goal, deposit: true),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l.goalDeposit),
                ),
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: goal.saved.isPositive ? () => moveGoalMoney(context, ref, goal, deposit: false) : null,
                  icon: const Icon(Icons.remove_rounded),
                  label: Text(l.goalWithdraw),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Future<void> editGoal(BuildContext context, WidgetRef ref, {Goal? goal}) async {
  final l = AppLocalizations.of(context);
  final base = ref.read(settingsProvider).baseCurrency;
  final currency = goal?.target.currency ?? base;
  final name = TextEditingController(text: goal?.name);
  final target = TextEditingController(text: goal == null ? '' : goal.target.toDecimal().toString());
  DateTime? deadline = goal?.deadline;
  await showFormSheet<void>(
    context,
    (sheet, setState) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(goal == null ? l.goalAdd : l.commonEdit, style: Theme.of(sheet).textTheme.titleLarge),
        const SizedBox(height: Space.md),
        TextField(key: const ValueKey('goal-name'), controller: name, decoration: InputDecoration(labelText: l.goalName)),
        const SizedBox(height: Space.sm),
        AmountField(key: const ValueKey('goal-target'), controller: target, label: l.goalTarget, currency: currency),
        DateField(label: l.goalDeadline, value: deadline, optional: true, onChanged: (v) => setState(() => deadline = v)),
        const SizedBox(height: Space.md),
        FilledButton(
          key: const ValueKey('goal-save'),
          onPressed: () async {
            final value = tryParseMoney(target.text, currency);
            if (value == null) {
              ScaffoldMessenger.of(sheet).showSnackBar(SnackBar(content: Text(l.commonInvalidAmount)));
              return;
            }
            final ok = await guarded(
              sheet,
              () => ref.read(servicesProvider).planning.saveGoal(
                    id: goal?.id,
                    name: name.text,
                    target: value,
                    deadline: deadline,
                    isEmergencyFund: goal?.isEmergencyFund ?? false,
                    emergencyMonths: goal?.emergencyMonths,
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

/// Sets money aside for [goal] (deposit) or releases it (withdraw).
Future<void> moveGoalMoney(BuildContext context, WidgetRef ref, Goal goal, {required bool deposit}) async {
  final l = AppLocalizations.of(context);
  final amount = TextEditingController();
  await showFormSheet<void>(
    context,
    (sheet, _) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(deposit ? l.goalDeposit : l.goalWithdraw, style: Theme.of(sheet).textTheme.titleLarge),
        if (!deposit && goal.isEmergencyFund) ...[
          const SizedBox(height: Space.sm),
          Text(l.emergencyWithdrawWarning, style: TextStyle(color: Theme.of(sheet).colorScheme.error)),
        ],
        const SizedBox(height: Space.md),
        AmountField(
          key: const ValueKey('goal-move-amount'),
          controller: amount,
          label: l.txAmount,
          currency: goal.target.currency,
          autofocus: true,
        ),
        const SizedBox(height: Space.lg),
        FilledButton(
          key: const ValueKey('goal-move-save'),
          onPressed: () async {
            final value = tryParseMoney(amount.text, goal.target.currency);
            if (value == null || !value.isPositive) {
              ScaffoldMessenger.of(sheet).showSnackBar(SnackBar(content: Text(l.commonInvalidAmount)));
              return;
            }
            if (!deposit && value > goal.saved) {
              ScaffoldMessenger.of(sheet).showSnackBar(SnackBar(content: Text(l.debtOverpay)));
              return;
            }
            final ok = await guarded(
              sheet,
              () => ref.read(servicesProvider).planning.moveGoalMoney(goal.id, deposit ? value : -value),
            );
            if (ok && sheet.mounted) Navigator.pop(sheet);
          },
          child: Text(l.commonSave),
        ),
      ],
    ),
  );
}

/// Emergency fund (PRD §10): a special goal whose target can be computed
/// from essential spending.
class EmergencyFundScreen extends ConsumerWidget {
  const EmergencyFundScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final goals = ref.watch(goalsProvider).value;
    final fund = goals?.where((g) => g.isEmergencyFund && !g.archived).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(l.emergencyTitle)),
      body: goals == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(Space.lg),
              children: [
                if (fund != null) ...[
                  GoalCard(goal: fund),
                  const SizedBox(height: Space.md),
                  if (GoalProgress(target: fund.target, saved: fund.saved).percent < 50 && fund.target.isPositive)
                    Text(l.emergencyLow, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ],
                const SizedBox(height: Space.md),
                FilledButton.icon(
                  key: const ValueKey('emergency-setup'),
                  onPressed: () => _setup(context, ref, fund),
                  icon: const Icon(Icons.tune_rounded),
                  label: Text(fund == null ? l.emergencySetup : l.commonEdit),
                ),
                const SizedBox(height: Space.md),
                EmptyHint(l.goalEarmarkHint),
              ],
            ),
    );
  }

  Future<void> _setup(BuildContext context, WidgetRef ref, Goal? fund) async {
    final l = AppLocalizations.of(context);
    final base = ref.read(settingsProvider).baseCurrency;
    final txs = ref.read(servicesProvider).transactions;
    final period = ref.read(currentPeriodProvider);
    // Average essential spending of the three full months before this one.
    final months = <Money>[];
    var p = period.previous();
    for (var i = 0; i < 3; i++) {
      months.add(Money(await txs.essentialSpending(p.start, p.end), base));
      p = p.previous();
    }
    final average = averageMonthly(months, Money.zero(base));
    if (!context.mounted) return;
    var count = fund?.emergencyMonths ?? 6;
    var manual = false;
    final target = TextEditingController(text: fund?.target.toDecimal().toString() ?? '');
    await showFormSheet<void>(
      context,
      (sheet, setState) {
        final auto = emergencyTarget(average, count);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.emergencySetup, style: Theme.of(sheet).textTheme.titleLarge),
            const SizedBox(height: Space.md),
            Text(l.emergencyMonths),
            const SizedBox(height: Space.sm),
            SegmentedButton<int>(
              segments: [for (final m in const [3, 6, 12]) ButtonSegment(value: m, label: Text('$m'))],
              selected: {count},
              onSelectionChanged: (s) => setState(() => count = s.first),
            ),
            const SizedBox(height: Space.md),
            Text(l.emergencyAuto(moneyLabel(sheet, auto))),
            EmptyHint(l.emergencyAutoHint),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.emergencyManual),
              value: manual,
              onChanged: (v) => setState(() => manual = v),
            ),
            if (manual) AmountField(controller: target, label: l.goalTarget, currency: base),
            const SizedBox(height: Space.lg),
            FilledButton(
              key: const ValueKey('emergency-save'),
              onPressed: () async {
                final value = manual ? tryParseMoney(target.text, base) : auto;
                if (value == null) {
                  ScaffoldMessenger.of(sheet).showSnackBar(SnackBar(content: Text(l.commonInvalidAmount)));
                  return;
                }
                final ok = await guarded(
                  sheet,
                  () => ref.read(servicesProvider).planning.saveGoal(
                        id: fund?.id,
                        name: l.emergencyTitle,
                        target: value,
                        isEmergencyFund: true,
                        emergencyMonths: count,
                      ),
                );
                if (ok && sheet.mounted) Navigator.pop(sheet);
              },
              child: Text(l.commonSave),
            ),
          ],
        );
      },
    );
  }
}

/// "Can I buy it?" (PRD §10): a deterministic local check, no AI.
class CanBuyScreen extends ConsumerStatefulWidget {
  const CanBuyScreen({super.key});

  @override
  ConsumerState<CanBuyScreen> createState() => _CanBuyScreenState();
}

class _CanBuyScreenState extends ConsumerState<CanBuyScreen> {
  final _price = TextEditingController();
  PurchaseCheck? _result;

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  void _check() {
    final base = ref.read(settingsProvider).baseCurrency;
    final price = tryParseMoney(_price.text, base);
    if (price == null || !price.isPositive) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).commonInvalidAmount)));
      return;
    }
    setState(() {
      _result = canIBuy(
        price: price,
        available: ref.read(spendableProvider),
        upcoming: ref.read(upcoming30Provider),
        budgetRemaining: ref.read(monthlyBudgetStatusProvider)?.remaining,
        monthlyGoalNeed: ref.read(monthlyGoalNeedProvider),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final base = ref.watch(settingsProvider.select((s) => s.baseCurrency));
    final spendable = ref.watch(spendableProvider);
    final upcoming = ref.watch(upcoming30Provider);
    final r = _result;
    final (icon, color, verdict) = switch (r?.verdict) {
      PurchaseVerdict.yes => (Icons.check_circle_rounded, Colors.green, l.canBuyYes),
      PurchaseVerdict.careful => (Icons.warning_rounded, Colors.orange, l.canBuyCareful),
      PurchaseVerdict.no => (Icons.cancel_rounded, theme.colorScheme.error, l.canBuyNo),
      null => (Icons.help_rounded, theme.colorScheme.primary, ''),
    };
    return Scaffold(
      appBar: AppBar(title: Text(l.canBuyTitle)),
      body: ReadableWidth(
        child: ListView(
          padding: const EdgeInsets.all(Space.lg),
          children: [
            AmountField(key: const ValueKey('canbuy-price'), controller: _price, label: l.canBuyPrice, currency: base, autofocus: true),
            const SizedBox(height: Space.md),
            FilledButton(key: const ValueKey('canbuy-check'), onPressed: _check, child: Text(l.canBuyCheck)),
            const SizedBox(height: Space.lg),
            Text(l.canBuyAvailable(moneyLabel(context, spendable))),
            Text(l.canBuyUpcoming(moneyLabel(context, upcoming))),
            EmptyHint(l.canBuyBaseOnly),
            if (r != null) ...[
              const SizedBox(height: Space.lg),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(Space.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(icon, color: color, size: 32),
                          const SizedBox(width: Space.sm),
                          Expanded(child: Text(verdict, key: const ValueKey('canbuy-verdict'), style: theme.textTheme.titleLarge)),
                        ],
                      ),
                      const SizedBox(height: Space.sm),
                      for (final reason in r.reasons)
                        Padding(
                          padding: const EdgeInsets.only(top: Space.xs),
                          child: Text('• ${_reason(reason, l)}'),
                        ),
                      const SizedBox(height: Space.sm),
                      Text(l.canBuyAfter(moneyLabel(context, r.cashAfterCommitments))),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _reason(PurchaseReason r, AppLocalizations l) => switch (r) {
        PurchaseReason.notEnoughCash => l.reasonNotEnoughCash,
        PurchaseReason.breaksCommitments => l.reasonBreaksCommitments,
        PurchaseReason.overBudget => l.reasonOverBudget,
        PurchaseReason.delaysGoals => l.reasonDelaysGoals,
        PurchaseReason.affordable => l.reasonAffordable,
      };
}
