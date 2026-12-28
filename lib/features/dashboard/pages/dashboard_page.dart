// =====================================================================
// dashboard_page.dart — ringkasan belajar (responsif & terintegrasi)
// Tersinkronisasi langsung dengan AuthProvider, MaterialService,
// ProfileService, dan ScheduleService.
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/auto_grid.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/section_card.dart';
import '../../../shared/widgets/stat_card.dart';
import '../../auth/providers/auth_provider.dart';
import '../../materials/services/material_service.dart';
import '../../profile/services/profile_service.dart';
import '../../schedule/models/schedule_model.dart';
import '../../schedule/services/schedule_service.dart';
import '../services/dashboard_service.dart';
import '../widgets/activity_summary.dart';
import '../widgets/greeting_card.dart';
import '../widgets/learning_cards.dart';
import '../widgets/learning_progress_card.dart';
import '../widgets/recent_material_card.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.info, required this.onNavigate});

  final ScreenInfo info;
  final NavigateTo onNavigate;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    final size = info.size;
    final dense = info.isDense;

    return SafeArea(
      child: ListenableBuilder(
        listenable: Listenable.merge([
          authProvider,
          profileService,
          materialService,
          scheduleService,
        ]),
        builder: (context, _) {
          final user = authProvider.currentUser;
          final userId = user?.id ?? '';
          final snap = dashboardService.snapshotFor(user?.id);
          final stats = snap.stats;

          return SingleChildScrollView(
            padding: EdgeInsets.all(AppSpacing.pagePadding(size, dense: dense)),
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSpacing.maxContent),
                child: LayoutBuilder(
                  builder: (context, box) {
                    final split = box.maxWidth >= Breakpoints.splitInner;

                    final currentCard = CurrentLearningCard(
                      activeMaterial: snap.activeMaterial,
                      progress: snap.activeMaterialProgress,
                      onStart: () => onNavigate(AppRoutes.materials),
                      onContinue: snap.activeMaterial == null
                          ? null
                          : () {
                              Navigator.of(context).pushNamed(
                                AppRoutes.materialDetail,
                                arguments: snap.activeMaterial!.id,
                              );
                            },
                    );

                    final progressCard = LearningProgressCard(
                      stats: stats,
                      onOpenProgress: () => onNavigate(AppRoutes.progress),
                    );

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Sapaan pengguna + toggle tema desktop
                        GreetingCard(user: user, info: info),
                        SizedBox(height: AppSpacing.headerGap(dense)),

                        // Statistik ringkas
                        AutoGrid(
                          minItemWidth: 190,
                          children: [
                            StatCard(
                              icon: Icons.menu_book_rounded,
                              value: '${stats.totalMaterials}',
                              label: 'Total materi',
                              color: context.cs.primary,
                            ),
                            StatCard(
                              icon: Icons.task_alt_rounded,
                              value: '${stats.completedMaterials}',
                              label: 'Materi selesai',
                              color: c.accent,
                            ),
                            StatCard(
                              icon: Icons.emoji_events_rounded,
                              value: stats.quizzesTaken == 0
                                  ? '0%'
                                  : '${stats.averageScore.round()}%',
                              label: 'Rata-rata nilai kuis',
                              color: c.highlight,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.gap),

                        // Sedang dipelajari + Progres belajar
                        if (split)
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(flex: 3, child: currentCard),
                                const SizedBox(width: AppSpacing.gap),
                                Expanded(flex: 2, child: progressCard),
                              ],
                            ),
                          )
                        else
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              currentCard,
                              const SizedBox(height: AppSpacing.gap),
                              progressCard,
                            ],
                          ),
                        const SizedBox(height: AppSpacing.gap),

                        // Materi terbaru (klik untuk membuka detail)
                        SectionCard(
                          title: 'Materi terbaru',
                          trailing: TextButton(
                            onPressed: () => onNavigate(AppRoutes.materials),
                            style: TextButton.styleFrom(
                                foregroundColor: context.tone),
                            child: const Text('Lihat semua'),
                          ),
                          child: AutoGrid(
                            minItemWidth: 340,
                            spacing: 10,
                            children: [
                              for (final material in snap.latestMaterials)
                                RecentMaterialCard(
                                  material: material,
                                  status: materialService.statusFor(
                                      userId, material.id),
                                  onTap: () {
                                    Navigator.of(context).pushNamed(
                                      AppRoutes.materialDetail,
                                      arguments: material.id,
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.gap),

                        // Jadwal belajar terdekat (terintegrasi dengan Study Schedule)
                        SectionCard(
                          title: 'Jadwal belajar terdekat',
                          trailing: TextButton(
                            onPressed: () => onNavigate(AppRoutes.schedule),
                            style: TextButton.styleFrom(
                                foregroundColor: context.tone),
                            child: const Text('Kelola jadwal'),
                          ),
                          child: snap.upcomingSchedules.isEmpty
                              ? EmptyState(
                                  icon: Icons.calendar_month_rounded,
                                  mono: '// belum ada jadwal mendatang',
                                  text:
                                      'Atur waktu belajarmu agar tetap konsisten setiap minggu.',
                                  action: TextButton(
                                    onPressed: () =>
                                        onNavigate(AppRoutes.schedule),
                                    child: const Text('Buat jadwal belajar'),
                                  ),
                                )
                              : AutoGrid(
                                  minItemWidth: 320,
                                  spacing: 10,
                                  children: [
                                    for (final s in snap.upcomingSchedules)
                                      _UpcomingScheduleTile(
                                        schedule: s,
                                        onTap: () =>
                                            onNavigate(AppRoutes.schedule),
                                      ),
                                  ],
                                ),
                        ),
                        const SizedBox(height: AppSpacing.gap),

                        // Ringkasan aktivitas
                        ActivitySummary(
                          history: snap.recentHistory,
                          onViewAll: () => onNavigate(AppRoutes.profile),
                        ),
                        const SizedBox(height: 8),
                      ],
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _UpcomingScheduleTile extends StatelessWidget {
  const _UpcomingScheduleTile({
    required this.schedule,
    required this.onTap,
  });

  final StudySchedule schedule;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    return Material(
      color: c.emptyBg,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusInner),
        side: BorderSide(color: c.cardBorder),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: c.accent.withAlpha(46),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  schedule.reminderEnabled
                      ? Icons.notifications_active_rounded
                      : Icons.event_rounded,
                  size: 20,
                  color: context.tone,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      schedule.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.itemTitle(context),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${Helpers.formatDate(schedule.date)} · ${schedule.formattedTime} · ${schedule.materialTitle}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
