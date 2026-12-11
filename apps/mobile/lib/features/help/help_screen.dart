import 'package:material_ui/material_ui.dart';

import '../../design/spacing.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../design/widgets.dart';

/// Answers to common questions (PRD §21). Works offline.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const appVersion = '1.0.0';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = [
      (l.helpQ1, l.helpA1),
      (l.helpQ2, l.helpA2),
      (l.helpQ3, l.helpA3),
      (l.helpQ4, l.helpA4),
      (l.helpQ5, l.helpA5),
      (l.helpQ6, l.helpA6),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.helpTitle)),
      body: ReadableWidth(
        child: ListView(
          padding: const EdgeInsets.all(Space.lg),
          children: [
            for (final (q, a) in items)
              Card(
                child: ExpansionTile(
                  title: Text(q),
                  childrenPadding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text(a)],
                ),
              ),
            const SizedBox(height: Space.md),
            Center(child: Text(l.helpVersion(appVersion), style: Theme.of(context).textTheme.bodySmall)),
          ],
        ),
      ),
    );
  }
}
