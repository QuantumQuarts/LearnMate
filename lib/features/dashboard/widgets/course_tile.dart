// =====================================================================
// course_tile.dart — satu baris materi + lencana status (Belum / Selesai)
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../models/course_model.dart';

class CourseTile extends StatelessWidget {
  final Course course;
  final bool done;

  const CourseTile({super.key, required this.course, this.done = false});

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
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
              color: context.cs.primary.withAlpha(40),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(course.icon, size: 20, color: context.tone),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.itemTitle(context),
                ),
                const SizedBox(height: 2),
                Text(
                  course.category,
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
              color: done ? c.accent.withAlpha(60) : c.badgeBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (done) ...[
                  Icon(Icons.check_rounded, size: 12, color: context.tone),
                  const SizedBox(width: 4),
                ],
                Text(
                  done ? 'Selesai' : 'Belum',
                  style: TextStyle(
                    fontSize: 11,
                    color: done ? context.tone : c.textSecondary,
                    fontWeight: done ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
