// =====================================================================
// app_theme.dart — ThemeData Light/Dark + warna kustom (CustomColors)
// =====================================================================

import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'dark_theme.dart';
import 'glass_palette.dart';
import 'light_theme.dart';

/// Warna tambahan di luar ColorScheme (ThemeExtension).
class CustomColors extends ThemeExtension<CustomColors> {
  final Color accent; // tombol & progress bar
  final Color onAccent; // teks di atas accent
  final Color cardColor;
  final Color cardBorder;
  final Color emptyBg; // latar empty state
  final Color sidebarBg;
  final Color sidebarText;
  final Color activeBg; // menu aktif
  final Color activeFg;
  final Color brand; // kata "Mate" di logo
  final Color brandLearn; // kata "Learn" di logo
  final Color textPrimary;
  final Color textSecondary;
  final Color badgeBg;
  final Color highlight; // achievement / badge, secukupnya

  const CustomColors({
    required this.accent,
    required this.onAccent,
    required this.cardColor,
    required this.cardBorder,
    required this.emptyBg,
    required this.sidebarBg,
    required this.sidebarText,
    required this.activeBg,
    required this.activeFg,
    required this.brand,
    required this.brandLearn,
    required this.textPrimary,
    required this.textSecondary,
    required this.badgeBg,
    required this.highlight,
  });

  // Morning Village — Logo: "Learn" hijau + "Mate" kuning-hijau
  static const light = CustomColors(
    accent: LightColors.skyBlue,
    onAccent: Color(0xFF1F3B3D),
    cardColor: LightColors.riceFieldCream,
    cardBorder: Color(0xFFE5EAE2),
    emptyBg: Color(0xFFF3F6EE),
    sidebarBg: Color(0xFF26352F),
    sidebarText: LightColors.morningMist,
    activeBg: LightColors.sunriseYellow,
    activeFg: Color(0xFF26352D),
    brand: Color.fromARGB(255, 190, 224, 18),
    brandLearn: Color.fromARGB(255, 9, 157, 29),
    textPrimary: Color(0xFF26352D),
    textSecondary: Color(0xFF6B766D),
    badgeBg: Color(0xFFE9EDE7),
    highlight: AppColors.galaxyPink,
  );

  // Galaxy Night — Logo: "Learn" biru + "Mate" ungu
  static const dark = CustomColors(
    accent: AppColors.starlightCyan,
    onAccent: AppColors.deepSpace,
    cardColor: AppColors.nightSky,
    cardBorder: Color(0xFF252D4A),
    emptyBg: Color(0xFF121830),
    sidebarBg: Color(0xFF10162F),
    sidebarText: Color(0xFFF1F5F9),
    activeBg: AppColors.cosmicIndigo,
    activeFg: Color(0xFFFFFFFF),
    brand: Color(0xFFB07CFF),
    brandLearn: Color(0xFF4D6BFE),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFF94A3B8),
    badgeBg: Color(0xFF1F2940),
    highlight: AppColors.galaxyPink,
  );

  @override
  CustomColors copyWith({
    Color? accent,
    Color? onAccent,
    Color? cardColor,
    Color? cardBorder,
    Color? emptyBg,
    Color? sidebarBg,
    Color? sidebarText,
    Color? activeBg,
    Color? activeFg,
    Color? brand,
    Color? brandLearn,
    Color? textPrimary,
    Color? textSecondary,
    Color? badgeBg,
    Color? highlight,
  }) {
    return CustomColors(
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      cardColor: cardColor ?? this.cardColor,
      cardBorder: cardBorder ?? this.cardBorder,
      emptyBg: emptyBg ?? this.emptyBg,
      sidebarBg: sidebarBg ?? this.sidebarBg,
      sidebarText: sidebarText ?? this.sidebarText,
      activeBg: activeBg ?? this.activeBg,
      activeFg: activeFg ?? this.activeFg,
      brand: brand ?? this.brand,
      brandLearn: brandLearn ?? this.brandLearn,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      badgeBg: badgeBg ?? this.badgeBg,
      highlight: highlight ?? this.highlight,
    );
  }

  @override
  CustomColors lerp(ThemeExtension<CustomColors>? other, double t) {
    if (other is! CustomColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return CustomColors(
      accent: l(accent, other.accent),
      onAccent: l(onAccent, other.onAccent),
      cardColor: l(cardColor, other.cardColor),
      cardBorder: l(cardBorder, other.cardBorder),
      emptyBg: l(emptyBg, other.emptyBg),
      sidebarBg: l(sidebarBg, other.sidebarBg),
      sidebarText: l(sidebarText, other.sidebarText),
      activeBg: l(activeBg, other.activeBg),
      activeFg: l(activeFg, other.activeFg),
      brand: l(brand, other.brand),
      brandLearn: l(brandLearn, other.brandLearn),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      badgeBg: l(badgeBg, other.badgeBg),
      highlight: l(highlight, other.highlight),
    );
  }
}

/// Jalan pintas pembacaan tema dari BuildContext.
extension ThemeX on BuildContext {
  CustomColors get cc => Theme.of(this).extension<CustomColors>()!;
  ColorScheme get cs => Theme.of(this).colorScheme;
  GlassPalette get glass => GlassPalette.of(this);

  /// Warna ikon: primary digelapkan/diterangkan sedikit supaya kontras
  /// tetap enak di kedua tema.
  Color get tone => Color.lerp(cs.primary, cc.textPrimary, 0.25)!;
}

/// Tema dibuat sekali (static final), bukan dibangun ulang setiap toggle.
class AppTheme {
  static final ThemeData light = LightTheme.build(
    colors: CustomColors.light,
    glass: GlassPalette.light,
  );

  static final ThemeData dark = DarkTheme.build(
    colors: CustomColors.dark,
    glass: GlassPalette.dark,
  );
}
