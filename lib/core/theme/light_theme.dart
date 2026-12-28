// =====================================================================
// light_theme.dart — Tema Terang "Morning Village" (Material Design 3)
// Primary: Sage Green (#7FB77E)
// Secondary: Warm Sunrise Yellow (#F4D35E)
// Background: Morning Mist (#F8FAF5)
// Card: Rice Field Cream (#FFFDF5)
// Accent: Sky Blue (#A8DADC)
// =====================================================================

import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_theme.dart';
import 'glass_palette.dart';
import 'text_theme.dart';

class LightTheme {
  static ThemeData build({
    required CustomColors colors,
    required GlassPalette glass,
  }) {
    final scheme = ColorScheme.fromSeed(
      seedColor: LightColors.sageGreen,
      brightness: Brightness.light,
    ).copyWith(
      primary: LightColors.sageGreen,
      onPrimary: LightColors.forestInk,
      secondary: LightColors.sunriseYellow,
      onSecondary: LightColors.forestInk,
      tertiary: LightColors.skyBlue,
      onTertiary: colors.onAccent,
      surface: LightColors.riceFieldCream,
      onSurface: colors.textPrimary,
      onSurfaceVariant: colors.textSecondary,
      outlineVariant: colors.cardBorder,
    );

    final textTheme = AppTextTheme.build(
      primary: colors.textPrimary,
      secondary: colors.textSecondary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: LightColors.morningMist,
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: colors.cardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          side: BorderSide(color: colors.cardBorder),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.cardColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.cardColor,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.sidebarBg,
        contentTextStyle: TextStyle(color: colors.sidebarText),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.accent,
        foregroundColor: colors.onAccent,
        elevation: 2,
      ),
      dividerTheme: DividerThemeData(color: colors.cardBorder, thickness: 1),
      extensions: [colors, glass],
    );
  }
}
