import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan_core/mizan_core.dart';

import '../../app/planning_providers.dart';
import '../../app/providers.dart';
import '../../data/models.dart';
import '../../data/repositories/planning_repository.dart';
import '../../design/amount_field.dart';
import '../../design/money_text.dart';
import '../../design/spacing.dart';
import '../../design/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/pickers.dart';
import '../transactions/tx_ui.dart';

/// Budget & savings tab (PRD §10).
class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.budgetsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.xl),
        children: [
          const _MonthlyBudgetCard(),
          const SizedBox(height: Space.lg),
          _SectionLabel(l.budgetTools),
          const SizedBox(height: Space.sm),
          const _ToolsGrid(),
          const SizedBox(height: Space.lg),
          const _LimitsCard(),
          const SizedBox(height: Space.md),
          const _CategoryBudgetsCard(),
          const SizedBox(height: Space.md),
          const MonthlyPlanCard(),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(text, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant));
  }
}

/// The budget tools as tappable tiles, three to a row.
class _ToolsGrid extends StatelessWidget {
  const _ToolsGrid();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final tools = [
      (Icons.flag_rounded, l.menuGoals, '/budgets/goals'),
      (Icons.health_and_safety_rounded, l.menuEmergency, '/budgets/emergency'),
      (Icons.shopping_bag_rounded, l.menuCanBuy, '/budgets/can-buy'),
      (Icons.receipt_long_rounded, l.menuBills, '/budgets/bills'),
      (Icons.repeat_rounded, l.menuRecurring, '/budgets/recurring'),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        const gap = Space.sm;
        final columns = c.maxWidth >= 600 ? 5 : 3;
        final width = (c.maxWidth - gap * (columns - 1)) / columns;
        Widget tile(IconData icon, String label, String route) => SizedBox(
              width: width,
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: ValueKey('tool-$route'),
                  onTap: () => context.push(route),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.md),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: scheme.primary.withValues(alpha: 0.12),
                          child: Icon(icon, size: 22, color: scheme.primary),
                        ),
                        const SizedBox(height: Space.sm),
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
        // Rows of [columns] tiles; each row as tall as its tallest tile (so
        // large text never spills out), the last row centered.
        return Column(
          children: [
            for (var start = 0; start < tools.length; start += columns) ...[
              if (start > 0) const SizedBox(height: gap),
              IntrinsicHeight(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (k, (icon, label, route)) in tools.skip(start).take(columns).indexed) ...[
                      if (k > 0) const SizedBox(width: gap),
                      tile(icon, label, route),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class BudgetBar extends StatelessWidget {
  const BudgetBar(this.status, {super.key});
  final BudgetStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final p = status.percent;
    final color = p >= 100
        ? scheme.error
        : p >= 80
            ? Colors.orange
            : scheme.primary;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LinearProgressIndicator(value: (p / 100).clamp(0.0, 1.0), minHeight: 10, color: color),
    );
  }
}

class _MonthlyBudgetCard extends ConsumerWidget {
  const _MonthlyBudgetCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hidden = ref.watch(settingsProvider.select((s) => s.hideBalances));
    final status = ref.watch(monthlyBudgetStatusProvider);
    final budgets = ref.watch(budgetsProvider).value ?? const <Budget>[];
    final startDay = ref.watch(settingsProvider.select((s) => s.monthStartDay));
    final over = status != null && status.remaining.isNegative;
    return Card(
      color: scheme.primary.withValues(alpha: 0.06),
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.pie_chart_rounded, size: 20, color: scheme.primary),
                const SizedBox(width: Space.sm),
                Expanded(child: Text(l.budgetMonthly, style: theme.textTheme.titleMedium)),
                TextButton(
                  key: const ValueKey('set-monthly-budget'),
                  onPressed: () => editBudget(context, ref, scope: 'month', current: findBudget(budgets, 'month')),
                  child: Text(status == null ? l.budgetSet : l.commonEdit),
                ),
              ],
            ),
            const SizedBox(height: Space.sm),
            if (status == null) ...[
              Text(l.budgetNone, style: theme.textTheme.titleMedium),
              const SizedBox(height: Space.xs),
              EmptyHint(l.budgetSetHint),
            ] else ...[
              Text(
                over
                    ? l.budgetOver(moneyLabel(context, -status.remaining, hidden: hidden))
                    : l.budgetRemaining(moneyLabel(context, status.remaining, hidden: hidden)),
                style: theme.textTheme.headlineSmall?.copyWith(color: over ? scheme.error : null),
              ),
              const SizedBox(height: Space.md),
              BudgetBar(status),
              const SizedBox(height: Space.sm),
              Row(
                children: [
                  Expanded(
                    child: EmptyHint(l.budgetSpentOf(
                      moneyLabel(context, status.spent, hidden: hidden),
                      moneyLabel(context, status.limit, hidden: hidden),
                    )),
                  ),
                  Text(
                    l.budgetUsed(status.percent.round()),
                    style: theme.textTheme.labelLarge?.copyWith(color: over ? scheme.error : scheme.primary),
                  ),
                ],
              ),
            ],
            const Divider(height: Space.xl),
            Row(
              children: [
                Icon(Icons.event_rounded, size: 18, color: scheme.onSurfaceVariant),
                const SizedBox(width: Space.sm),
                Expanded(child: EmptyHint(l.monthStartDay)),
                DropdownButton<int>(
                  key: const ValueKey('month-start-day'),
                  value: startDay,
                  underline: const SizedBox.shrink(),
                  borderRadius: BorderRadius.circular(Radii.control),
                  items: [for (var d = 1; d <= 28; d++) DropdownMenuItem(value: d, child: Text('$d'))],
                  onChanged: (v) => v == null ? null : ref.read(settingsProvider.notifier).setMonthStartDay(v),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LimitsCard extends ConsumerWidget {
  const _LimitsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final hidden = ref.watch(settingsProvider.select((s) => s.hideBalances));
    final budgets = ref.watch(budgetsProvider).value ?? const <Budget>[];
    final todaySpent = ref.watch(todayTotalsProvider).value?.expenses;
    final weekSpent = ref.watch(weekTotalsProvider).value?.expenses;
    final period = ref.watch(currentPeriodProvider);
    final month = ref.watch(periodTotalsProvider(period)).value;
    final days = today().difference(period.start).inDays + 1;
    Widget tile(String scope, String title, Money? spent) {
      final b = findBudget(budgets, scope);
      final theme = Theme.of(context);
      return Expanded(
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('limit-$scope'),
            onTap: () => editBudget(context, ref, scope: scope, current: b),
            child: Padding(
              padding: const EdgeInsets.all(Space.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  const SizedBox(height: Space.xs),
                  Text(
                    spent == null ? '—' : moneyLabel(context, spent, hidden: hidden),
                    style: theme.textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: Space.sm),
                  if (b != null && spent != null) ...[
                    BudgetBar(BudgetStatus(limit: b.amount, spent: spent)),
                    const SizedBox(height: Space.xs),
                    EmptyHint(moneyLabel(context, b.amount, hidden: hidden)),
                  ] else
                    Text(l.budgetSet, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary)),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel(l.limitsTitle),
        const SizedBox(height: Space.sm),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              tile('day', l.limitDaily, todaySpent),
              const SizedBox(width: Space.sm),
              tile('week', l.limitWeekly, weekSpent),
            ],
          ),
        ),
        if (month != null && days > 0) ...[
          const SizedBox(height: Space.sm),
          EmptyHint(l.limitAverage(moneyLabel(context, Money(month.expenses.minor ~/ days, month.expenses.currency), hidden: hidden))),
        ],
      ],
    );
  }
}

class _CategoryBudgetsCard extends ConsumerWidget {
  const _CategoryBudgetsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final hidden = ref.watch(settingsProvider.select((s) => s.hideBalances));
    final base = ref.watch(settingsProvider.select((s) => s.baseCurrency));
    final budgets = (ref.watch(budgetsProvider).value ?? const <Budget>[])
        .where((b) => b.scope == 'month' && b.categoryId != null)
        .toList();
    final categories = ref.watch(categoriesProvider).value ?? const <Category>[];
    final spending = ref.watch(categorySpendingProvider(ref.watch(currentPeriodProvider))).value ?? const {};
    return SectionCard(
      icon: Icons.category_rounded,
      title: l.budgetCategories,
      trailing: IconButton(
        key: const ValueKey('add-category-budget'),
        tooltip: l.budgetAddCategory,
        icon: const Icon(Icons.add_rounded),
        onPressed: () => editBudget(context, ref, scope: 'month', pickCategory: true),
      ),
      child: budgets.isEmpty
          ? EmptyHint(l.budgetNone)
          : Column(
              children: [
                for (final b in budgets)
                  () {
                    final cat = findCategory(categories, b.categoryId!);
                    final status = BudgetStatus(limit: b.amount, spent: Money(spending[b.categoryId] ?? 0, base));
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                        child: Icon(categoryIcon(cat?.icon ?? ''), color: Theme.of(context).colorScheme.primary),
                      ),
                      title: Text(cat?.name(lang) ?? ''),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.budgetSpentOf(
                            moneyLabel(context, status.spent, hidden: hidden),
                            moneyLabel(context, status.limit, hidden: hidden),
                          )),
                          const SizedBox(height: Space.xs),
                          BudgetBar(status),
                        ],
                      ),
                      onTap: () => editBudget(context, ref, scope: 'month', current: b),
                    );
                  }(),
              ],
            ),
    );
  }
}

/// Sets, changes or (with 0) removes a budget.
Future<void> editBudget(
  BuildContext context,
  WidgetRef ref, {
  required String scope,
  Budget? current,
  bool pickCategory = false,
}) async {
  final l = AppLocalizations.of(context);
  final base = ref.read(settingsProvider).baseCurrency;
  final amount = TextEditingController(
    text: current == null ? '' : current.amount.toDecimal().toString(),
  );
  String? categoryId = current?.categoryId;
  await showFormSheet<void>(
    context,
    (sheet, setState) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.budgetSet, style: Theme.of(sheet).textTheme.titleLarge),
        const SizedBox(height: Space.md),
        if (pickCategory) ...[
          CategoryDropdown(kind: CategoryKind.expense, value: categoryId, onChanged: (v) => setState(() => categoryId = v)),
          const SizedBox(height: Space.sm),
        ],
        AmountField(key: const ValueKey('budget-amount'), controller: amount, label: l.budgetAmount, currency: base, autofocus: true),
        const SizedBox(height: Space.xs),
        EmptyHint(l.budgetZeroRemoves),
        const SizedBox(height: Space.lg),
        FilledButton(
          key: const ValueKey('budget-save'),
          onPressed: () async {
            final value = tryParseMoney(amount.text, base) ?? Money.zero(base);
            if (pickCategory && categoryId == null) {
              ScaffoldMessenger.of(sheet).showSnackBar(SnackBar(content: Text(l.commonRequired)));
              return;
            }
            final ok = await guarded(
              sheet,
              () => ref.read(servicesProvider).planning.setBudget(scope: scope, categoryId: categoryId, amount: value),
            );
            if (ok && sheet.mounted) Navigator.pop(sheet);
          },
          child: Text(l.commonSave),
        ),
      ],
    ),
  );
}

/// Expected income minus commitments for the current month (PRD §10).
class MonthlyPlanCard extends ConsumerWidget {
  const MonthlyPlanCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final hidden = ref.watch(settingsProvider.select((s) => s.hideBalances));
    final plan = ref.watch(monthlyPlanProvider);
    String m(Money v) => moneyLabel(context, v, hidden: hidden);
    Widget line(String label, Money v, {bool bold = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              Expanded(child: Text(label, style: bold ? theme.textTheme.titleSmall : null)),
              const SizedBox(width: Space.sm),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(m(v), textDirection: TextDirection.ltr, style: bold ? theme.textTheme.titleSmall : null),
                ),
              ),
            ],
          ),
        );
    return SectionCard(
      icon: Icons.calendar_month_rounded,
      title: l.planTitle,
      trailing: IconButton(
        tooltip: l.commonEdit,
        icon: const Icon(Icons.edit_rounded),
        onPressed: () => _editIncome(context, ref, plan.expectedIncome),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          line(l.planExpectedIncome, plan.expectedIncome, bold: true),
          EmptyHint(l.planIncomeHint),
          const SizedBox(height: Space.sm),
          line(l.planBills, plan.totalOf('bill')),
          line(l.planInstallments, plan.totalOf('installment')),
          line(l.planRecurring, plan.totalOf('recurring')),
          line(l.planGoals, plan.totalOf('goal')),
          const Divider(),
          line(l.planAvailable, plan.available, bold: true),
        ],
      ),
    );
  }

  Future<void> _editIncome(BuildContext context, WidgetRef ref, Money current) async {
    final l = AppLocalizations.of(context);
    final base = ref.read(settingsProvider).baseCurrency;
    final c = TextEditingController(text: current.toDecimal().toString());
    await showFormSheet<void>(
      context,
      (sheet, _) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.planExpectedIncome, style: Theme.of(sheet).textTheme.titleLarge),
          const SizedBox(height: Space.md),
          AmountField(controller: c, label: l.planExpectedIncome, currency: base, autofocus: true),
          const SizedBox(height: Space.lg),
          FilledButton(
            onPressed: () async {
              await ref.read(expectedIncomeOverrideProvider.notifier).set(tryParseMoney(c.text, base));
              if (sheet.mounted) Navigator.pop(sheet);
            },
            child: Text(l.commonSave),
          ),
        ],
      ),
    );
  }
}
