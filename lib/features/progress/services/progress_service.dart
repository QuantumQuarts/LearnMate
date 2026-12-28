// =====================================================================
// progress_service.dart — agregasi progres dari MaterialService,
// QuizService, dan ProfileService (tanpa duplikasi data).
// =====================================================================

import '../../../core/utils/helpers.dart';
import '../../materials/models/material_model.dart';
import '../../materials/services/material_service.dart';
import '../../profile/services/profile_service.dart';
import '../../quiz/services/quiz_service.dart';
import '../models/progress_model.dart';

class ProgressService {
  static const _dayLabels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

  LearningProgressSummary summaryFor(String userId) {
    final materials = materialService.materials;
    final history = profileService.historyFor(userId);
    final stats = profileService.statsFor(userId);

    var completed = 0;
    var inProgress = 0;
    var notStarted = 0;

    final items = <MaterialProgressItem>[];
    for (final m in materials) {
      final status = materialService.statusFor(userId, m.id);
      switch (status) {
        case MaterialStatus.completed:
          completed++;
        case MaterialStatus.inProgress:
          inProgress++;
        case MaterialStatus.notStarted:
          notStarted++;
      }

      final quiz = quizService.byMaterialId(m.id);
      final bestScore =
          quiz == null ? null : quizService.bestScoreFor(userId, quiz);

      items.add(
        MaterialProgressItem(
          material: m,
          status: status,
          progress: materialService.progressRatioFor(userId, m.id),
          completedLessons:
              materialService.completedLessonsFor(userId, m.id).length,
          totalLessons: m.lessons.length,
          bestQuizScore: bestScore,
        ),
      );
    }

    // Aktivitas 7 hari terakhir (menit per hari)
    final today = Helpers.dayOnly(DateTime.now());
    final minutesByDay = <DateTime, int>{};
    for (final h in history) {
      final d = Helpers.dayOnly(h.date);
      minutesByDay[d] = (minutesByDay[d] ?? 0) + h.minutes;
    }

    final weekly = <DailyActivityBar>[];
    for (var offset = 6; offset >= 0; offset--) {
      final day = today.subtract(Duration(days: offset));
      weekly.add(
        DailyActivityBar(
          dayLabel: _dayLabels[day.weekday - 1],
          minutes: minutesByDay[day] ?? 0,
          isToday: offset == 0,
        ),
      );
    }

    final total = materials.length;
    final ratio = total == 0 ? 0.0 : completed / total;

    return LearningProgressSummary(
      completionRatio: ratio,
      completedCount: completed,
      inProgressCount: inProgress,
      notStartedCount: notStarted,
      totalMaterials: total,
      stats: stats,
      items: items,
      weeklyActivity: weekly,
      history: history,
    );
  }
}

final progressService = ProgressService();
