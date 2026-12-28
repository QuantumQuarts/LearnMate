// =====================================================================
// route_guard.dart — penjaga akses halaman
//   - belum login  + buka halaman biasa -> dialihkan ke login
//   - sudah login  + buka login/register -> dialihkan ke dashboard
// =====================================================================

import '../../features/auth/providers/auth_provider.dart';
import 'app_routes.dart';

class RouteGuard {
  static const _guestOnly = {AppRoutes.login, AppRoutes.register};

  static bool isProtected(String? name) =>
      name != null && !_guestOnly.contains(name);

  /// Route tujuan yang sebenarnya, setelah aturan akses diterapkan.
  static String resolve(String? requested, {required bool isLoggedIn}) {
    final name = requested ?? AppRoutes.login;
    if (!isLoggedIn && isProtected(name)) return AppRoutes.login;
    if (isLoggedIn && _guestOnly.contains(name)) return AppRoutes.dashboard;
    return name;
  }

  /// Praktis: pakai status login saat ini.
  static String resolveNow(String? requested) =>
      resolve(requested, isLoggedIn: authProvider.isLoggedIn);
}
