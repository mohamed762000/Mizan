import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import '../common/pickers.dart';
import 'statement_loader.dart';

/// Statement reconciliation (PRD §14). Nothing changes without approval.
class ReconcileScreen extends ConsumerStatefulWidget {
  const ReconcileScreen({super.key});

  @override
  ConsumerState<ReconcileScreen> createState() => _ReconcileScreenState();
}

class _ReconcileScreenState extends ConsumerState<ReconcileScreen> {
  final _balance = TextEditingController();
  Account? _account;
  ParsedStatement? _statement;
  Reconciliation? _result;
  bool _busy = false;

  @override
  void dispose() {
    _balance.dispose();
    super.dispose();
  }

  Future<void> _compare() async {
    final account = _account, statement = _statement;
    if (account == null || statement == null || statement.rows.isEmpty) return;
    setState(() => _busy = true);
    final services = ref.read(servicesProvider);
    final dates = statement.rows.map((r) => r.date).toList()..sort();
    final ledger = await services.reports.ledgerLines(account.id, account.currency, dates.first, dates.last);
    Money? statementBalance;
    try {
      if (_balance.text.trim().isNotEmpty) statementBalance = Money.parse(normalizeNumerals(_balance.text.trim()), account.currency);
    } catch (_) {}
    final app = Money(await services.reports.balanceAt(account.id, dates.last), account.currency);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _result = reconcile(statement: statement.rows, ledger: ledger, statementBalance: statementBalance, appBalance: statementBalance == null ? null : app);
    });
  }

  Future<void> _log(String action, Map<String, Object?> details) async {
    final services = ref.read(servicesProvider);
    await services.db.transaction(() async {
      await services.journal.record(
        action: action,
        entity: 'reconciliation',
        entityId: _account!.id,
        hlc: await services.journal.nextHlc(),
        after: details,
        sync: false,
      );
    });
  }

  Future<void> _addMissing() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final rows = _result!.missing;
    final categories = ref.read(categoriesProvider).value ?? const <Category>[];
    try {
      final n = await saveStatementRows(ref, _account!, rows, {for (final r in rows) r.index: suggestCategory(r, categories)});
      await _log('reconcile_add', {'count': n});
      messenger.showSnackBar(SnackBar(content: Text(l.importDone(n))));
      await _compare();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorText(e, l))));
    }
  }

  Future<void> _adjust(Money diff) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (!await confirm(context, l.reconcileAdjust(moneyLabel(context, diff)))) return;
    final services = ref.read(servicesProvider);
    final base = ref.read(settingsProvider).baseCurrency;
    final account = _account!;
    final categories = ref.read(categoriesProvider).value ?? const <Category>[];
    final income = diff.isPositive;
    final cat = categories.where((c) => c.systemKey == (income ? 'other_income' : 'other_expense')).firstOrNull;
    final amount = diff.abs();
    try {
      await services.transactions.save(
        TxInput(
          kind: income ? TxKind.income : TxKind.expense,
          amount: amount,
          occurredAt: DateTime.now(),
          legs: [(accountId: account.id, share: amount, accountAmount: null)],
          splits: [if (cat != null) (categoryId: cat.id, amount: amount)],
          description: l.reconcileAdjustNote,
          rate: account.currency == base ? null : await services.rates.latest(account.currency, base),
          origin: 'adjustment',
        ),
        baseCurrency: base,
      );
      await _log('reconcile_adjust', {'amount': diff.toFixedString(), 'currency': diff.currency.code});
      messenger.showSnackBar(SnackBar(content: Text(l.reconcileSaved)));
      await _compare();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorText(e, l))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final r = _result;
    Widget rowTile(String title, DateTime date, Money amount) => ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text(title.isEmpty ? '—' : title, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(formatDate(context, date)),
          trailing: MoneyText(amount),
        );
    return Scaffold(
      appBar: AppBar(title: Text(l.reconcileTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 96),
        children: [
          StatementLoader(
            onParsed: (a, s) => setState(() {
              _account = a;
              _statement = s;
              _result = null;
            }),
          ),
          const SizedBox(height: Space.sm),
          AmountField(controller: _balance, label: l.reconcileBalance, currency: _account?.currency, allowNegative: true),
          const SizedBox(height: Space.sm),
          FilledButton(
            key: const ValueKey('reconcile-run'),
            onPressed: _busy || _statement == null ? null : _compare,
            child: Text(l.reconcileRun),
          ),
          if (r != null) ...[
            const SizedBox(height: Space.md),
            Text(l.reconcileMatched(r.matched.length), style: Theme.of(context).textTheme.titleMedium),
            if (r.difference != null)
              Text(r.balanced ? l.reconcileBalanced : l.reconcileDifference(moneyLabel(context, r.difference!))),
            SectionCard(
              icon: Icons.playlist_add_rounded,
              title: l.reconcileMissing,
              child: Column(
                children: [
                  for (final m in r.missing) rowTile(m.description, m.date, m.amount),
                  if (r.missing.isEmpty) EmptyHint('0'),
                  if (r.missing.isNotEmpty) FilledButton.tonal(onPressed: _addMissing, child: Text(l.reconcileAddMissing)),
                ],
              ),
            ),
            const SizedBox(height: Space.sm),
            SectionCard(
              icon: Icons.playlist_remove_rounded,
              title: l.reconcileExtra,
              child: Column(children: [for (final e in r.extra) rowTile(e.description, e.date, e.delta), if (r.extra.isEmpty) EmptyHint('0')]),
            ),
            const SizedBox(height: Space.sm),
            SectionCard(
              icon: Icons.copy_all_rounded,
              title: l.reconcileDuplicates,
              child: Column(
                children: [
                  for (final group in r.duplicates) rowTile(group.first.description, group.first.date, group.first.delta),
                  if (r.duplicates.isEmpty) EmptyHint('0'),
                ],
              ),
            ),
            if (r.difference != null && !r.balanced) ...[
              const SizedBox(height: Space.sm),
              OutlinedButton(onPressed: () => _adjust(r.difference!), child: Text(l.reconcileAdjust(moneyLabel(context, r.difference!)))),
            ],
          ],
        ],
      ),
    );
  }
}
