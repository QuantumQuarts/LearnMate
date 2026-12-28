// =====================================================================
// app_spacing.dart — jarak, radius, dan ukuran tetap
// =====================================================================

import '../constants/app_constants.dart';

class AppSpacing {
  static const double gap = 16;
  static const double radiusCard = 18;
  static const double radiusInner = 14;
  static const double minTap = 48; // area sentuh minimal (pedoman 48 dp)
  static const double maxContent = 1100;
  static const double sidebarFull = 256;
  static const double sidebarRail = 84;
  static const double toolbarDense = 48; // AppBar saat mode padat

  /// Padding halaman. Mode padat (HP miring) dibatasi maksimal 16.
  static double pagePadding(ScreenSize s, {bool dense = false}) {
    final base = switch (s) {
      ScreenSize.mobile => 16.0,
      ScreenSize.tablet => 24.0,
      ScreenSize.desktop => 28.0,
    };
    return dense && base > 16 ? 16.0 : base;
  }

  /// Jarak header ke konten.
  static double headerGap(bool dense) => dense ? 12 : 22;
}
