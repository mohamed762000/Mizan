import 'package:material_ui/material_ui.dart';

import 'colors.dart';
import 'spacing.dart';

/// Light and dark themes built from the MIZAN palette.
abstract final class MizanTheme {
  static ThemeData light() => _build(
        ColorScheme.fromSeed(
          seedColor: MizanColors.blue,
          brightness: Brightness.light,
        ).copyWith(
          primary: MizanColors.blue,
          onPrimary: MizanColors.white,
          secondary: MizanColors.navy,
          onSecondary: MizanColors.white,
          surface: MizanColors.white,
          onSurface: MizanColors.navy,
          surfaceContainerLowest: MizanColors.white,
          surfaceContainerLow: MizanColors.lightGray,
          surfaceContainer: MizanColors.lightGray,
          onSurfaceVariant: MizanColors.slate,
          outlineVariant: MizanColors.border,
        ),
        scaffold: MizanColors.lightGray,
      );

  static ThemeData dark() => _build(
        ColorScheme.fromSeed(
          seedColor: MizanColors.blue,
          brightness: Brightness.dark,
        ).copyWith(
          primary: const Color(0xFF60A5FA),
          onPrimary: MizanColors.navyDeep,
          secondary: MizanColors.lightGray,
          surface: MizanColors.navy,
          onSurface: MizanColors.lightGray,
          surfaceContainerLowest: MizanColors.navyDeep,
          surfaceContainerLow: MizanColors.navy,
          surfaceContainer: MizanColors.navySurface,
          onSurfaceVariant: const Color(0xFF94A3B8),
          outlineVariant: const Color(0xFF2B4566),
        ),
        scaffold: MizanColors.navyDeep,
      );

  static ThemeData _build(ColorScheme scheme, {required Color scaffold}) {
    final base = ThemeData(colorScheme: scheme, useMaterial3: true);
    final text = base.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    final controlShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.control));
    return base.copyWith(
      scaffoldBackgroundColor: scaffold,
      textTheme: text.copyWith(
        headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffold,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.card),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: controlShape,
          textStyle: text.titleMedium,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52), shape: controlShape),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.control), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md + 2),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primary.withValues(alpha: 0.14),
        labelTextStyle: WidgetStatePropertyAll(text.labelSmall?.copyWith(fontWeight: FontWeight.w600)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        shape: const CircleBorder(),
      ),
      listTileTheme: ListTileThemeData(
        shape: controlShape,
        contentPadding: const EdgeInsets.symmetric(horizontal: Space.lg),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      // One look for every filter and choice control in the app.
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          visualDensity: VisualDensity.standard,
          minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
          shape: WidgetStatePropertyAll(controlShape),
          side: WidgetStatePropertyAll(BorderSide(color: scheme.outlineVariant)),
          textStyle: WidgetStatePropertyAll(text.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? scheme.primary : scheme.surface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? scheme.onPrimary : scheme.onSurfaceVariant,
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        showCheckmark: false,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.control)),
        side: BorderSide(color: scheme.outlineVariant),
        backgroundColor: scheme.surface,
        selectedColor: scheme.primary,
        secondarySelectedColor: scheme.primary,
        labelStyle: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
        secondaryLabelStyle: text.labelLarge?.copyWith(color: scheme.onPrimary, fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xs),
      ),
    );
  }
}
