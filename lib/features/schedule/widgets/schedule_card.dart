// =====================================================================
// schedule_card.dart — kartu satu sesi jadwal belajar + Switch reminder
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../models/schedule_model.dart';

class ScheduleCard extends StatelessWidget {
  const ScheduleCard({
    super.key,
    required this.schedule,
    required this.onToggleDone,
    required this.onToggleReminder,
    required this.onDelete,
    this.onOpenMaterial,
  });

  final StudySchedule schedule;
  final VoidCallback onToggleDone;
  final VoidCallback onToggleReminder;
  final VoidCallback onDelete;
  final VoidCallback? onOpenMaterial;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: schedule.completed ? c.emptyBg : c.cardColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusInner),
        border: Border.all(
          color: schedule.completed ? c.accent.withAlpha(130) : c.cardBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: schedule.completed,
                onChanged: (_) => onToggleDone(),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      schedule.title,
                      style: AppTextStyles.itemTitle(context).copyWith(
                        decoration: schedule.completed
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _SchedulePill(
                          icon: Icons.schedule_rounded,
                          text:
                              '${Helpers.formatDate(schedule.date)} · ${schedule.formattedTime}',
                        ),
                        _SchedulePill(
                          icon: Icons.timer_outlined,
                          text: Helpers.formatMinutes(schedule.durationMinutes),
                        ),
                        InkWell(
                          onTap: onOpenMaterial,
                          borderRadius: BorderRadius.circular(20),
                          child: _SchedulePill(
                            icon: Icons.menu_book_rounded,
                            text: schedule.materialTitle,
                            accent: true,
                          ),
                        ),
                      ],
                    ),
                    if (schedule.targetNote.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Target: ${schedule.targetNote}',
                        style: AppTextStyles.caption(context),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Hapus jadwal',
                onPressed: onDelete,
                icon: Icon(Icons.delete_outline_rounded,
                    size: 20, color: context.cs.error),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Divider(color: c.cardBorder, height: 12),
          Row(
            children: [
              Icon(
                schedule.reminderEnabled
                    ? Icons.notifications_active_rounded
                    : Icons.notifications_off_outlined,
                size: 18,
                color: schedule.reminderEnabled ? context.tone : c.textSecondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  schedule.reminderEnabled
                      ? 'Reminder lokal aktif (simulasi)'
                      : 'Reminder nonaktif',
                  style: AppTextStyles.caption(context),
                ),
              ),
              Switch(
                value: schedule.reminderEnabled,
                onChanged: (_) => onToggleReminder(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SchedulePill extends StatelessWidget {
  const _SchedulePill({
    required this.icon,
    required this.text,
    this.accent = false,
  });

  final IconData icon;
  final String text;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: accent ? c.accent.withAlpha(48) : c.badgeBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: accent ? context.tone : c.textSecondary),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: accent ? FontWeight.w600 : FontWeight.w500,
              color: accent ? c.textPrimary : c.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
