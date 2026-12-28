// =====================================================================
// glass_palette.dart — palet khusus halaman login (glassmorphism)
// Didaftarkan sebagai ThemeExtension di AppTheme, jadi pergantian
// Dark/Light teranimasi halus.
// =====================================================================

import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

class GlassPalette extends ThemeExtension<GlassPalette> {
  const GlassPalette({
    required this.overlay,
    required this.card,
    required this.border,
    required this.glowA,
    required this.glowB,
    required this.text,
    required this.textSoft,
    required this.ink,
    required this.loginButton,
    required this.signUpButton,
    required this.link,
    required this.accent,
  });

  final Color overlay; // tint di atas foto latar
  final Color card; // warna kaca
  final Color border; // border kartu
  final Color glowA; // glow kartu 1
  final Color glowB; // glow kartu 2
  final Color text; // teks utama
  final Color textSoft; // teks sekunder
  final Color ink; // teks gelap (di atas warna terang)
  final Color loginButton;
  final Color signUpButton;
  final Color link;
  final Color accent;

  // Dark — Galaxy Night
  static final dark = GlassPalette(
    overlay: AppColors.deepSpace.withValues(alpha: 0.55),
    card: AppColors.nightSky.withValues(alpha: 0.35),
    border: Colors.white.withValues(alpha: 0.25),
    glowA: AppColors.starlightCyan.withValues(alpha: 0.25),
    glowB: AppColors.cosmicIndigo.withValues(alpha: 0.25),
    text: Colors.white,
    textSoft: Colors.white70,
    ink: AppColors.deepSpace,
    loginButton: AppColors.starlightCyan,
    signUpButton: AppColors.nebulaPurple,
    link: AppColors.galaxyPink,
    accent: AppColors.starlightCyan,
  );

  // Light — Morning Village (foto latar tetap gelap: tint sama dengan Dark)
  static final light = GlassPalette(
    overlay: AppColors.deepSpace.withValues(alpha: 0.55),
    card: LightColors.riceFieldCream.withValues(alpha: 0.82),
    border: LightColors.sageGreen.withValues(alpha: 0.70),
    glowA: LightColors.sageGreen.withValues(alpha: 0.30),
    glowB: LightColors.sunriseYellow.withValues(alpha: 0.25),
    text: LightColors.forestInk,
    textSoft: LightColors.forestInk.withValues(alpha: 0.70),
    ink: LightColors.forestInk,
    loginButton: LightColors.sageGreen,
    signUpButton: LightColors.sunriseYellow,
    link: LightColors.sageDeep,
    accent: LightColors.skyBlue,
  );

  static GlassPalette of(BuildContext context) =>
      Theme.of(context).extension<GlassPalette>()!;

  @override
  GlassPalette copyWith({
    Color? overlay,
    Color? card,
    Color? border,
    Color? glowA,
    Color? glowB,
    Color? text,
    Color? textSoft,
    Color? ink,
    Color? loginButton,
    Color? signUpButton,
    Color? link,
    Color? accent,
  }) {
    return GlassPalette(
      overlay: overlay ?? this.overlay,
      card: card ?? this.card,
      border: border ?? this.border,
      glowA: glowA ?? this.glowA,
      glowB: glowB ?? this.glowB,
      text: text ?? this.text,
      textSoft: textSoft ?? this.textSoft,
      ink: ink ?? this.ink,
      loginButton: loginButton ?? this.loginButton,
      signUpButton: signUpButton ?? this.signUpButton,
      link: link ?? this.link,
      accent: accent ?? this.accent,
    );
  }

  @override
  GlassPalette lerp(ThemeExtension<GlassPalette>? other, double t) {
    if (other is! GlassPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return GlassPalette(
      overlay: l(overlay, other.overlay),
      card: l(card, other.card),
      border: l(border, other.border),
      glowA: l(glowA, other.glowA),
      glowB: l(glowB, other.glowB),
      text: l(text, other.text),
      textSoft: l(textSoft, other.textSoft),
      ink: l(ink, other.ink),
      loginButton: l(loginButton, other.loginButton),
      signUpButton: l(signUpButton, other.signUpButton),
      link: l(link, other.link),
      accent: l(accent, other.accent),
    );
  }
}
