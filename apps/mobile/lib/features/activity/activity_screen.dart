import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../design/formats.dart';
import '../../design/spacing.dart';
import '../../design/widgets.dart';
import '../../l10n/gen/app_localizations.dart';

/// Activity log (PRD screen 39): what changed, when, old and new values.
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final items = ref.watch(activityProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(l.activityTitle)),
      body: items == null
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
              ? Center(child: EmptyHint(l.activityEmpty))
              : ListView.separated(
                  padding: const EdgeInsets.all(Space.lg),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (context, i) {
                    final e = items[i];
                    return ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: Text('${e.action} · ${e.entity}'),
                      subtitle: Text(formatDateTime(context, e.at)),
                      children: [
                        if (e.before != null)
                          _Json(label: l.activityBefore, json: e.before!, style: theme.textTheme.bodySmall),
                        if (e.after != null)
                          _Json(label: l.activityAfter, json: e.after!, style: theme.textTheme.bodySmall),
                      ],
                    );
                  },
                ),
    );
  }
}

class _Json extends StatelessWidget {
  const _Json({required this.label, required this.json, this.style});
  final String label;
  final String json;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: Padding(
          padding: const EdgeInsets.only(bottom: Space.sm),
          child: Text('$label: $json', style: style, textDirection: TextDirection.ltr),
        ),
      );
}
