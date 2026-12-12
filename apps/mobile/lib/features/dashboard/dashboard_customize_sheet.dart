import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/models.dart';
import '../../data/repositories/dashboard_repository.dart';
import '../../design/spacing.dart';
import '../../l10n/gen/app_localizations.dart';
import 'dashboard_screen.dart';

/// Show/hide and drag-to-reorder dashboard cards, saved immediately.
Future<void> showDashboardCustomizeSheet(BuildContext context, List<DashboardCardPref> prefs) {
  return showModalBottomSheet<void>(
    useRootNavigator: true,
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _CustomizeSheet(initial: prefs),
  );
}

class _CustomizeSheet extends ConsumerStatefulWidget {
  const _CustomizeSheet({required this.initial});

  final List<DashboardCardPref> initial;

  @override
  ConsumerState<_CustomizeSheet> createState() => _CustomizeSheetState();
}

class _CustomizeSheetState extends ConsumerState<_CustomizeSheet> {
  late List<DashboardCardPref> _prefs = [...widget.initial];

  void _save() => ref.read(servicesProvider).dashboard.save(_prefs);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.8,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.dashboardCustomize, style: theme.textTheme.titleLarge),
                  const SizedBox(height: Space.xs),
                  Text(l.dashboardEditHint, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
            const SizedBox(height: Space.md),
            Expanded(
              child: ReorderableListView.builder(
                itemCount: _prefs.length,
                onReorderItem: (from, to) {
                  setState(() => _prefs.insert(to, _prefs.removeAt(from)));
                  _save();
                },
                itemBuilder: (context, i) {
                  final pref = _prefs[i];
                  final (icon, title, _) = cardInfo(pref.card, l);
                  return SwitchListTile(
                    key: ValueKey(pref.card),
                    secondary: Icon(icon),
                    title: Text(title),
                    value: pref.visible,
                    onChanged: (v) {
                      setState(() => _prefs[i] = pref.copyWith(visible: v));
                      _save();
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: OutlinedButton.icon(
                icon: const Icon(Icons.restart_alt_rounded),
                label: Text(l.dashboardRestoreDefaults),
                onPressed: () async {
                  await ref.read(servicesProvider).dashboard.reset();
                  setState(() => _prefs = [...DashboardRepository.defaults]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
