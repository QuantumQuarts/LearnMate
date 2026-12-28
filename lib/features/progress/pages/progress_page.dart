// =====================================================================
// progress_page.dart — halaman Learning Progress lengkap
// Menampilkan persentase materi selesai, progress setiap materi,
// statistik sederhana, grafik 7 hari, dan riwayat pembelajaran.
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/auto_grid.dart';
import '../../../shared/widgets/section_card.dart';
import '../../../shared/widgets/stat_card.dart';
import '../../auth/providers/auth_provider.dart';
import '../../materials/services/material_service.dart';
import '../../profile/services/profile_service.dart';
import '../../quiz/services/quiz_service.dart';
import '../services/progress_service.dart';
import '../widgets/learning_history.dart';
import '../widgets/progress_card.dart';
import '../widgets/progress_chart.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({
    super.key,
    required this.info,
    required this.onNavigate,
  });

  final ScreenInfo info;
  final NavigateTo onNavigate;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    final dense = info.isDense;
    final isMobile = info.size == ScreenSize.mobile;

    return SafeArea(
      child: ListenableBuilder(
        listenable: Listenable.merge([
          authProvider,
          materialService,
          quizService,
          profileService,
        ]),
        builder: (context, _) {
          final userId = authProvider.currentUser?.id ?? '';
          final summary = progressService.summaryFor(userId);
          final stats = summary.stats;

          return SingleChildScrollView(
            padding: EdgeInsets.all(
              AppSpacing.pagePadding(info.size, dense: dense),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSpacing.maxContent),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Progress Belajar',
                      style: AppTextStyles.pageTitle(
                        context,
                        compact: isMobile || dense,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pantau perkembangan setiap materi, hasil quiz, dan konsistensi belajarmu.',
                      style: AppTextStyles.body(context),
                    ),
                    SizedBox(height: AppSpacing.headerGap(dense)),

                    // Statistik sederhana
                    AutoGrid(
                      minItemWidth: 185,
                      children: [
                        StatCard(
                          icon: Icons.pie_chart_rounded,
                          value: '${summary.completionPercent}%',
                          label: 'Materi selesai',
                          color: context.cs.primary,
                        ),
                        StatCard(
                          icon: Icons.grade_rounded,
                          value: stats.averageScoreLabel,
                          label: 'Rata-rata quiz',
                          color: c.highlight,
                        ),
                        StatCard(
                          icon: Icons.timer_rounded,
                          value: Helpers.formatMinutes(stats.studyMinutes),
                          label: 'Total waktu belajar',
                          color: c.accent,
                        ),
                        StatCard(
                          icon: Icons.local_fire_department_rounded,
                          value: '${stats.streakDays} hari',
                          label: 'Streak aktif',
                          color: context.cs.secondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.gap),

                    // Persentase selesai + grafik mingguan
                    ProgressChart(summary: summary),
                    const SizedBox(height: AppSpacing.gap),

                    // Progress setiap materi
                    SectionCard(
                      title: 'Progress Setiap Materi',
                      trailing: TextButton(
                        onPressed: () => onNavigate(AppRoutes.materials),
                        child: const Text('Kelola materi'),
                      ),
                      child: AutoGrid(
                        minItemWidth: 320,
                        spacing: 12,
                        children: [
                          for (final item in summary.items)
                            MaterialProgressCard(
                              item: item,
                              onOpenMaterial: () {
                                Navigator.of(context).pushNamed(
                                  AppRoutes.materialDetail,
                                  arguments: item.material.id,
                                );
                              },
                              onOpenQuiz: () {
                                Navigator.of(context).pushNamed(
                                  AppRoutes.quizSession,
                                  arguments: item.material.quizId,
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gap),

                    // Riwayat pembelajaran
                    LearningHistorySection(history: summary.history),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
