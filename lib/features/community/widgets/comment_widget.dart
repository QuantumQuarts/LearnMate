// =====================================================================
// comment_widget.dart — satu item komentar dalam halaman detail diskusi
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../models/discussion_model.dart';

class CommentWidget extends StatelessWidget {
  const CommentWidget({
    super.key,
    required this.comment,
    required this.canDelete,
    this.onDelete,
  });

  final DiscussionComment comment;
  final bool canDelete;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.emptyBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusInner),
        border: Border.all(color: c.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.badgeBg,
                  shape: BoxShape.circle,
                ),
                child: Text(comment.authorAvatar,
                    style: const TextStyle(fontSize: 15)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      comment.authorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.itemTitle(context),
                    ),
                    Text(
                      Helpers.relativeDay(comment.createdAt),
                      style: AppTextStyles.caption(context),
                    ),
                  ],
                ),
              ),
              if (canDelete && onDelete != null)
                IconButton(
                  tooltip: 'Hapus komentar',
                  onPressed: onDelete,
                  icon: Icon(Icons.delete_outline_rounded,
                      size: 18, color: context.cs.error),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            comment.content,
            style: TextStyle(
              fontSize: 14,
              height: 1.45,
              color: c.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
