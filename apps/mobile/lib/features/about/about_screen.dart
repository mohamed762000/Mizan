import 'package:material_ui/material_ui.dart';

import '../../design/mizan_logo.dart';
import '../../design/spacing.dart';
import '../../design/widgets.dart';
import '../../l10n/gen/app_localizations.dart';

/// App version shown on the About page. Keep in sync with pubspec.yaml.
const appVersion = '0.1.0';

/// Developer name (PRD "Developer Information"). Shown only on this page,
/// identically in Arabic and English.
const developerName = 'Mohamd Abdelhamed';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.moreAbout)),
      body: ReadableWidth(
        child: ListView(
          padding: const EdgeInsets.all(Space.xl),
          children: [
            const Center(child: MizanLogo(size: 88)),
            const SizedBox(height: Space.lg),
            Text(l.appName, textAlign: TextAlign.center, style: theme.textTheme.headlineSmall),
            const SizedBox(height: Space.xs),
            Text(l.appTagline, textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
            const SizedBox(height: Space.xs),
            Text(
              l.aboutVersion(appVersion),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: Space.xl),
            Card(
              child: ListTile(
                leading: const Icon(Icons.code_rounded),
                title: Text(l.aboutDeveloper),
                subtitle: const Text(developerName, textDirection: TextDirection.ltr),
              ),
            ),
            const SizedBox(height: Space.lg),
            EmptyHint(l.aboutPrivacy),
          ],
        ),
      ),
    );
  }
}
