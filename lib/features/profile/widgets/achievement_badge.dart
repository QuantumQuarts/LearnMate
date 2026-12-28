// =====================================================================
// achievement_badge.dart — kartu badge + sheet detail
// Terbuka: ikon berwarna + tepi menyala. Terkunci: ikon abu + progres.
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../models/achievement_model.dart';

class AchievementBadge extends StatelessWidget {
  const AchievementBadge({
    super.key,
    required this.achievement,
    required this.onTap,
  });

  final Achievement achievement;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    final a = achievement;

    return Semantics(
      button: true,
      label: '${a.title}, ${a.unlocked ? 'terbuka' : 'terkunci'}, ${a.progressLabel}',
      child: Material(
        color: c.cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusInner),
          side: BorderSide(
            color: a.unlocked ? c.highlight.withAlpha(150) : c.cardBorder,
            width: a.unlocked ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _BadgeIcon(achievement: a, size: 44),
                    const Spacer(),
                    if (!a.unlocked)
                      Icon(Icons.lock_rounded,
                          size: 16, color: c.textSecondary),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  a.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.itemTitle(context),
                ),
                const SizedBox(height: 2),
                Text(
                  a.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption(context),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: a.ratio,
                    minHeight: 6,
                    backgroundColor: c.badgeBg,
                    color: a.unlocked ? c.highlight : c.accent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(a.progressLabel, style: AppTextStyles.caption(context)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BadgeIcon extends StatelessWidget {
  const _BadgeIcon({required this.achievement, required this.size});

  final Achievement achievement;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    final unlocked = achievement.unlocked;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: unlocked
            ? LinearGradient(
                colors: [context.cs.primary, c.highlight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: unlocked ? null : c.badgeBg,
        boxShadow: unlocked
            ? [BoxShadow(color: c.highlight.withAlpha(90), blurRadius: 12)]
            : null,
      ),
      child: Icon(
        achievement.icon,
        size: size * 0.5,
        color: unlocked ? Colors.white : c.textSecondary,
      ),
    );
  }
}

/// Detail badge dalam bottom sheet.
void showAchievementDetail(BuildContext context, Achievement a) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      final c = sheetContext.cc;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _BadgeIcon(achievement: a, size: 72),
              const SizedBox(height: 14),
              Text(
                a.title,
                textAlign: TextAlign.center,
                style: AppTextStyles.pageTitle(sheetContext, compact: true),
              ),
              const SizedBox(height: 6),
              Text(
                a.description,
                textAlign: TextAlign.center,
                style: AppTextStyles.body(sheetContext),
              ),
              const SizedBox(height: 18),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: a.ratio,
                  minHeight: 10,
                  backgroundColor: c.badgeBg,
                  color: a.unlocked ? c.highlight : c.accent,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                a.unlocked
                    ? 'Terbuka 🎉  ·  ${a.progressLabel}'
                    : 'Terkunci  ·  ${a.progressLabel}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
