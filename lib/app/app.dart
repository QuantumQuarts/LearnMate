// =====================================================================
// app.dart — satu-satunya MaterialApp + pembuat route terpusat
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/theme_controller.dart';
import '../features/auth/pages/login_page.dart';
import '../features/auth/pages/register_page.dart';
import '../features/community/pages/discussion_detail_page.dart';
import '../features/materials/pages/material_detail_page.dart';
import '../features/profile/pages/edit_profile_page.dart';
import '../features/quiz/models/quiz_model.dart';
import '../features/quiz/pages/quiz_page.dart';
import '../features/quiz/pages/quiz_result_page.dart';
import 'navigation/app_navigation.dart';
import 'routes/app_routes.dart';
import 'routes/route_guard.dart';

class LearnMateApp extends StatelessWidget {
  const LearnMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: themeController, // ganti tema -> MaterialApp dibangun ulang
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: AppConstants.appName,
          themeMode: themeController.mode,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          initialRoute: AppRoutes.login,
          onGenerateRoute: _onGenerateRoute,
        );
      },
    );
  }
}

/// Route guard dijalankan di sini: tujuan bisa dialihkan sebelum halaman dibuat.
Route<dynamic> _onGenerateRoute(RouteSettings settings) {
  final target = RouteGuard.resolveNow(settings.name);

  // Halaman penuh di atas shell (transisi bawaan platform + tombol Back)
  if (target == AppRoutes.editProfile) {
    return MaterialPageRoute<bool>(
      settings: settings,
      builder: (_) => const EditProfilePage(),
    );
  }

  if (target == AppRoutes.materialDetail) {
    final materialId = settings.arguments as String? ?? '';
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => MaterialDetailPage(materialId: materialId),
    );
  }

  if (target == AppRoutes.quizSession) {
    final quizId = settings.arguments as String? ?? '';
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => QuizSessionPage(quizId: quizId),
    );
  }

  if (target == AppRoutes.quizResult && settings.arguments is QuizAttempt) {
    final attempt = settings.arguments as QuizAttempt;
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => QuizResultPage(attempt: attempt),
    );
  }

  if (target == AppRoutes.discussionDetail) {
    final postId = settings.arguments as String? ?? '';
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => DiscussionDetailPage(postId: postId),
    );
  }

  final Widget page = switch (target) {
    AppRoutes.register => const RegisterPage(),
    _ when AppNavigation.isShellRoute(target) => AppShell(initialRoute: target),
    _ => const LoginPage(),
  };

  return PageRouteBuilder<void>(
    settings: settings,
    transitionDuration: const Duration(milliseconds: 400),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}
