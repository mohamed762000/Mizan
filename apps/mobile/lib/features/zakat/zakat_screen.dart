import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan_core/mizan_core.dart';

import '../../app/planning_providers.dart';
import '../../app/providers.dart';
import '../../app/router.dart';
import '../../data/models.dart';
import '../../data/repositories/planning_repository.dart';
import '../../design/money_text.dart';
import '../../design/spacing.dart';
import '../../design/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../transactions/transaction_editor_screen.dart';
import '../transactions/tx_ui.dart';

/// Zakat on money (PRD §12), following the published fatwas of Egypt's
/// Dar al-Ifta (D13). The rules live in mizan_core (zakat.dart) with their
/// sources; this screen only collects amounts and shows the result.
class ZakatScreen extends ConsumerStatefulWidget {
  const ZakatScreen({super.key});

  @override
  ConsumerState<ZakatScreen> createState() => _ZakatScreenState();
}

class _ZakatScreenState extends ConsumerState<ZakatScreen> {
  final _price = TextEditingController();
  final _cash = TextEditingController();
  final _certificates = TextEditingController();
  final _gold = TextEditingController();
  final _shares = TextEditingController();
  final _debts = TextEditingController();
  bool _year = false;
  bool _cashFilled = false;
  bool _debtsFilled = false;

  @override
  void dispose() {
    for (final c in [_price, _cash, _certificates, _gold, _shares, _debts]) {
      c.dispose();
    }
    super.dispose();
  }

  Money? _parse(TextEditingController c, Currency currency) {
    final t = c.text.trim();
    if (t.isEmpty) return null;
    try {
      final m = Money.parse(t, currency);
      return m.minor < 0 ? null : m;
    } on Object {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final base = ref.watch(settingsProvider.select((s) => s.baseCurrency));
    final hidden = ref.watch(settingsProvider.select((s) => s.hideBalances));
    final accounts = ref.watch(accountsProvider).value;
    final balances = ref.watch(balancesProvider);
    final debts = ref.watch(debtsProvider).value;
    final txs = ref.watch(txListProvider).value ?? const <Tx>[];
    final paid = txs.where((t) => t.origin == 'zakat').toList();

    // Prefill once from the person's own records; they can edit everything.
    if (accounts != null && !_cashFilled) {
      var sum = Money.zero(base);
      for (final a in accounts) {
        if (a.type == AccountType.card || a.currency != base) continue;
        sum += balances[a.id] ?? a.openingBalance;
      }
      _cash.text = sum.minor > 0 ? sum.toFixedString() : '';
      _cashFilled = true;
    }
    final otherCurrencies = accounts?.any(
          (a) => a.type != AccountType.card && a.currency != base,
        ) ??
        false;
    if (debts != null && !_debtsFilled) {
      var sum = Money.zero(base);
      for (final d in debts) {
        if (d.closed || d.direction != DebtDirection.payable) continue;
        if (d.total.currency != base) continue;
        sum += d.remaining;
      }
      _debts.text = sum.minor > 0 ? sum.toFixedString() : '';
      _debtsFilled = true;
    }

    final price = _parse(_price, base);
    ZakatResult? result;
    if (price != null && price.minor > 0) {
      result = calculateZakat(ZakatInput(
        cashAndBank: _parse(_cash, base) ?? Money.zero(base),
        certificatesAndDeposits: _parse(_certificates, base),
        savingsGold: _parse(_gold, base),
        tradingShares: _parse(_shares, base),
        debtsOwed: _parse(_debts, base),
        goldPricePerGram21: price,
        yearCompleted: _year,
      ));
    }

    final categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];
    final charity =
        categories.where((c) => c.systemKey == 'charity').firstOrNull;

    Widget field(
      String key,
      TextEditingController c,
      String label, {
      String? hint,
    }) =>
        Padding(
          padding: const EdgeInsets.only(bottom: Space.md),
          child: TextField(
            key: ValueKey(key),
            controller: c,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: label,
              helperText: hint,
              helperMaxLines: 3,
              suffixText: base.code,
            ),
            onChanged: (_) => setState(() {}),
          ),
        );

    final sources = <(String, String)>[
      (l.zakatSrcNisab, DarAlIftaZakat.sources['nisab']!),
      (l.zakatSrcRate, DarAlIftaZakat.sources['rate']!),
      (l.zakatSrcDebts, DarAlIftaZakat.sources['debts']!),
      (l.zakatSrcJewelry, DarAlIftaZakat.sources['jewelry']!),
      (l.zakatSrcSalary, DarAlIftaZakat.sources['salary']!),
      (l.zakatSrcDeposits, DarAlIftaZakat.sources['deposits']!),
      (l.zakatSrcShares, DarAlIftaZakat.sources['shares']!),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l.zakatTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 96),
        children: [
          Card(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline_rounded),
                  const SizedBox(width: Space.sm),
                  Expanded(child: Text(l.zakatPending)),
                ],
              ),
            ),
          ),
          const SizedBox(height: Space.md),
          SectionCard(
            icon: Icons.calculate_rounded,
            title: l.zakatCalcTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                field('zakat-price', _price, l.zakatGoldPrice,
                    hint: l.zakatGoldPriceHint),
                field('zakat-cash', _cash, l.zakatCash,
                    hint: l.zakatCashHint),
                if (otherCurrencies) EmptyHint(l.zakatOtherCurrencies),
                field('zakat-certificates', _certificates,
                    l.zakatCertificates),
                field('zakat-gold', _gold, l.zakatSavingsGold,
                    hint: l.zakatSavingsGoldHint),
                field('zakat-shares', _shares, l.zakatShares,
                    hint: l.zakatSharesHint),
                field('zakat-debts', _debts, l.zakatDebts,
                    hint: l.zakatDebtsHint),
                CheckboxListTile(
                  key: const ValueKey('zakat-year'),
                  contentPadding: EdgeInsets.zero,
                  value: _year,
                  title: Text(l.zakatYear),
                  onChanged: (v) => setState(() => _year = v ?? false),
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.md),
          if (result == null)
            EmptyHint(l.zakatEnterPrice)
          else
            _ResultCard(result: result, hidden: hidden),
          if (result != null && result.status == ZakatStatus.due) ...[
            const SizedBox(height: Space.md),
            FilledButton.icon(
              key: const ValueKey('zakat-pay-due'),
              icon: const Icon(Icons.volunteer_activism_rounded),
              label: Text(l.zakatPayDue),
              onPressed: () => context.push(
                Routes.newTx(TxKind.expense),
                extra: TxPrefill(
                  amount: result!.due.toFixedString(),
                  currencyCode: base.code,
                  categoryId: charity?.id,
                  description: l.zakatTitle,
                  origin: 'zakat',
                ),
              ),
            ),
          ],
          const SizedBox(height: Space.md),
          EmptyHint(l.zakatAskCases),
          const SizedBox(height: Space.md),
          OutlinedButton.icon(
            key: const ValueKey('zakat-record'),
            icon: const Icon(Icons.edit_note_rounded),
            label: Text(l.zakatRecordPaid),
            onPressed: () => context.push(
              Routes.newTx(TxKind.expense),
              extra: TxPrefill(
                categoryId: charity?.id,
                description: l.zakatTitle,
                origin: 'zakat',
              ),
            ),
          ),
          const SizedBox(height: Space.md),
          SectionCard(
            icon: Icons.menu_book_rounded,
            title: l.zakatSources,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (label, url) in sources)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label),
                        SelectableText(
                          url,
                          textDirection: TextDirection.ltr,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Space.md),
          Text(
            l.zakatPaidHistory,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (paid.isEmpty) EmptyHint(l.zakatNone),
          for (final t in paid) TxTile(t),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result, required this.hidden});
  final ZakatResult result;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget row(String label, Money m, {Key? key}) => ListTile(
          key: key,
          contentPadding: EdgeInsets.zero,
          title: Text(label),
          trailing: MoneyText(m, hidden: hidden),
        );
    final message = switch (result.status) {
      ZakatStatus.belowNisab => l.zakatBelowNisab,
      ZakatStatus.yearNotComplete => l.zakatYearNotComplete,
      ZakatStatus.due => null,
    };
    return Card(
      key: const ValueKey('zakat-result'),
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            row(l.zakatNisab, result.nisab),
            row(l.zakatTotal, result.assets),
            row(l.zakatBase, result.base),
            const Divider(),
            row(l.zakatDue, result.due, key: const ValueKey('zakat-due')),
            if (message != null)
              Text(message, key: const ValueKey('zakat-message')),
          ],
        ),
      ),
    );
  }
}
