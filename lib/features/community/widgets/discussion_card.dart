// =====================================================================
// discussion_card.dart — kartu ringkasan satu topik diskusi
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../models/discussion_model.dart';

class DiscussionCard extends StatelessWidget {
  const DiscussionCard({
    super.key,
    required this.post,
    required this.liked,
    required this.onTap,
    required this.onToggleLike,
  });

  final DiscussionPost post;
  final bool liked;
  final VoidCallback onTap;
  final VoidCallback onToggleLike;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;

    return Material(
      color: c.cardColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        side: BorderSide(color: c.cardBorder),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.badgeBg,
                      shape: BoxShape.circle,
                    ),
                    child: Text(post.authorAvatar,
                        style: const TextStyle(fontSize: 18)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.authorName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.itemTitle(context),
                        ),
                        Text(
                          Helpers.relativeDay(post.createdAt),
                          style: AppTextStyles.caption(context),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: c.accent.withAlpha(48),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      post.materialTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                post.title,
                style: AppTextStyles.sectionTitle(context),
              ),
              const SizedBox(height: 6),
              Text(
                post.body,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body(context),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: onToggleLike,
                    icon: Icon(
                      liked
                          ? Icons.thumb_up_rounded
                          : Icons.thumb_up_outlined,
                      size: 16,
                      color: liked ? c.highlight : c.textSecondary,
                    ),
                    label: Text(
                      '${post.likes}',
                      style: TextStyle(
                        color: liked ? c.highlight : c.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Badge(
                        label: Text('${post.comments.length}'),
                        isLabelVisible: post.comments.isNotEmpty,
                        child: Icon(Icons.chat_bubble_outline_rounded,
                            size: 18, color: c.textSecondary),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${post.comments.length} komentar',
                        style: AppTextStyles.caption(context),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    'Buka diskusi',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: context.tone,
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
