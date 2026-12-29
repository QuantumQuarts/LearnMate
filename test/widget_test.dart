import 'package:flutter_test/flutter_test.dart';
import 'package:learnmate/app/app.dart';
import 'package:learnmate/core/theme/theme_controller.dart';
import 'package:learnmate/features/auth/providers/auth_provider.dart';
import 'package:learnmate/features/auth/services/auth_service.dart';
import 'package:learnmate/features/community/services/discussion_service.dart';
import 'package:learnmate/features/materials/models/material_model.dart';
import 'package:learnmate/features/materials/services/material_service.dart';
import 'package:learnmate/features/profile/services/profile_service.dart';
import 'package:learnmate/features/progress/services/progress_service.dart';
import 'package:learnmate/features/quiz/services/quiz_service.dart';
import 'package:learnmate/features/schedule/services/schedule_service.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(() {
    authProvider.logout();
    if (themeController.isDark) {
      themeController.toggle();
    }
  });

  testWidgets('Theme switches dynamically between Light and Dark on LoginPage',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const LearnMateApp());
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Login'), findsWidgets);
    expect(themeController.mode, ThemeMode.light);

    themeController.toggle();
    await tester.pump(const Duration(milliseconds: 300));
    expect(themeController.mode, ThemeMode.dark);

    themeController.toggle();
    await tester.pump(const Duration(milliseconds: 300));
    expect(themeController.mode, ThemeMode.light);
  });

  testWidgets('Login with demo account and navigate all 7 shell pages on desktop',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const LearnMateApp());
    await tester.pump(const Duration(milliseconds: 300));

    // Isi akun demo lalu Login
    await tester.tap(find.text('Isi akun demo'));
    await tester.pump();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();

    expect(authProvider.isLoggedIn, isTrue);
    expect(find.textContaining('Siap ngoding'), findsOneWidget);
    expect(find.text('Jadwal belajar terdekat'), findsOneWidget);

    // Pindah ke Materi
    await tester.tap(find.text('Materi').first);
    await tester.pumpAndSettle();
    expect(find.text('Materi Pembelajaran'), findsOneWidget);

    // Pindah ke Progress
    await tester.tap(find.text('Progress').first);
    await tester.pumpAndSettle();
    expect(find.text('Progress Belajar'), findsOneWidget);

    // Pindah ke Quiz
    await tester.tap(find.text('Quiz').first);
    await tester.pumpAndSettle();
    expect(find.text('Quiz & Practice'), findsOneWidget);

    // Pindah ke Jadwal
    await tester.tap(find.text('Jadwal').first);
    await tester.pumpAndSettle();
    expect(find.text('Jadwal Belajar'), findsOneWidget);

    // Pindah ke Diskusi
    await tester.tap(find.text('Diskusi').first);
    await tester.pumpAndSettle();
    expect(find.text('Diskusi & Komunitas Belajar'), findsOneWidget);

    // Pindah ke Profil (via kartu pengguna di bagian bawah sidebar)
    await tester.tap(find.text('Demo Learner').first);
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(find.text('Profil & Achievement'), findsOneWidget);
  });

  testWidgets('Mobile viewport renders AppShell without overflow', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.runAsync(
      () => authProvider.login(
        email: AuthService.demoEmail,
        password: AuthService.demoPassword,
        remember: false,
      ),
    );

    await tester.pumpWidget(const LearnMateApp());
    await tester.pumpAndSettle();

    expect(find.textContaining('Siap ngoding'), findsOneWidget);

    await tester.tap(find.text('Materi').last);
    await tester.pumpAndSettle();
    expect(find.text('Materi Pembelajaran'), findsOneWidget);

    await tester.tap(find.text('Quiz').last);
    await tester.pumpAndSettle();
    expect(find.text('Quiz & Practice'), findsOneWidget);
  });

  test('End-to-end local state sync: Material -> Quiz -> Progress -> Profile',
      () {
    const uid = 'u-test-sync';
    final webMaterial = materialService.byId('mat-web')!;
    expect(materialService.statusFor(uid, webMaterial.id),
        MaterialStatus.notStarted);

    // Selesaikan materi
    materialService.setStatus(
      userId: uid,
      materialId: webMaterial.id,
      status: MaterialStatus.completed,
    );
    expect(materialService.statusFor(uid, webMaterial.id),
        MaterialStatus.completed);

    // Kerjakan quiz terkait dengan semua jawaban benar
    final quiz = quizService.byMaterialId(webMaterial.id)!;
    final answers = {
      for (final q in quiz.questions) q.id: q.correctIndex,
    };
    final attempt = quizService.submitQuiz(
      userId: uid,
      quiz: quiz,
      answers: answers,
    );
    expect(attempt.score, 100);

    // Progress & Profile otomatis tersinkron
    final progress = progressService.summaryFor(uid);
    expect(progress.completedCount, 1);
    expect(progress.stats.quizzesTaken, 1);
    expect(progress.stats.averageScore, 100);

    final achievements = profileService.achievementsFor(uid);
    expect(
      achievements.firstWhere((a) => a.id == 'first_step').unlocked,
      isTrue,
    );
    expect(
      achievements.firstWhere((a) => a.id == 'quiz_starter').unlocked,
      isTrue,
    );

    // Schedule & Discussion berfungsi lokal
    final initialSchedules = scheduleService.schedulesFor(uid).length;
    scheduleService.addSchedule(
      userId: uid,
      title: 'Review Web',
      materialId: webMaterial.id,
      materialTitle: webMaterial.title,
      date: DateTime.now(),
      time: const TimeOfDay(hour: 20, minute: 0),
      durationMinutes: 45,
      targetNote: 'Latihan Flexbox',
      reminderEnabled: true,
    );
    expect(scheduleService.schedulesFor(uid).length, initialSchedules + 1);

    final beforePosts = discussionService.posts.length;
    final post = discussionService.posts.first;
    expect(beforePosts, greaterThan(0));
    expect(post.materialTitle, isNotEmpty);
  });
}
