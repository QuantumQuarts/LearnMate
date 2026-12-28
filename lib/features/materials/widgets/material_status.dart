// =====================================================================
// material_status.dart — lencana status materi (Belum / Sedang / Selesai)
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../models/material_model.dart';

class MaterialStatusBadge extends StatelessWidget {
  const MaterialStatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  final MaterialStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    final cs = context.cs;

    final (Color bg, Color fg) = switch (status) {
      MaterialStatus.notStarted => (c.badgeBg, c.textSecondary),
      MaterialStatus.inProgress => (
          cs.secondary.withAlpha(65),
          Color.lerp(cs.secondary, c.textPrimary, 0.55)!,
        ),
      MaterialStatus.completed => (
          c.accent.withAlpha(65),
          context.tone,
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: compact ? 12 : 14, color: fg),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: TextStyle(
              fontSize: compact ? 11 : 12,
              fontWeight: status == MaterialStatus.notStarted
                  ? FontWeight.w500
                  : FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
