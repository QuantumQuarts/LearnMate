// =====================================================================
// learning_progress_card.dart — kartu progres belajar di Dashboard
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../profile/models/activity_model.dart';
import 'learning_cards.dart';

class LearningProgressCard extends StatelessWidget {
  const LearningProgressCard({
    super.key,
    required this.stats,
    required this.onOpenProgress,
  });

  final PersonalStats stats;
  final VoidCallback onOpenProgress;

  @override
  Widget build(BuildContext context) {
    return ProgressCard(stats: stats, onOpenProgress: onOpenProgress);
  }
}
