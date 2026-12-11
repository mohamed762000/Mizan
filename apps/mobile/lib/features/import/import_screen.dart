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
import '../common/errors.dart';
import 'statement_loader.dart';

/// Import wizard (PRD §14): file → columns → preview → confirm.
class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key});

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  Account? _account;
  ParsedStatement? _statement;
  final Set<int> _duplicates = {};
  final Set<int> _excluded = {};
  final Map<int, String?> _categories = {};
  bool _skipDuplicates = true;
  bool _saving = false;

  Future<void> _onParsed(Account account, ParsedStatement statement) async {
    final categories = ref.read(categoriesProvider).value ?? const <Category>[];
    final dupes = <int>{};
    if (statement.rows.isNotEmpty) {
      final dates = statement.rows.map((r) => r.date).toList()..sort();
      final ledger = await ref.read(servicesProvider).reports.ledgerLines(account.id, account.currency, dates.first, dates.last);
      final pool = [...ledger];
      for (final row in statement.rows) {
        final hit = pool.where((l) => l.date == row.date && l.delta.minor == row.amount.minor).firstOrNull;
        if (hit != null) {
          dupes.add(row.index);
          pool.remove(hit);
        }
      }
    }
    if (!mounted) return;
    setState(() {
      _account = account;
      _statement = statement;
      _duplicates
        ..clear()
        ..addAll(dupes);
      _excluded.clear();
      _categories
        ..clear()
        ..addAll({for (final r in statement.rows) r.index: suggestCategory(r, categories)});
    });
  }

  List<StatementRow> get _selected => [
        for (final r in _statement?.rows ?? const <StatementRow>[])
          if (!_excluded.contains(r.index) && !(_skipDuplicates && _duplicates.contains(r.index))) r,
      ];

  Future<void> _import() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      final n = await saveStatementRows(ref, _account!, _selected, _categories);
      messenger.showSnackBar(SnackBar(content: Text(l.importDone(n))));
      navigator.maybePop();
    } catch (e) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text(errorText(e, l))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final categories = (ref.watch(categoriesProvider).value ?? const <Category>[]).where((c) => !c.archived).toList();
    final s = _statement;
    final selected = _selected;
    return Scaffold(
      appBar: AppBar(title: Text(l.importTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 120),
        children: [
          StatementLoader(onParsed: _onParsed),
          if (s != null) ...[
            const SizedBox(height: Space.md),
            Text(l.importPreview, style: Theme.of(context).textTheme.titleMedium),
            Text(l.importRows(s.rows.length)),
            if (s.errors.isNotEmpty) Text(l.importErrors(s.errors.length), style: TextStyle(color: Theme.of(context).colorScheme.error)),
            if (_duplicates.isNotEmpty)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.importSkipDuplicates),
                value: _skipDuplicates,
                onChanged: (v) => setState(() => _skipDuplicates = v),
              ),
            for (final r in s.rows)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(Space.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: !_excluded.contains(r.index) && !(_skipDuplicates && _duplicates.contains(r.index)),
                            onChanged: (_skipDuplicates && _duplicates.contains(r.index))
                                ? null
                                : (v) => setState(() => v == true ? _excluded.remove(r.index) : _excluded.add(r.index)),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r.description.isEmpty ? '—' : r.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                                Text(formatDate(context, r.date), style: Theme.of(context).textTheme.bodySmall),
                                if (_duplicates.contains(r.index))
                                  Text(l.importDuplicate, style: TextStyle(color: Theme.of(context).colorScheme.tertiary)),
                              ],
                            ),
                          ),
                          MoneyText(r.amount),
                        ],
                      ),
                      DropdownButton<String?>(
                        isExpanded: true,
                        value: _categories[r.index],
                        items: [
                          for (final c in categories.where((c) => (c.kind == CategoryKind.income) == r.amount.isPositive))
                            DropdownMenuItem(value: c.id, child: Text(c.name(lang))),
                        ],
                        onChanged: (v) => setState(() => _categories[r.index] = v),
                      ),
                    ],
                  ),
                ),
              ),
            if (s.rows.isEmpty) EmptyHint(l.reportEmpty),
          ],
        ],
      ),
      bottomNavigationBar: s == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(Space.md),
                child: FilledButton(
                  key: const ValueKey('import-confirm'),
                  onPressed: selected.isEmpty || _saving ? null : _import,
                  child: Text(l.importConfirm(selected.length)),
                ),
              ),
            ),
    );
  }
}
