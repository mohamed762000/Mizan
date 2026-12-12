import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/models.dart';
import '../../design/spacing.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/errors.dart';
import '../transactions/tx_ui.dart';

/// Categories and sub-categories (PRD screen 18).
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  CategoryKind _kind = CategoryKind.expense;
  bool _showArchived = false;

  Future<void> _edit({Category? category}) async {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final name = TextEditingController(text: category?.name(lang));
    String? parent;
    final parents = (ref.read(categoriesProvider).value ?? const <Category>[])
        .where((c) => c.kind == _kind && c.parentId == null && !c.archived)
        .toList();
    final result = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setState) => AlertDialog(
          title: Text(category == null ? l.categoryAdd : l.categoryRename),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const ValueKey('category-name'),
                controller: name,
                autofocus: true,
                decoration: InputDecoration(labelText: l.categoryName),
              ),
              if (category == null) ...[
                const SizedBox(height: Space.sm),
                DropdownButtonFormField<String?>(
                  initialValue: parent,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l.categoryParent),
                  items: [
                    DropdownMenuItem(value: null, child: Text(l.categoryNone)),
                    for (final p in parents) DropdownMenuItem(value: p.id, child: Text(p.name(lang))),
                  ],
                  onChanged: (v) => setState(() => parent = v),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.commonCancel)),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.commonSave)),
          ],
        ),
      ),
    );
    if (result == true && name.text.trim().isNotEmpty) {
      final repo = ref.read(servicesProvider).categories;
      if (category == null) {
        await repo.create(kind: _kind, name: name.text, parentId: parent);
      } else {
        await repo.rename(category.id, name.text);
      }
    }
    // No dispose(): the closing animation still draws the field after the
    // await returns; the controller is freed with the form.
  }

  Future<void> _delete(Category c) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(servicesProvider).categories.delete(c.id);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorText(e, l))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final all = ref.watch(categoriesProvider).value ?? const <Category>[];
    final items = orderedCategories([
      for (final c in all)
        if (c.kind == _kind && (_showArchived || !c.archived)) c,
    ]);
    final repo = ref.read(servicesProvider).categories;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.categoriesTitle),
        actions: [
          IconButton(
            key: const ValueKey('category-add'),
            tooltip: l.categoryAdd,
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () => _edit(),
          ),
          IconButton(
            tooltip: l.commonShowArchived,
            icon: Icon(_showArchived ? Icons.inventory_2_rounded : Icons.inventory_2_outlined),
            onPressed: () => setState(() => _showArchived = !_showArchived),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(Space.lg),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<CategoryKind>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: CategoryKind.expense, label: Text(l.txKindExpense)),
                ButtonSegment(value: CategoryKind.income, label: Text(l.txKindIncome)),
              ],
              selected: {_kind},
              onSelectionChanged: (s) => setState(() => _kind = s.single),
            ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                for (final c in items)
                  ListTile(
                    contentPadding: EdgeInsetsDirectional.only(start: c.parentId == null ? Space.lg : Space.xxl, end: Space.sm),
                    leading: Icon(categoryIcon(c.icon)),
                    title: Text(c.name(lang)),
                    subtitle: c.archived ? Text(l.commonArchived) : null,
                    trailing: PopupMenuButton<String>(
                      onSelected: (v) => switch (v) {
                        'rename' => _edit(category: c),
                        'archive' => repo.setArchived(c.id, !c.archived),
                        _ => _delete(c),
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(value: 'rename', child: Text(l.categoryRename)),
                        PopupMenuItem(value: 'archive', child: Text(c.archived ? l.categoryUnarchive : l.categoryArchive)),
                        if (c.systemKey == null) PopupMenuItem(value: 'delete', child: Text(l.commonDelete)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
