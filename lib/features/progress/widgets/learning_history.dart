// =====================================================================
// learning_history.dart — daftar riwayat pembelajaran + filter
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/section_card.dart';
import '../../profile/models/activity_model.dart';
import '../../profile/widgets/history_tile.dart';

enum _ProgressHistoryFilter { all, material, quiz }

class LearningHistorySection extends StatefulWidget {
  const LearningHistorySection({super.key, required this.history});

  final List<LearningHistoryItem> history;

  @override
  State<LearningHistorySection> createState() => _LearningHistorySectionState();
}

class _LearningHistorySectionState extends State<LearningHistorySection> {
  _ProgressHistoryFilter _filter = _ProgressHistoryFilter.all;

  String _label(_ProgressHistoryFilter f) => switch (f) {
        _ProgressHistoryFilter.all => 'Semua',
        _ProgressHistoryFilter.material => 'Materi',
        _ProgressHistoryFilter.quiz => 'Quiz',
      };

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    final filtered = widget.history.where((h) {
      return switch (_filter) {
        _ProgressHistoryFilter.all => true,
        _ProgressHistoryFilter.material => !h.isQuiz,
        _ProgressHistoryFilter.quiz => h.isQuiz,
      };
    }).toList();

    return SectionCard(
      title: 'Riwayat Pembelajaran',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final f in _ProgressHistoryFilter.values)
                ChoiceChip(
                  label: Text(_label(f)),
                  selected: _filter == f,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _filter = f),
                  backgroundColor: c.cardColor,
                  selectedColor: c.accent,
                  side: BorderSide(color: c.cardBorder),
                  labelStyle: TextStyle(
                    fontSize: 13,
                    fontWeight:
                        _filter == f ? FontWeight.w700 : FontWeight.w500,
                    color: _filter == f ? c.onAccent : c.textPrimary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (filtered.isEmpty)
            const EmptyState(
              icon: Icons.history_rounded,
              mono: '// belum ada riwayat pembelajaran',
              text:
                  'Selesaikan materi atau kerjakan quiz agar riwayat belajarmu terekam di sini.',
            )
          else
            Column(
              children: [
                for (final item in filtered.take(10))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: LearningHistoryTile(item: item),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
