// =====================================================================
// dark_theme.dart — Tema Gelap "Galaxy Night" (Material Design 3)
// Primary: Cosmic Indigo (#6C63FF)
// Secondary: Nebula Purple (#9D4EDD)
// Background: Deep Space (#0B1020)
// Surface/Card: Night Sky (#161B33)
// Accent: Starlight Cyan (#4CC9F0)
// Highlight: Galaxy Pink (#F15BB5)
// =====================================================================

import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_theme.dart';
import 'glass_palette.dart';
import 'text_theme.dart';

class DarkTheme {
  static ThemeData build({
    required CustomColors colors,
    required GlassPalette glass,
  }) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.cosmicIndigo,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.cosmicIndigo,
      onPrimary: Colors.white,
      secondary: AppColors.nebulaPurple,
      onSecondary: Colors.white,
      tertiary: AppColors.starlightCyan,
      onTertiary: colors.onAccent,
      surface: AppColors.nightSky,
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
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.deepSpace,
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
        backgroundColor: colors.cardColor,
        contentTextStyle: TextStyle(color: colors.textPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colors.cardBorder),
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
