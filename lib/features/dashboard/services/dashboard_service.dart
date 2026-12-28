// =====================================================================
// dashboard_service.dart — agregator data live untuk Learning Dashboard
// =====================================================================

import '../../materials/models/material_model.dart';
import '../../materials/services/material_service.dart';
import '../../profile/models/activity_model.dart';
import '../../profile/services/profile_service.dart';
import '../../schedule/models/schedule_model.dart';
import '../../schedule/services/schedule_service.dart';

class DashboardSnapshot {
  const DashboardSnapshot({
    required this.stats,
    required this.activeMaterial,
    required this.activeMaterialProgress,
    required this.latestMaterials,
    required this.upcomingSchedules,
    required this.recentHistory,
  });

  final PersonalStats stats;
  final LearningMaterial? activeMaterial;
  final double activeMaterialProgress;
  final List<LearningMaterial> latestMaterials;
  final List<StudySchedule> upcomingSchedules;
  final List<LearningHistoryItem> recentHistory;
}

class DashboardService {
  DashboardSnapshot snapshotFor(String? userId) {
    if (userId == null || userId.isEmpty) {
      return DashboardSnapshot(
        stats: const PersonalStats.empty(),
        activeMaterial: null,
        activeMaterialProgress: 0,
        latestMaterials: materialService.materials.take(4).toList(),
        upcomingSchedules: const [],
        recentHistory: const [],
      );
    }

    final active = materialService.activeMaterialFor(userId);
    return DashboardSnapshot(
      stats: profileService.statsFor(userId),
      activeMaterial: active,
      activeMaterialProgress:
          active == null ? 0 : materialService.progressRatioFor(userId, active.id),
      latestMaterials: materialService.materials.take(4).toList(),
      upcomingSchedules: scheduleService.upcomingFor(userId).take(2).toList(),
      recentHistory: profileService.historyFor(userId).take(3).toList(),
    );
  }
}

final dashboardService = DashboardService();
