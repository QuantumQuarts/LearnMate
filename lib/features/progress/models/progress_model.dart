// =====================================================================
// progress_model.dart — model ringkasan progres, grafik mingguan, &
// progres setiap materi.
// =====================================================================

import '../../materials/models/material_model.dart';
import '../../profile/models/activity_model.dart';

class MaterialProgressItem {
  const MaterialProgressItem({
    required this.material,
    required this.status,
    required this.progress,
    required this.completedLessons,
    required this.totalLessons,
    this.bestQuizScore,
  });

  final LearningMaterial material;
  final MaterialStatus status;
  final double progress;
  final int completedLessons;
  final int totalLessons;
  final int? bestQuizScore;
}

class DailyActivityBar {
  const DailyActivityBar({
    required this.dayLabel,
    required this.minutes,
    required this.isToday,
  });

  final String dayLabel;
  final int minutes;
  final bool isToday;
}

class LearningProgressSummary {
  const LearningProgressSummary({
    required this.completionRatio,
    required this.completedCount,
    required this.inProgressCount,
    required this.notStartedCount,
    required this.totalMaterials,
    required this.stats,
    required this.items,
    required this.weeklyActivity,
    required this.history,
  });

  final double completionRatio;
  final int completedCount;
  final int inProgressCount;
  final int notStartedCount;
  final int totalMaterials;
  final PersonalStats stats;
  final List<MaterialProgressItem> items;
  final List<DailyActivityBar> weeklyActivity;
  final List<LearningHistoryItem> history;

  int get completionPercent => (completionRatio * 100).round();
}
