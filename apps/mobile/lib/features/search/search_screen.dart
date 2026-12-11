import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan_core/mizan_core.dart';

import '../../app/planning_providers.dart';
import '../../app/providers.dart';
import '../../data/models.dart';
import '../../data/repositories/planning_repository.dart';
import '../../design/amount_field.dart';
import '../../design/spacing.dart';
import '../../design/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../transactions/tx_ui.dart';

const _historyKey = 'search.history';

/// Global search across MIZAN's data (PRD §17). Everything runs locally.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _query = TextEditingController();
  final _min = TextEditingController();
  final _max = TextEditingController();
  List<String> _history = const [];
  List<Tx> _txs = const [];
  String _q = '';

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    for (final c in [_query, _min, _max]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final raw = (await ref.read(servicesProvider).settings.readAll())[_historyKey];
    if (!mounted || raw == null || raw.isEmpty) return;
    setState(() => _history = (jsonDecode(raw) as List).cast<String>());
  }

  Future<void> _saveHistory(List<String> items) async {
    setState(() => _history = items);
    await ref.read(servicesProvider).settings.write(_historyKey, jsonEncode(items));
  }

  Future<void> _run(String q) async {
    q = normalizeNumerals(q).trim();
    setState(() => _q = q);
    if (q.isEmpty) return setState(() => _txs = const []);
    final txs = await ref.read(servicesProvider).transactions.watch(TxFilter(query: q), limit: 200).first;
    if (!mounted || _q != q) return;
    setState(() => _txs = txs);
    if (q.length >= 2) await _saveHistory([q, ..._history.where((h) => h != q)].take(10).toList());
  }

  bool _amountOk(Money m) {
    final base = m.currency;
    Money? parse(String raw) {
      if (raw.trim().isEmpty) return null;
      try {
        return Money.parse(normalizeNumerals(raw).trim(), base);
      } catch (_) {
        return null;
      }
    }

    final lo = parse(_min.text);
    final hi = parse(_max.text);
    final v = m.abs().minor;
    return (lo == null || v >= lo.minor) && (hi == null || v <= hi.minor);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final q = _q.toLowerCase();
    bool has(String? s) => q.isNotEmpty && s != null && s.toLowerCase().contains(q);
    final accounts = (ref.watch(allAccountsProvider).value ?? const <Account>[]).where((a) => has(a.name)).toList();
    final categories =
        (ref.watch(categoriesProvider).value ?? const <Category>[]).where((c) => has(c.nameAr) || has(c.nameEn)).toList();
    final debts = (ref.watch(debtsProvider).value ?? const <Debt>[]).where((d) => has(d.counterparty)).toList();
    final bills = (ref.watch(billsProvider).value ?? const <Bill>[]).where((b) => has(b.name)).toList();
    final goals = (ref.watch(goalsProvider).value ?? const <Goal>[]).where((g) => has(g.name)).toList();
    final txs = _txs.where((t) => _amountOk(t.amount)).toList();
    final empty = q.isNotEmpty && txs.isEmpty && accounts.isEmpty && categories.isEmpty && debts.isEmpty && bills.isEmpty && goals.isEmpty;

    Widget section(String title, List<Widget> tiles) => tiles.isEmpty
        ? const SizedBox.shrink()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(0, Space.md, 0, Space.xs),
                child: Text(title, style: Theme.of(context).textTheme.titleSmall),
              ),
              ...tiles,
            ],
          );

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          key: const ValueKey('search-field'),
          controller: _query,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(hintText: l.searchHint, border: InputBorder.none),
          onChanged: _run,
          onSubmitted: _run,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 96),
        children: [
          Row(
            children: [
              Expanded(child: AmountField(controller: _min, label: l.searchMinAmount, onChanged: (_) => setState(() {}))),
              const SizedBox(width: Space.sm),
              Expanded(child: AmountField(controller: _max, label: l.searchMaxAmount, onChanged: (_) => setState(() {}))),
            ],
          ),
          if (q.isEmpty && _history.isNotEmpty) ...[
            const SizedBox(height: Space.md),
            Row(
              children: [
                Expanded(child: Text(l.searchRecent, style: Theme.of(context).textTheme.titleSmall)),
                TextButton(onPressed: () => _saveHistory(const []), child: Text(l.searchClearHistory)),
              ],
            ),
            Wrap(
              spacing: Space.xs,
              children: [
                for (final h in _history)
                  ActionChip(
                    label: Text(h),
                    onPressed: () {
                      _query.text = h;
                      _run(h);
                    },
                  ),
              ],
            ),
          ],
          if (empty) Padding(padding: const EdgeInsets.all(Space.xl), child: Center(child: EmptyHint(l.searchNoResults))),
          section(l.searchTransactions, [for (final t in txs) TxTile(t)]),
          section(l.searchAccounts, [
            for (final a in accounts)
              ListTile(leading: const Icon(Icons.account_balance_wallet_rounded), title: Text(a.name), onTap: () => context.push('/more/accounts/${a.id}')),
          ]),
          section(l.searchDebts, [
            for (final d in debts)
              ListTile(leading: const Icon(Icons.handshake_rounded), title: Text(d.counterparty), onTap: () => context.push('/debts/${d.id}')),
          ]),
          section(l.searchBills, [
            for (final b in bills)
              ListTile(leading: const Icon(Icons.receipt_rounded), title: Text(b.name), onTap: () => context.push('/budgets/bills/${b.id}')),
          ]),
          section(l.searchGoals, [
            for (final g in goals)
              ListTile(leading: const Icon(Icons.flag_rounded), title: Text(g.name), onTap: () => context.push('/budgets/goals')),
          ]),
          section(l.searchCategories, [
            for (final c in categories)
              ListTile(
                leading: Icon(categoryIcon(c.icon)),
                title: Text(c.name(lang)),
                onTap: () {
                  ref.read(txFilterProvider.notifier).set(TxFilter(categoryId: c.id));
                  context.go('/transactions');
                },
              ),
          ]),
        ],
      ),
    );
  }
}
