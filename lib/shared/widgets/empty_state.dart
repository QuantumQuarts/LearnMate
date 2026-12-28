// =====================================================================
// empty_state.dart — tampilan "belum ada data"
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String mono;
  final String text;
  final Widget? action;

  const EmptyState({
    super.key,
    required this.icon,
    required this.mono,
    required this.text,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      decoration: BoxDecoration(
        color: c.emptyBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusInner),
        border: Border.all(color: c.cardBorder),
      ),
      child: Column(
        children: [
          Icon(icon, size: 30, color: context.tone),
          const SizedBox(height: 10),
          Text(
            mono,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 13,
              color: context.tone,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(color: c.textSecondary, fontSize: 14),
          ),
          if (action != null) ...[const SizedBox(height: 14), action!],
        ],
      ),
    );
  }
}
