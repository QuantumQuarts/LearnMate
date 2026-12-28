// =====================================================================
// profile_header.dart — avatar, nama, level, bio, dan tombol edit
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../shared/models/user_model.dart';
import '../models/activity_model.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.user,
    required this.stats,
    required this.onEdit,
  });

  final UserModel user;
  final PersonalStats stats;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;

    final nameBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          user.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.pageTitle(context, compact: true),
        ),
        const SizedBox(height: 2),
        Text(
          user.email,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.body(context),
        ),
      ],
    );

    final chips = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _InfoChip(icon: Icons.school_rounded, text: 'Level ${user.level.label}'),
        _InfoChip(
          icon: Icons.event_rounded,
          text: 'Bergabung ${Helpers.formatDate(user.joinedAt)}',
        ),
        _InfoChip(
          icon: Icons.local_fire_department_rounded,
          text: '${stats.streakDays} hari streak',
        ),
      ],
    );

    final bio = user.bio.trim().isEmpty
        ? null
        : Text(user.bio, style: AppTextStyles.body(context));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.cardColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        border: Border.all(color: c.cardBorder),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= 560;

          if (wide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Avatar(emoji: user.avatarEmoji),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      nameBlock,
                      const SizedBox(height: 12),
                      chips,
                      if (bio != null) ...[const SizedBox(height: 12), bio],
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                CustomButton(
                  label: 'Edit profil',
                  icon: Icons.edit_rounded,
                  outlined: true,
                  expand: false,
                  onPressed: onEdit,
                ),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _Avatar(emoji: user.avatarEmoji),
                  const SizedBox(width: 16),
                  Expanded(child: nameBlock),
                ],
              ),
              const SizedBox(height: 14),
              chips,
              if (bio != null) ...[const SizedBox(height: 12), bio],
              const SizedBox(height: 16),
              CustomButton(
                label: 'Edit profil',
                icon: Icons.edit_rounded,
                outlined: true,
                onPressed: onEdit,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.emoji});

  final String emoji;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 84,
      height: 84,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [context.cs.primary, context.cs.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Text(emoji, style: const TextStyle(fontSize: 40)),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c.badgeBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: context.tone),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(fontSize: 12, color: c.textPrimary)),
        ],
      ),
    );
  }
}
