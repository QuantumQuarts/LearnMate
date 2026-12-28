// =====================================================================
// app_text_styles.dart — gaya teks yang dipakai berulang
// =====================================================================

import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

class AppTextStyles {
  static TextStyle pageTitle(BuildContext context, {bool compact = false}) =>
      TextStyle(
        fontSize: compact ? 22 : 28,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        color: context.cc.textPrimary,
      );

  static TextStyle sectionTitle(BuildContext context) => TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: context.cc.textPrimary,
      );

  static TextStyle itemTitle(BuildContext context) => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: context.cc.textPrimary,
      );

  static TextStyle body(BuildContext context) =>
      TextStyle(fontSize: 14, color: context.cc.textSecondary);

  static TextStyle caption(BuildContext context) =>
      TextStyle(fontSize: 12, color: context.cc.textSecondary);

  static TextStyle statValue(BuildContext context) => TextStyle(
        fontSize: 28,
        height: 1.1,
        fontWeight: FontWeight.w800,
        color: context.cc.textPrimary,
      );
}
