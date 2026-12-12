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

class _Line {
  _Line({this.id});
  String? id;
  final amount = TextEditingController();
  final accountAmount = TextEditingController();

  void dispose() {
    amount.dispose();
    accountAmount.dispose();
  }
}

/// Values suggested by quick entry, a bank message or a receipt (PRD §15).
/// The user always reviews them before anything is saved.
class TxPrefill {
  const TxPrefill({this.amount, this.currencyCode, this.date, this.categoryId, this.accountId, this.description, this.origin});
  final String? amount;
  final String? currencyCode;
  final DateTime? date;
  final String? categoryId;
  final String? accountId;
  final String? description;
  final String? origin;
}

/// Add or edit an expense, income or transfer (PRD screens 10–12, 14).
class TransactionEditorScreen extends ConsumerStatefulWidget {
  const TransactionEditorScreen({super.key, this.kind = TxKind.expense, this.editId, this.prefill});

  final TxKind kind;
  final String? editId;
  final TxPrefill? prefill;

  @override
  ConsumerState<TransactionEditorScreen> createState() => _TransactionEditorScreenState();
}

class _TransactionEditorScreenState extends ConsumerState<TransactionEditorScreen> {
  final _form = GlobalKey<FormState>();
  late TxKind _kind = widget.kind;
  Currency? _currency;
  final _amount = TextEditingController();
  final _rate = TextEditingController();
  final _description = TextEditingController();
  final _note = TextEditingController();
  final _tip = TextEditingController();
  DateTime _date = DateTime.now();
  Necessity? _necessity;
  bool _multiAccount = false;
  bool _multiCategory = false;
  final List<_Line> _accounts = [_Line()];
  final List<_Line> _categories = [_Line()];
  String? _toAccountId;
  final _received = TextEditingController();
  bool _loading = false;
  bool _saving = false;
  String? _rateSource;
  String? _parentId;
  String? _origin;

  bool get _editing => widget.editId != null;

  @override
  void initState() {
    super.initState();
    if (_editing) {
      _loading = true;
      _load();
    } else if (widget.prefill case final p?) {
      _amount.text = p.amount ?? '';
      _description.text = p.description ?? '';
      if (p.date != null) _date = p.date!;
      _origin = p.origin;
      if (p.accountId != null) _accounts.first.id = p.accountId;
      if (p.categoryId != null) _categories.first.id = p.categoryId;
      if (p.currencyCode != null) {
        try {
          _currency = Currencies.byCode(p.currencyCode!);
        } catch (_) {}
      }
    }
  }

  Future<void> _load() async {
    final tx = await ref.read(servicesProvider).transactions.byId(widget.editId!);
    if (!mounted || tx == null) return;
    setState(() {
      _kind = tx.kind;
      _currency = tx.amount.currency;
      _amount.text = tx.amount.abs().toFixedString();
      _rate.text = tx.rate ?? '';
      _rateSource = tx.rateSource;
      _description.text = tx.description ?? '';
      _note.text = tx.note ?? '';
      _date = tx.occurredAt.toLocal();
      _necessity = tx.necessity;
      _parentId = tx.parentId;
      _origin = tx.origin;
      final legs = tx.kind == TxKind.transfer ? tx.legs.take(1).toList() : tx.legs;
      _accounts
        ..clear()
        ..addAll([
          for (final leg in legs)
            _Line(id: leg.accountId)
              ..amount.text = leg.share.toFixedString()
              ..accountAmount.text = leg.delta.currency == leg.share.currency ? '' : leg.delta.abs().toFixedString(),
        ]);
      _multiAccount = _accounts.length > 1;
      if (tx.kind == TxKind.transfer && tx.legs.length == 2) {
        final to = tx.legs[1];
        _toAccountId = to.accountId;
        if (to.delta.currency != to.share.currency) _received.text = to.delta.abs().toFixedString();
      }
      _categories
        ..clear()
        ..addAll([for (final s in tx.splits) _Line(id: s.categoryId)..amount.text = s.amount.toFixedString()]);
      if (_categories.isEmpty) _categories.add(_Line());
      _multiCategory = _categories.length > 1;
      _loading = false;
    });
  }

  @override
  void dispose() {
    for (final c in [_amount, _rate, _description, _note, _tip, _received]) {
      c.dispose();
    }
    for (final line in [..._accounts, ..._categories]) {
      line.dispose();
    }
    super.dispose();
  }

  Account? _account(List<Account> all, String? id) => all.where((a) => a.id == id).firstOrNull;

  Future<void> _prefillRate(Currency currency) async {
    final base = ref.read(settingsProvider).baseCurrency;
    if (currency == base) return;
    final rate = await ref.read(servicesProvider).rates.latest(currency, base);
    if (!mounted || rate == null || _rate.text.isNotEmpty) return;
    setState(() {
      _rate.text = rate.rate.toString();
      _rateSource = rate.source;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked == null || !mounted) return;
    setState(() => _date = DateTime(picked.year, picked.month, picked.day, _date.hour, _date.minute));
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_date));
    if (picked == null || !mounted) return;
    setState(() => _date = DateTime(_date.year, _date.month, _date.day, picked.hour, picked.minute));
  }

  Future<void> _save(List<Account> accounts) async {
    final l = AppLocalizations.of(context);
    if (!_form.currentState!.validate()) return;
    final settings = ref.read(settingsProvider);
    final base = settings.baseCurrency;
    final currency = _currency ?? base;
    final messenger = ScaffoldMessenger.of(context);

    try {
      final amount = Money.parse(_amount.text, currency);
      ExchangeRate? rate;
      if (currency != base) {
        final value = Decimal.tryParse(_rate.text.trim());
        if (value == null || value <= Decimal.zero) throw const LedgerException(LedgerError.missingRate);
        rate = ExchangeRate(from: currency, to: base, rate: value, source: _rateSource ?? 'manual', asOf: DateTime.now());
      }

      Money? inAccount(_Line line, Money share) {
        final account = _account(accounts, line.id);
        if (account == null || account.currency == currency) return null;
        final typed = tryParseMoney(line.accountAmount.text, account.currency);
        if (typed != null) return typed;
        // Convert with the base rate when the account is in the base currency.
        if (rate != null && account.currency == base) return rate.convert(share);
        throw const LedgerException(LedgerError.missingRate);
      }

      final legs = <({String accountId, Money share, Money? accountAmount})>[];
      if (_kind == TxKind.transfer) {
        final from = _accounts.first;
        final to = _account(accounts, _toAccountId);
        if (from.id == null || to == null) throw const LedgerException(LedgerError.noAccount);
        legs.add((accountId: from.id!, share: amount, accountAmount: null));
        Money? received;
        if (to.currency != currency) {
          received = tryParseMoney(_received.text, to.currency);
          if (received == null) throw const LedgerException(LedgerError.missingRate);
        }
        legs.add((accountId: to.id, share: amount, accountAmount: received));
      } else if (_multiAccount) {
        for (final line in _accounts) {
          if (line.id == null) throw const LedgerException(LedgerError.noAccount);
          final share = tryParseMoney(line.amount.text, currency);
          if (share == null) throw const LedgerException(LedgerError.allocationMismatch);
          legs.add((accountId: line.id!, share: share, accountAmount: inAccount(line, share)));
        }
      } else {
        final line = _accounts.first;
        if (line.id == null) throw const LedgerException(LedgerError.noAccount);
        legs.add((accountId: line.id!, share: amount, accountAmount: inAccount(line, amount)));
      }

      final splits = <({String categoryId, Money amount})>[];
      if (_kind != TxKind.transfer && _kind != TxKind.refund) {
        if (_multiCategory) {
          for (final line in _categories) {
            final part = tryParseMoney(line.amount.text, currency);
            if (line.id == null || part == null) throw const LedgerException(LedgerError.splitMismatch);
            splits.add((categoryId: line.id!, amount: part));
          }
        } else {
          final id = _categories.first.id;
          if (id == null) throw const LedgerException(LedgerError.splitRequired);
          splits.add((categoryId: id, amount: amount));
        }
      }

      final input = TxInput(
        id: widget.editId,
        kind: _kind,
        amount: amount,
        occurredAt: _date,
        legs: legs,
        splits: splits,
        description: _description.text,
        note: _note.text,
        necessity: _kind == TxKind.expense ? _necessity : null,
        rate: rate,
        parentId: _parentId,
        origin: _origin,
      );
      setState(() => _saving = true);
      final repo = ref.read(servicesProvider).transactions;
      final tip = _kind == TxKind.expense && !_editing ? tryParseMoney(_tip.text, currency) : null;
      if (tip != null) {
        await repo.saveExpenseWithTip(input, tip, baseCurrency: base);
      } else {
        await repo.save(input, baseCurrency: base);
      }
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(l.txSaved)));
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(errorText(e, l))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final base = ref.watch(settingsProvider.select((s) => s.baseCurrency));
    final allAccounts = ref.watch(allAccountsProvider).value ?? const <Account>[];
    final active = allAccounts.where((a) => !a.archived || _accounts.any((x) => x.id == a.id) || a.id == _toAccountId).toList();
    final categories = ref.watch(categoriesProvider).value ?? const <Category>[];
    final wantedKind = _kind == TxKind.income ? CategoryKind.income : CategoryKind.expense;
    final pickable = orderedCategories([
      for (final c in categories)
        if (c.kind == wantedKind && (!c.archived || _categories.any((x) => x.id == c.id))) c,
    ]);

    if (!_editing && _accounts.first.id == null && active.isNotEmpty) {
      _accounts.first.id = active.first.id;
      _currency ??= active.first.currency;
      if (_kind == TxKind.transfer && active.length > 1) _toAccountId = active[1].id;
    }
    final currency = _currency ?? base;
    final title = _editing
        ? l.txEdit
        : switch (_kind) {
            TxKind.income => l.txNewIncome,
            TxKind.transfer => l.txNewTransfer,
            _ => l.txNewExpense,
          };

    if (_loading) return Scaffold(appBar: AppBar(title: Text(title)), body: const Center(child: CircularProgressIndicator()));
    if (active.isEmpty) {
      return Scaffold(appBar: AppBar(title: Text(title)), body: Center(child: EmptyHint(l.txNoAccounts)));
    }

    Money? parsedTotal() => tryParseMoney(_amount.text, currency);
    String remaining(List<_Line> lines) {
      final total = parsedTotal();
      if (total == null) return '';
      var sum = Money.zero(currency);
      for (final line in lines) {
        sum += tryParseMoney(line.amount.text, currency) ?? Money.zero(currency);
      }
      return l.txRemaining(formatMoney(total - sum, arabic: lang == 'ar'));
    }

    Widget accountPicker(_Line line, {String? label}) {
      final account = _account(allAccounts, line.id);
      return Column(
        children: [
          DropdownButtonFormField<String>(
            initialValue: line.id,
            isExpanded: true,
            decoration: InputDecoration(labelText: label ?? l.txAccount),
            items: [for (final a in active) DropdownMenuItem(value: a.id, child: Text('${a.name} · ${a.currency.code}'))],
            onChanged: (id) {
              setState(() => line.id = id);
              final picked = _account(allAccounts, id);
              if (!_multiAccount && !_editing && picked != null && line == _accounts.first) {
                setState(() => _currency = picked.currency);
                _prefillRate(picked.currency);
              }
            },
          ),
          if (account != null && account.currency != currency && _kind != TxKind.transfer) ...[
            const SizedBox(height: Space.sm),
            AmountField(
              controller: line.accountAmount,
              label: l.txAccountAmount(account.currency.code),
              currency: account.currency,
            ),
          ],
        ],
      );
    }

    final toAccount = _account(allAccounts, _toAccountId);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, 120),
          children: [
            ReadableWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!_editing)
                    SegmentedButton<TxKind>(
                      segments: [
                        for (final k in [TxKind.expense, TxKind.income, TxKind.transfer])
                          ButtonSegment(value: k, label: Text(k.label(l)), icon: Icon(k.icon)),
                      ],
                      selected: {_kind},
                      onSelectionChanged: (s) => setState(() {
                        _kind = s.single;
                        for (final line in _categories) {
                          line.id = null;
                        }
                        if (_kind == TxKind.transfer) {
                          _multiAccount = false;
                          _currency = _account(allAccounts, _accounts.first.id)?.currency ?? _currency;
                          _toAccountId ??= active.where((a) => a.id != _accounts.first.id).firstOrNull?.id;
                        }
                      }),
                    ),
                  const SizedBox(height: Space.lg),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: AmountField(
                          key: const ValueKey('tx-amount'),
                          controller: _amount,
                          label: l.txAmount,
                          autofocus: !_editing,
                          onChanged: (_) => setState(() {}),
                          validator: (v) => tryParseMoney(v ?? '', currency)?.isPositive == true ? null : l.errNonPositiveAmount,
                        ),
                      ),
                      const SizedBox(width: Space.sm),
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<Currency>(
                          isExpanded: true,
                          initialValue: currency,
                          decoration: InputDecoration(labelText: l.txCurrency),
                          items: [for (final c in Currencies.all) DropdownMenuItem(value: c, child: Text(c.code))],
                          onChanged: _kind == TxKind.transfer || _editing
                              ? null
                              : (c) {
                                  setState(() {
                                    _currency = c;
                                    _rate.clear();
                                    _rateSource = null;
                                  });
                                  if (c != null) _prefillRate(c);
                                },
                        ),
                      ),
                    ],
                  ),
                  if (currency != base) ...[
                    const SizedBox(height: Space.sm),
                    TextFormField(
                      controller: _rate,
                      textDirection: TextDirection.ltr,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: l.txRate(currency.code, base.code),
                        helperText: l.txRateHint,
                      ),
                      onChanged: (_) => _rateSource = 'manual',
                    ),
                  ],
                  const SizedBox(height: Space.lg),
                  if (_kind == TxKind.transfer) ...[
                    accountPicker(_accounts.first, label: l.txFromAccount),
                    const SizedBox(height: Space.sm),
                    DropdownButtonFormField<String>(
                      initialValue: _toAccountId,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: l.txToAccount),
                      items: [for (final a in active) DropdownMenuItem(value: a.id, child: Text('${a.name} · ${a.currency.code}'))],
                      onChanged: (id) => setState(() => _toAccountId = id),
                    ),
                    if (toAccount != null && toAccount.currency != currency) ...[
                      const SizedBox(height: Space.sm),
                      AmountField(controller: _received, label: l.txReceivedAmount(toAccount.currency.code), currency: toAccount.currency),
                    ],
                  ] else ...[
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l.txSplitAccounts),
                      value: _multiAccount,
                      onChanged: (v) => setState(() {
                        _multiAccount = v;
                        if (v && _accounts.length == 1) _accounts.add(_Line());
                        if (!v) {
                          while (_accounts.length > 1) {
                            _accounts.removeLast().dispose();
                          }
                        }
                      }),
                    ),
                    for (final line in _accounts) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 3, child: accountPicker(line)),
                          if (_multiAccount) ...[
                            const SizedBox(width: Space.sm),
                            Expanded(
                              flex: 2,
                              child: AmountField(controller: line.amount, label: l.txAmount, onChanged: (_) => setState(() {})),
                            ),
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline_rounded),
                              onPressed: _accounts.length <= 2 ? null : () => setState(() => _accounts.remove(line)),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: Space.sm),
                    ],
                    if (_multiAccount)
                      Row(
                        children: [
                          TextButton.icon(
                            onPressed: () => setState(() => _accounts.add(_Line())),
                            icon: const Icon(Icons.add_rounded),
                            label: Text(l.txAddLine),
                          ),
                          const Spacer(),
                          Text(remaining(_accounts), textDirection: TextDirection.ltr),
                        ],
                      ),
                    const SizedBox(height: Space.sm),
                    if (_kind != TxKind.refund) ...[
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l.txSplitCategories),
                        value: _multiCategory,
                        onChanged: (v) => setState(() {
                          _multiCategory = v;
                          if (v && _categories.length == 1) _categories.add(_Line());
                          if (!v) {
                            while (_categories.length > 1) {
                              _categories.removeLast().dispose();
                            }
                          }
                        }),
                      ),
                      for (final line in _categories) ...[
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: DropdownButtonFormField<String>(
                                key: ValueKey('category-${_categories.indexOf(line)}-${_kind.name}'),
                                initialValue: line.id,
                                isExpanded: true,
                                decoration: InputDecoration(labelText: l.txCategory),
                                items: [
                                  for (final c in pickable)
                                    DropdownMenuItem(
                                      value: c.id,
                                      child: Padding(
                                        padding: EdgeInsetsDirectional.only(start: c.parentId == null ? 0 : Space.lg),
                                        child: Row(children: [
                                          Icon(categoryIcon(c.icon), size: 18),
                                          const SizedBox(width: Space.sm),
                                          Flexible(child: Text(c.name(lang), overflow: TextOverflow.ellipsis)),
                                        ]),
                                      ),
                                    ),
                                ],
                                onChanged: (id) => setState(() => line.id = id),
                              ),
                            ),
                            if (_multiCategory) ...[
                              const SizedBox(width: Space.sm),
                              Expanded(
                                flex: 2,
                                child: AmountField(controller: line.amount, label: l.txAmount, onChanged: (_) => setState(() {})),
                              ),
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline_rounded),
                                onPressed: _categories.length <= 2 ? null : () => setState(() => _categories.remove(line)),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: Space.sm),
                      ],
                      if (_multiCategory)
                        Row(
                          children: [
                            TextButton.icon(
                              onPressed: () => setState(() => _categories.add(_Line())),
                              icon: const Icon(Icons.add_rounded),
                              label: Text(l.txAddLine),
                            ),
                            const Spacer(),
                            Text(remaining(_categories), textDirection: TextDirection.ltr),
                          ],
                        ),
                    ],
                  ],
                  const SizedBox(height: Space.md),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickDate,
                          icon: const Icon(Icons.calendar_today_rounded),
                          label: Text(formatDate(context, _date)),
                        ),
                      ),
                      const SizedBox(width: Space.sm),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickTime,
                          icon: const Icon(Icons.schedule_rounded),
                          label: Text(TimeOfDay.fromDateTime(_date).format(context)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Space.md),
                  TextFormField(
                    key: const ValueKey('tx-description'),
                    controller: _description,
                    decoration: InputDecoration(labelText: l.txDescription),
                    maxLength: 120,
                  ),
                  TextFormField(
                    controller: _note,
                    decoration: InputDecoration(labelText: l.txNote),
                    maxLines: 3,
                    minLines: 1,
                  ),
                  if (_kind == TxKind.expense) ...[
                    const SizedBox(height: Space.md),
                    Text(l.txNecessity, style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: Space.xs),
                    SegmentedButton<Necessity?>(
                      emptySelectionAllowed: true,
                      segments: [
                        for (final n in Necessity.values) ButtonSegment(value: n, label: Text(n.label(l))),
                      ],
                      selected: {_necessity},
                      onSelectionChanged: (s) => setState(() => _necessity = s.isEmpty ? null : s.first),
                    ),
                    if (!_editing) ...[
                      const SizedBox(height: Space.md),
                      AmountField(controller: _tip, label: l.txTipAmount, currency: currency),
                    ],
                  ],
                  const SizedBox(height: Space.xl),
                  FilledButton.icon(
                    key: const ValueKey('tx-save'),
                    onPressed: _saving ? null : () => _save(allAccounts),
                    icon: const Icon(Icons.check_rounded),
                    label: Text(l.commonSave),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
