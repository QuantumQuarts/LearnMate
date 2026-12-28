// =====================================================================
// app_routes.dart — daftar nama route (satu sumber kebenaran)
// =====================================================================

class AppRoutes {
  // Tamu (belum login)
  static const login = '/';
  static const register = '/register';

  // Halaman dalam shell (sidebar / bottom bar) — berganti tanpa membuka
  // halaman baru, jadi sidebar tidak dibangun ulang.
  static const dashboard = '/dashboard';
  static const materials = '/materials';
  static const progress = '/progress';
  static const quiz = '/quiz';
  static const schedule = '/schedule';
  static const community = '/community';
  static const profile = '/profile';

  // Halaman penuh di atas shell
  static const editProfile = '/profile/edit';
  static const materialDetail = '/materials/detail';
  static const quizSession = '/quiz/play';
  static const quizResult = '/quiz/result';
  static const discussionDetail = '/community/detail';
}
