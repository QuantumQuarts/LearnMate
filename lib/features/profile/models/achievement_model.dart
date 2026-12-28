// =====================================================================
// achievement_model.dart — achievement / badge
// Daftar badge dibangun dari statistik; status terbuka/terkunci
// dihitung otomatis (progress >= target).
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import 'activity_model.dart';

class Achievement {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final int target;
  final int progress;
  final String unit;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.target,
    required this.progress,
    required this.unit,
  });

  bool get unlocked => progress >= target;

  /// Progres yang ditampilkan, tidak melebihi target.
  int get shownProgress => progress > target ? target : progress;

  /// 0.0 - 1.0
  double get ratio => target == 0 ? 1 : shownProgress / target;

  String get progressLabel => '$shownProgress/$target $unit';
}

class AchievementCatalog {
  static List<Achievement> build(PersonalStats s) {
    return [
      Achievement(
        id: 'first_step',
        title: 'Langkah Pertama',
        description: 'Selesaikan 1 materi pertamamu.',
        icon: Icons.flag_rounded,
        target: 1,
        progress: s.completedMaterials,
        unit: 'materi',
      ),
      Achievement(
        id: 'bookworm',
        title: 'Kutu Buku',
        description: 'Selesaikan 3 materi.',
        icon: Icons.auto_stories_rounded,
        target: 3,
        progress: s.completedMaterials,
        unit: 'materi',
      ),
      Achievement(
        id: 'graduate',
        title: 'Tamat Belajar',
        description: 'Selesaikan semua materi yang tersedia.',
        icon: Icons.school_rounded,
        target: AppConstants.totalMaterials,
        progress: s.completedMaterials,
        unit: 'materi',
      ),
      Achievement(
        id: 'quiz_starter',
        title: 'Penantang Kuis',
        description: 'Ikuti kuis pertamamu.',
        icon: Icons.quiz_rounded,
        target: 1,
        progress: s.quizzesTaken,
        unit: 'kuis',
      ),
      Achievement(
        id: 'quiz_master',
        title: 'Jagoan Kuis',
        description: 'Ikuti 3 kuis.',
        icon: Icons.emoji_events_rounded,
        target: 3,
        progress: s.quizzesTaken,
        unit: 'kuis',
      ),
      Achievement(
        id: 'good_score',
        title: 'Nilai Bagus',
        description: 'Capai rata-rata nilai kuis 80.',
        icon: Icons.stars_rounded,
        target: 80,
        progress: s.quizzesTaken == 0 ? 0 : s.averageScore.round(),
        unit: 'poin',
      ),
      Achievement(
        id: 'streak',
        title: 'Api Semangat',
        description: 'Belajar 3 hari berturut-turut.',
        icon: Icons.local_fire_department_rounded,
        target: 3,
        progress: s.streakDays,
        unit: 'hari',
      ),
      Achievement(
        id: 'marathon',
        title: 'Maraton Belajar',
        description: 'Kumpulkan 120 menit waktu belajar.',
        icon: Icons.timer_rounded,
        target: 120,
        progress: s.studyMinutes,
        unit: 'menit',
      ),
    ];
  }
}
