import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan_core/mizan_core.dart';

import '../../app/providers.dart';
import '../../data/export/xlsx.dart';
import '../../data/models.dart';
import '../../design/spacing.dart';
import '../../design/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/file_limits.dart';

/// Reads an XLSX or CSV file into a table. Nothing leaves the device.
Future<List<List<String>>?> pickTable() async {
  final picked = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: const ['xlsx', 'csv', 'txt']);
  final file = picked.firstOrNull;
  if (file == null) return null;
  final bytes = await FileLimits.read(file.xFile, file.name,
      extensions: FileLimits.statementExtensions, maxBytes: FileLimits.statementBytes);
  final isXlsx = file.name.toLowerCase().endsWith('.xlsx');
  if (isXlsx ? !FileLimits.looksLikeXlsx(bytes) : !FileLimits.looksLikeText(bytes)) {
    throw const FileRejected(FileProblem.type);
  }
  final table = isXlsx ? Xlsx.decode(bytes) : Csv.decode(utf8.decode(bytes, allowMalformed: true));
  return table.where((r) => r.any((c) => c.trim().isNotEmpty)).toList();
}

/// File + column mapping + account picker shared by import and
/// reconciliation. Calls [onParsed] whenever the result changes.
class StatementLoader extends ConsumerStatefulWidget {
  const StatementLoader({super.key, required this.onParsed});

  final void Function(Account account, ParsedStatement statement) onParsed;

  @override
  ConsumerState<StatementLoader> createState() => _StatementLoaderState();
}

class _StatementLoaderState extends ConsumerState<StatementLoader> {
  List<List<String>>? _table;
  ColumnMap _map = const ColumnMap();
  bool _dayFirst = true;
  String? _accountId;
  bool _failed = false;
  FileRejected? _rejected;

  Future<void> _pick() async {
    try {
      final table = await pickTable();
      if (table == null || !mounted) return;
      if (table.isEmpty) return setState(() => _failed = true);
      setState(() {
        _failed = false;
        _rejected = null;
        _table = table;
        _map = ColumnMap.guess(table.first);
      });
      _emit();
    } on FileRejected catch (e) {
      if (mounted) setState(() => _rejected = e);
    } catch (e) {
      debugPrint('MIZAN import read: $e');
      if (mounted) setState(() => _failed = true);
    }
  }

  void _emit() {
    final table = _table;
    final accounts = ref.read(accountsProvider).value ?? const <Account>[];
    final account = accounts.where((a) => a.id == _accountId).firstOrNull;
    if (table == null || account == null || !_map.isUsable) return;
    widget.onParsed(account, readStatement(table, _map, account.currency, dayFirst: _dayFirst));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final accounts = ref.watch(accountsProvider).value ?? const <Account>[];
    final header = _table?.first ?? const <String>[];
    Widget column(String label, int? value, void Function(int?) set) => DropdownButtonFormField<int?>(
          initialValue: value,
          isExpanded: true,
          decoration: InputDecoration(labelText: label),
          items: [
            DropdownMenuItem<int?>(value: null, child: Text(l.importColNone)),
            for (var i = 0; i < header.length; i++)
              DropdownMenuItem<int?>(value: i, child: Text(header[i].isEmpty ? '#${i + 1}' : header[i], overflow: TextOverflow.ellipsis)),
          ],
          onChanged: (v) {
            setState(() => set(v));
            _emit();
          },
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String>(
          initialValue: _accountId,
          isExpanded: true,
          decoration: InputDecoration(labelText: l.importAccount),
          items: [for (final a in accounts) DropdownMenuItem(value: a.id, child: Text('${a.name} (${a.currency.code})'))],
          onChanged: (v) {
            setState(() => _accountId = v);
            _emit();
          },
        ),
        const SizedBox(height: Space.sm),
        OutlinedButton.icon(
          key: const ValueKey('import-pick'),
          onPressed: _pick,
          icon: const Icon(Icons.upload_file_rounded),
          label: Text(l.importPick),
        ),
        EmptyHint(l.importXlsHint),
        if (_rejected != null)
          Text(fileRejectedText(l, _rejected!), style: TextStyle(color: Theme.of(context).colorScheme.error))
        else if (_failed)
          Text(l.importBadFile, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        if (_table != null) ...[
          const SizedBox(height: Space.md),
          Text(l.importStepColumns, style: Theme.of(context).textTheme.titleSmall),
          column(l.importColDate, _map.date, (v) => _map = ColumnMap(date: v, description: _map.description, amount: _map.amount, debit: _map.debit, credit: _map.credit, category: _map.category)),
          column(l.importColDescription, _map.description, (v) => _map = ColumnMap(date: _map.date, description: v, amount: _map.amount, debit: _map.debit, credit: _map.credit, category: _map.category)),
          column(l.importColAmount, _map.amount, (v) => _map = ColumnMap(date: _map.date, description: _map.description, amount: v, debit: _map.debit, credit: _map.credit, category: _map.category)),
          column(l.importColDebit, _map.debit, (v) => _map = ColumnMap(date: _map.date, description: _map.description, amount: _map.amount, debit: v, credit: _map.credit, category: _map.category)),
          column(l.importColCredit, _map.credit, (v) => _map = ColumnMap(date: _map.date, description: _map.description, amount: _map.amount, debit: _map.debit, credit: v, category: _map.category)),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.importDayFirst),
            value: _dayFirst,
            onChanged: (v) {
              setState(() => _dayFirst = v);
              _emit();
            },
          ),
          if (!_map.isUsable) Text(l.importNeedColumns, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ],
      ],
    );
  }
}

/// Suggested category for a statement line, from its description.
String? suggestCategory(StatementRow row, List<Category> categories) {
  final income = row.amount.isPositive;
  final key = parseNaturalEntry('${row.description} 1', now: DateTime.now()).categoryKey;
  Category? byKey(String? k) => k == null ? null : categories.where((c) => c.systemKey == k && !c.archived).firstOrNull;
  final hit = byKey(key);
  if (hit != null && (hit.kind == CategoryKind.income) == income) return hit.id;
  return byKey(income ? 'other_income' : 'other_expense')?.id;
}

/// Saves statement rows as transactions in [account] (origin "import").
Future<int> saveStatementRows(WidgetRef ref, Account account, List<StatementRow> rows, Map<int, String?> categories) async {
  final services = ref.read(servicesProvider);
  final base = ref.read(settingsProvider).baseCurrency;
  final rate = account.currency == base ? null : await services.rates.latest(account.currency, base);
  var saved = 0;
  await services.db.transaction(() async {
    for (final row in rows) {
      final amount = row.amount.abs();
      final category = categories[row.index];
      await services.transactions.saveInTransaction(
        TxInput(
          kind: row.amount.isNegative ? TxKind.expense : TxKind.income,
          amount: amount,
          occurredAt: DateTime(row.date.year, row.date.month, row.date.day, 12),
          legs: [(accountId: account.id, share: amount, accountAmount: null)],
          splits: [if (category != null) (categoryId: category, amount: amount)],
          description: row.description.isEmpty ? null : row.description,
          rate: rate,
          origin: 'import',
        ),
        baseCurrency: base,
      );
      saved++;
    }
  });
  return saved;
}
