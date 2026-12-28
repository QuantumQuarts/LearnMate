// =====================================================================
// progress_card.dart — kartu progres satu materi (modul + nilai quiz)
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../materials/models/material_model.dart';
import '../../materials/widgets/material_status.dart';
import '../models/progress_model.dart';

class MaterialProgressCard extends StatelessWidget {
  const MaterialProgressCard({
    super.key,
    required this.item,
    required this.onOpenMaterial,
    required this.onOpenQuiz,
  });

  final MaterialProgressItem item;
  final VoidCallback onOpenMaterial;
  final VoidCallback onOpenQuiz;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    final percent = (item.progress * 100).round();

    return Material(
      color: c.cardColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusInner),
        side: BorderSide(color: c.cardBorder),
      ),
      child: InkWell(
        onTap: onOpenMaterial,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: context.cs.primary.withAlpha(42),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child:
                        Icon(item.material.icon, size: 20, color: context.tone),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.material.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.itemTitle(context),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.material.category} · ${item.completedLessons}/${item.totalLessons} modul',
                          style: AppTextStyles.caption(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  MaterialStatusBadge(status: item.status, compact: true),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    item.bestQuizScore == null
                        ? 'Quiz: belum dikerjakan'
                        : 'Nilai quiz terbaik: ${item.bestQuizScore}',
                    style: AppTextStyles.caption(context),
                  ),
                  Text(
                    '$percent%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: item.progress,
                  minHeight: 7,
                  backgroundColor: c.badgeBg,
                  color: item.status == MaterialStatus.completed
                      ? context.cs.primary
                      : c.accent,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: onOpenMaterial,
                    child: const Text('Buka Materi'),
                  ),
                  const SizedBox(width: 4),
                  TextButton.icon(
                    onPressed: onOpenQuiz,
                    icon: const Icon(Icons.quiz_rounded, size: 16),
                    label: Text(
                      item.bestQuizScore == null ? 'Kerjakan Quiz' : 'Ulangi Quiz',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
