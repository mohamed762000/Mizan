import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan_core/mizan_core.dart';

import '../../app/providers.dart';
import '../../data/models.dart';
import '../../design/formats.dart';
import '../../design/money_text.dart';
import '../../design/spacing.dart';
import '../../design/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import 'tx_ui.dart';

enum _PeriodChoice { thisMonth, lastMonth, all }

/// Transactions tab (PRD screen 9): search, filters and a day-grouped list.
class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _search = TextEditingController();
  _PeriodChoice _period = _PeriodChoice.thisMonth;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _setPeriod(_PeriodChoice choice) {
    final current = ref.read(currentPeriodProvider);
    final filter = ref.read(txFilterProvider);
    final range = switch (choice) {
      _PeriodChoice.thisMonth => (current.start, current.end),
      _PeriodChoice.lastMonth => (current.previous().start, current.start),
      _PeriodChoice.all => (null, null),
    };
    setState(() => _period = choice);
    ref.read(txFilterProvider.notifier).set(TxFilter(
          from: range.$1,
          to: range.$2,
          accountId: filter.accountId,
          categoryId: filter.categoryId,
          kinds: filter.kinds,
          query: filter.query,
        ));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final filter = ref.watch(txFilterProvider);
    final list = ref.watch(txListProvider);
    final accounts = ref.watch(allAccountsProvider).value ?? const <Account>[];
    final kind = filter.kinds?.length == 1 ? filter.kinds!.single : null;

    return Scaffold(
      appBar: AppBar(title: Text(l.txTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 0),
            child: TextField(
              key: const ValueKey('tx-search'),
              controller: _search,
              decoration: InputDecoration(
                hintText: l.txSearchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _search.clear();
                          ref.read(txFilterProvider.notifier).set(filter.copyWith(query: ''));
                          setState(() {});
                        },
                      ),
              ),
              onChanged: (text) {
                ref.read(txFilterProvider.notifier).set(filter.copyWith(query: text));
                setState(() {});
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, 0),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<TxKind?>(
                key: const ValueKey('tx-kind-filter'),
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                segments: [
                  for (final k in [null, TxKind.expense, TxKind.income, TxKind.transfer])
                    ButtonSegment(value: k, label: Text(k == null ? l.txAll : k.label(l), maxLines: 1)),
                ],
                selected: {kind},
                onSelectionChanged: (s) {
                  final k = s.first;
                  ref.read(txFilterProvider.notifier).set(k == null
                      ? filter.copyWith(clearKinds: true)
                      : filter.copyWith(kinds: k == TxKind.expense ? {TxKind.expense, TxKind.refund} : {k}));
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.sm),
            child: Row(
              children: [
                Expanded(
                  child: _FilterPill<_PeriodChoice>(
                    key: const ValueKey('tx-period-filter'),
                    icon: Icons.calendar_month_rounded,
                    label: switch (_period) {
                      _PeriodChoice.thisMonth => l.periodThisMonth,
                      _PeriodChoice.lastMonth => l.periodLastMonth,
                      _PeriodChoice.all => l.periodAll,
                    },
                    active: _period != _PeriodChoice.thisMonth,
                    tooltip: l.txPeriod,
                    options: [
                      (_PeriodChoice.thisMonth, l.periodThisMonth),
                      (_PeriodChoice.lastMonth, l.periodLastMonth),
                      (_PeriodChoice.all, l.periodAll),
                    ],
                    selected: _period,
                    onSelected: _setPeriod,
                  ),
                ),
                if (accounts.length > 1) ...[
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: _FilterPill<String?>(
                      key: const ValueKey('tx-account-filter'),
                      icon: Icons.account_balance_wallet_outlined,
                      label: accounts.where((a) => a.id == filter.accountId).firstOrNull?.name ?? l.txAccount,
                      active: filter.accountId != null,
                      tooltip: l.txAccount,
                      options: [
                        (null, l.txAll),
                        for (final a in accounts) (a.id, a.name),
                      ],
                      selected: filter.accountId,
                      onSelected: (id) => ref
                          .read(txFilterProvider.notifier)
                          .set(id == null ? filter.copyWith(clearAccount: true) : filter.copyWith(accountId: id)),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: list.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Center(child: EmptyHint(l.commonError)),
              data: (items) {
                if (items.isEmpty) {
                  final filtered = (filter.query ?? '').isNotEmpty || filter.kinds != null || filter.accountId != null;
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(Space.xl),
                      child: EmptyHint(filtered ? l.txNoResults : l.txEmpty),
                    ),
                  );
                }
                return _GroupedList(items);
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// A rounded drop-down button for one filter. Tinted when it narrows the
/// list, so an active filter is visible at a glance.
class _FilterPill<T> extends StatelessWidget {
  const _FilterPill({
    super.key,
    required this.icon,
    required this.label,
    required this.active,
    required this.tooltip,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final IconData icon;
  final String label;
  final bool active;
  final String tooltip;
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = active ? scheme.onSecondaryContainer : scheme.onSurfaceVariant;
    return PopupMenuButton<int>(
      tooltip: tooltip,
      position: PopupMenuPosition.under,
      onSelected: (i) => onSelected(options[i].$1),
      itemBuilder: (_) => [
        for (var i = 0; i < options.length; i++)
          CheckedPopupMenuItem(value: i, checked: options[i].$1 == selected, child: Text(options[i].$2)),
      ],
      child: Container(
        height: 44,
        padding: const EdgeInsetsDirectional.only(start: Space.md, end: Space.sm),
        decoration: BoxDecoration(
          color: active ? scheme.secondaryContainer : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(Radii.control),
          border: Border.all(color: active ? scheme.secondaryContainer : scheme.outlineVariant),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: fg),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(color: fg),
              ),
            ),
            Icon(Icons.expand_more_rounded, size: 20, color: fg),
          ],
        ),
      ),
    );
  }
}

class _GroupedList extends ConsumerWidget {
  const _GroupedList(this.items);
  final List<Tx> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final base = ref.watch(settingsProvider.select((s) => s.baseCurrency));
    final hidden = ref.watch(settingsProvider.select((s) => s.hideBalances));
    final rows = <Widget>[];
    DateTime? day;
    for (final tx in items) {
      final local = tx.occurredAt.toLocal();
      final d = DateTime(local.year, local.month, local.day);
      if (d != day) {
        day = d;
        final sameDay = items.where((t) {
          final x = t.occurredAt.toLocal();
          return x.year == d.year && x.month == d.month && x.day == d.day;
        });
        final net = PeriodTotals.of(
          [for (final t in sameDay) ReportEntry(kind: t.kind, baseAmount: t.baseAmount, date: d)],
          base,
        ).net;
        rows.add(Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, Space.xs),
          child: Row(
            children: [
              Expanded(child: Text(formatDayHeader(context, d), style: theme.textTheme.labelLarge)),
              MoneyText(net, hidden: hidden, style: theme.textTheme.labelLarge),
            ],
          ),
        ));
      }
      rows.add(TxTile(tx));
    }
    return ListView(padding: const EdgeInsets.only(bottom: 96), children: rows);
  }
}
