// =====================================================================
// activity_summary.dart — ringkasan aktivitas terbaru di Dashboard
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/section_card.dart';
import '../../profile/models/activity_model.dart';
import '../../profile/widgets/history_tile.dart';

class ActivitySummary extends StatelessWidget {
  const ActivitySummary({
    super.key,
    required this.history,
    required this.onViewAll,
  });

  final List<LearningHistoryItem> history;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Ringkasan aktivitas',
      trailing: history.isEmpty
          ? null
          : TextButton(
              onPressed: onViewAll,
              style: TextButton.styleFrom(foregroundColor: context.tone),
              child: const Text('Lihat riwayat'),
            ),
      child: history.isEmpty
          ? const EmptyState(
              icon: Icons.code_rounded,
              mono: '// belum ada aktivitas',
              text: 'Yuk mulai belajar!',
            )
          : Column(
              children: [
                for (final item in history)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: LearningHistoryTile(item: item),
                  ),
              ],
            ),
    );
  }
}
