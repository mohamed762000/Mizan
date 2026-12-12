import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'app/reminders.dart';
import 'app/services.dart';
import 'design/formats.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  useWesternDigits();
  // Release builds write no diagnostic details to the device log.
  if (kReleaseMode) debugPrint = (String? message, {int? wrapWidth}) {};
  final AppServices services;
  try {
    services = await bootstrap();
  } catch (error, stack) {
    // Never fall back to an unencrypted store; show a safe error instead.
    debugPrint('MIZAN startup failed: $error\n$stack');
    runApp(const StartupErrorApp());
    return;
  }
  runApp(
    ProviderScope(
      overrides: [
        servicesProvider.overrideWithValue(services),
        remindersProvider.overrideWithValue(LocalReminders()),
      ],
      child: const MizanApp(),
    ),
  );
}
