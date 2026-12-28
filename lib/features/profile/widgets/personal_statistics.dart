// =====================================================================
// personal_statistics.dart — statistik belajar pribadi
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/auto_grid.dart';
import '../../../shared/widgets/section_card.dart';
import '../../../shared/widgets/stat_card.dart';
import '../models/activity_model.dart';

class PersonalStatistics extends StatelessWidget {
  const PersonalStatistics({
    super.key,
    required this.stats,
    required this.unlockedBadges,
    required this.totalBadges,
  });

  final PersonalStats stats;
  final int unlockedBadges;
  final int totalBadges;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    final percent = (stats.materialProgress * 100).round();

    return SectionCard(
      title: 'Statistik pribadi',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Progres materi', style: AppTextStyles.caption(context)),
              Text(
                '${stats.completedMaterials}/${stats.totalMaterials} · $percent%',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: stats.materialProgress,
              minHeight: 10,
              backgroundColor: c.badgeBg,
              color: c.accent,
            ),
          ),
          const SizedBox(height: 16),
          // 6 kartu: habis dibagi 1, 2, 3 kolom -> tidak ada item "yatim"
          AutoGrid(
            minItemWidth: 190,
            spacing: 12,
            children: [
              StatCard(
                icon: Icons.menu_book_rounded,
                value: '${stats.completedMaterials}/${stats.totalMaterials}',
                label: 'Materi selesai',
                color: context.cs.primary,
              ),
              StatCard(
                icon: Icons.quiz_rounded,
                value: '${stats.quizzesTaken}',
                label: 'Kuis diikuti',
                color: c.accent,
              ),
              StatCard(
                icon: Icons.grade_rounded,
                value: stats.averageScoreLabel,
                label: 'Rata-rata nilai kuis',
                color: c.highlight,
              ),
              StatCard(
                icon: Icons.timer_rounded,
                value: Helpers.formatMinutes(stats.studyMinutes),
                label: 'Total waktu belajar',
                color: context.cs.secondary,
              ),
              StatCard(
                icon: Icons.local_fire_department_rounded,
                value: '${stats.streakDays} hari',
                label: 'Streak belajar',
                color: c.highlight,
              ),
              StatCard(
                icon: Icons.emoji_events_rounded,
                value: '$unlockedBadges/$totalBadges',
                label: 'Achievement terbuka',
                color: c.accent,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
