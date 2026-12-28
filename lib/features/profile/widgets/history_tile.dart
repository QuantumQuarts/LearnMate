// =====================================================================
// history_tile.dart — satu baris riwayat belajar
// (dipakai di halaman Profil dan ringkasan aktivitas Dashboard)
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../models/activity_model.dart';

class LearningHistoryTile extends StatelessWidget {
  const LearningHistoryTile({super.key, required this.item});

  final LearningHistoryItem item;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    final color = item.isQuiz ? c.accent : context.cs.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: c.cardColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusInner),
        border: Border.all(color: c.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withAlpha(46),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              item.isQuiz ? Icons.quiz_rounded : Icons.menu_book_rounded,
              size: 20,
              color: Color.lerp(color, c.textPrimary, 0.3),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.itemTitle(context),
                ),
                const SizedBox(height: 2),
                Text(
                  '${Helpers.relativeDay(item.date)} · '
                  '${Helpers.formatMinutes(item.minutes)} · ${item.category}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption(context),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: c.badgeBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              item.isQuiz ? 'Skor ${item.score ?? 0}' : 'Selesai',
              style: TextStyle(fontSize: 11, color: c.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
