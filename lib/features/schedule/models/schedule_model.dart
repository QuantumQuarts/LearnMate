// =====================================================================
// schedule_model.dart — model jadwal belajar & target belajar harian
// =====================================================================

import 'package:material_ui/material_ui.dart';

class StudySchedule {
  const StudySchedule({
    required this.id,
    required this.title,
    required this.materialId,
    required this.materialTitle,
    required this.date,
    required this.time,
    required this.durationMinutes,
    this.targetNote = '',
    this.reminderEnabled = true,
    this.completed = false,
  });

  final String id;
  final String title;
  final String materialId;
  final String materialTitle;
  final DateTime date;
  final TimeOfDay time;
  final int durationMinutes;
  final String targetNote;
  final bool reminderEnabled;
  final bool completed;

  DateTime get scheduledDateTime => DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );

  String get formattedTime {
    final hh = time.hour.toString().padLeft(2, '0');
    final mm = time.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  StudySchedule copyWith({
    String? title,
    String? materialId,
    String? materialTitle,
    DateTime? date,
    TimeOfDay? time,
    int? durationMinutes,
    String? targetNote,
    bool? reminderEnabled,
    bool? completed,
  }) {
    return StudySchedule(
      id: id,
      title: title ?? this.title,
      materialId: materialId ?? this.materialId,
      materialTitle: materialTitle ?? this.materialTitle,
      date: date ?? this.date,
      time: time ?? this.time,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      targetNote: targetNote ?? this.targetNote,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      completed: completed ?? this.completed,
    );
  }
}

class StudyTarget {
  const StudyTarget({
    required this.dailyMinutesGoal,
    required this.weeklySessionsGoal,
  });

  final int dailyMinutesGoal;
  final int weeklySessionsGoal;

  StudyTarget copyWith({
    int? dailyMinutesGoal,
    int? weeklySessionsGoal,
  }) {
    return StudyTarget(
      dailyMinutesGoal: dailyMinutesGoal ?? this.dailyMinutesGoal,
      weeklySessionsGoal: weeklySessionsGoal ?? this.weeklySessionsGoal,
    );
  }
}
