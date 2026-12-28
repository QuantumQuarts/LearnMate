// =====================================================================
// activity_model.dart — riwayat belajar & statistik pribadi
// Statistik TIDAK disimpan; selalu dihitung dari riwayat, jadi tidak
// mungkin tidak sinkron.
// =====================================================================

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/helpers.dart';

enum ActivityType { material, quiz }

class LearningHistoryItem {
  final String id;
  final String title;
  final String category;
  final ActivityType type;
  final DateTime date;
  final int minutes;

  /// Nilai 0-100, hanya untuk kuis.
  final int? score;

  const LearningHistoryItem({
    required this.id,
    required this.title,
    required this.category,
    required this.type,
    required this.date,
    required this.minutes,
    this.score,
  });

  bool get isQuiz => type == ActivityType.quiz;
}

class PersonalStats {
  final int completedMaterials;
  final int totalMaterials;
  final int quizzesTaken;
  final double averageScore;
  final int studyMinutes;
  final int streakDays;

  const PersonalStats({
    required this.completedMaterials,
    required this.totalMaterials,
    required this.quizzesTaken,
    required this.averageScore,
    required this.studyMinutes,
    required this.streakDays,
  });

  /// Belum ada aktivitas sama sekali.
  const PersonalStats.empty()
      : completedMaterials = 0,
        totalMaterials = AppConstants.totalMaterials,
        quizzesTaken = 0,
        averageScore = 0,
        studyMinutes = 0,
        streakDays = 0;

  /// 0.0 - 1.0
  double get materialProgress =>
      totalMaterials == 0 ? 0 : completedMaterials / totalMaterials;

  String get averageScoreLabel =>
      quizzesTaken == 0 ? '-' : '${averageScore.round()}%';

  factory PersonalStats.fromHistory(
    List<LearningHistoryItem> history, {
    DateTime? now,
  }) {
    final materialTitles = <String>{}; // materi yang sama dihitung sekali
    final activeDays = <DateTime>{};
    var quizzes = 0;
    var scoreSum = 0;
    var minutes = 0;

    for (final h in history) {
      minutes += h.minutes;
      activeDays.add(Helpers.dayOnly(h.date));
      if (h.isQuiz) {
        quizzes++;
        scoreSum += h.score ?? 0;
      } else {
        materialTitles.add(h.title);
      }
    }

    // Streak = hari beruntun yang ada aktivitas, dihitung mundur dari hari
    // ini (atau kemarin, kalau hari ini belum belajar).
    final today = Helpers.dayOnly(now ?? DateTime.now());
    var cursor = activeDays.contains(today)
        ? today
        : today.subtract(const Duration(days: 1));
    var streak = 0;
    while (activeDays.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    final done = materialTitles.length > AppConstants.totalMaterials
        ? AppConstants.totalMaterials
        : materialTitles.length;

    return PersonalStats(
      completedMaterials: done,
      totalMaterials: AppConstants.totalMaterials,
      quizzesTaken: quizzes,
      averageScore: quizzes == 0 ? 0 : scoreSum / quizzes,
      studyMinutes: minutes,
      streakDays: streak,
    );
  }
}
