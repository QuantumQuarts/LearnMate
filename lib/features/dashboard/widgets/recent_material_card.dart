// =====================================================================
// recent_material_card.dart — kartu satu materi terbaru di Dashboard
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../materials/models/material_model.dart';
import '../../materials/widgets/material_status.dart';

class RecentMaterialCard extends StatelessWidget {
  const RecentMaterialCard({
    super.key,
    required this.material,
    required this.status,
    required this.onTap,
  });

  final LearningMaterial material;
  final MaterialStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    return Material(
      color: c.cardColor,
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
                  color: context.cs.primary.withAlpha(40),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(material.icon, size: 20, color: context.tone),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      material.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.itemTitle(context),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      material.category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              MaterialStatusBadge(status: status, compact: true),
            ],
          ),
        ),
      ),
    );
  }
}
