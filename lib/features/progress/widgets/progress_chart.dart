// =====================================================================
// progress_chart.dart — visualisasi persentase selesai & grafik 7 hari
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/section_card.dart';
import '../models/progress_model.dart';

class ProgressChart extends StatelessWidget {
  const ProgressChart({super.key, required this.summary});

  final LearningProgressSummary summary;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= Breakpoints.splitInner;
        final overview = _CompletionOverviewCard(summary: summary);
        final weekly = _WeeklyActivityCard(bars: summary.weeklyActivity);

        if (wide) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 2, child: overview),
                const SizedBox(width: AppSpacing.gap),
                Expanded(flex: 3, child: weekly),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            overview,
            const SizedBox(height: AppSpacing.gap),
            weekly,
          ],
        );
      },
    );
  }
}

class _CompletionOverviewCard extends StatelessWidget {
  const _CompletionOverviewCard({required this.summary});

  final LearningProgressSummary summary;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    return SectionCard(
      title: 'Persentase Materi Selesai',
      child: Row(
        children: [
          SizedBox(
            width: 96,
            height: 96,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: summary.completionRatio,
                  strokeWidth: 9,
                  backgroundColor: c.badgeBg,
                  color: context.cs.primary,
                ),
                Center(
                  child: Text(
                    '${summary.completionPercent}%',
                    style: AppTextStyles.sectionTitle(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _LegendRow(
                  color: context.cs.primary,
                  label: 'Selesai',
                  value: '${summary.completedCount}',
                ),
                const SizedBox(height: 8),
                _LegendRow(
                  color: context.cs.secondary,
                  label: 'Sedang dipelajari',
                  value: '${summary.inProgressCount}',
                ),
                const SizedBox(height: 8),
                _LegendRow(
                  color: c.textSecondary,
                  label: 'Belum dimulai',
                  value: '${summary.notStartedCount}',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption(context),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _WeeklyActivityCard extends StatelessWidget {
  const _WeeklyActivityCard({required this.bars});

  final List<DailyActivityBar> bars;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    var maxMinutes = 60;
    for (final b in bars) {
      if (b.minutes > maxMinutes) maxMinutes = b.minutes;
    }

    return SectionCard(
      title: 'Aktivitas Belajar (7 Hari Terakhir)',
      child: SizedBox(
        height: 140,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final b in bars)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        b.minutes == 0 ? '-' : '${b.minutes}m',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight:
                              b.isToday ? FontWeight.w700 : FontWeight.w500,
                          color: b.isToday ? context.tone : c.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            heightFactor: b.minutes == 0
                                ? 0.08
                                : (b.minutes / maxMinutes).clamp(0.16, 1.0),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              width: 24,
                              decoration: BoxDecoration(
                                color: b.minutes == 0
                                    ? c.badgeBg
                                    : b.isToday
                                        ? context.cs.primary
                                        : c.accent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        b.dayLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              b.isToday ? FontWeight.w700 : FontWeight.w500,
                          color: b.isToday ? c.textPrimary : c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
