// =====================================================================
// material_model.dart — model data materi pembelajaran & statusnya
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../shared/models/user_model.dart';

enum MaterialStatus { notStarted, inProgress, completed }

extension MaterialStatusX on MaterialStatus {
  String get label => switch (this) {
        MaterialStatus.notStarted => 'Belum',
        MaterialStatus.inProgress => 'Sedang',
        MaterialStatus.completed => 'Selesai',
      };

  IconData get icon => switch (this) {
        MaterialStatus.notStarted => Icons.radio_button_unchecked_rounded,
        MaterialStatus.inProgress => Icons.timelapse_rounded,
        MaterialStatus.completed => Icons.check_circle_rounded,
      };
}

class MaterialLesson {
  const MaterialLesson({
    required this.id,
    required this.title,
    required this.summary,
    required this.content,
    required this.durationMinutes,
  });

  final String id;
  final String title;
  final String summary;
  final String content;
  final int durationMinutes;
}

class LearningMaterial {
  const LearningMaterial({
    required this.id,
    required this.title,
    required this.category,
    required this.level,
    required this.summary,
    required this.description,
    required this.estimatedMinutes,
    required this.icon,
    required this.quizId,
    required this.lessons,
    required this.keyTakeaways,
  });

  final String id;
  final String title;
  final String category;
  final LearningLevel level;
  final String summary;
  final String description;
  final int estimatedMinutes;
  final IconData icon;
  final String quizId;
  final List<MaterialLesson> lessons;
  final List<String> keyTakeaways;
}
