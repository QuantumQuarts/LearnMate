// =====================================================================
// schedule_service.dart — state jadwal belajar, target, & reminder lokal
// (simulasi front-end di memori, terpisah per userId).
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/utils/helpers.dart';
import '../../auth/services/auth_service.dart';
import '../models/schedule_model.dart';

class ScheduleService extends ChangeNotifier {
  ScheduleService() {
    _seedDemo();
  }

  final Map<String, List<StudySchedule>> _schedules = {};
  final Map<String, StudyTarget> _targets = {};
  int _counter = 1;

  void _seedDemo() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _schedules[AuthService.demoUserId] = [
      StudySchedule(
        id: 'sch-${_counter++}',
        title: 'Lanjutkan Modul Machine Learning',
        materialId: 'mat-ml',
        materialTitle: 'Pengantar Machine Learning',
        date: today,
        time: const TimeOfDay(hour: 19, minute: 30),
        durationMinutes: 45,
        targetNote: 'Selesaikan modul Train-Validation-Test Split.',
        reminderEnabled: true,
        completed: false,
      ),
      StudySchedule(
        id: 'sch-${_counter++}',
        title: 'Latihan Quiz Struktur Data',
        materialId: 'mat-dsa',
        materialTitle: 'Struktur Data & Algoritma',
        date: today.add(const Duration(days: 1)),
        time: const TimeOfDay(hour: 20, minute: 0),
        durationMinutes: 30,
        targetNote: 'Target skor minimal 90 untuk mengasah Big-O.',
        reminderEnabled: true,
        completed: false,
      ),
      StudySchedule(
        id: 'sch-${_counter++}',
        title: 'Mulai Dasar Pemrograman Web',
        materialId: 'mat-web',
        materialTitle: 'Pemrograman Web',
        date: today.add(const Duration(days: 2)),
        time: const TimeOfDay(hour: 18, minute: 30),
        durationMinutes: 60,
        targetNote: 'Pelajari HTML semantik & Flexbox.',
        reminderEnabled: false,
        completed: false,
      ),
    ];
    _targets[AuthService.demoUserId] = const StudyTarget(
      dailyMinutesGoal: 60,
      weeklySessionsGoal: 5,
    );
  }

  List<StudySchedule> schedulesFor(String userId) {
    final list = [...?_schedules[userId]];
    list.sort((a, b) => a.scheduledDateTime.compareTo(b.scheduledDateTime));
    return list;
  }

  List<StudySchedule> schedulesOnDay(String userId, DateTime day) {
    final target = Helpers.dayOnly(day);
    return schedulesFor(userId)
        .where((s) => Helpers.dayOnly(s.date) == target)
        .toList();
  }

  List<StudySchedule> upcomingFor(String userId) {
    final today = Helpers.dayOnly(DateTime.now());
    return schedulesFor(userId)
        .where((s) => !s.completed && !Helpers.dayOnly(s.date).isBefore(today))
        .toList();
  }

  int activeReminderCount(String userId) => schedulesFor(userId)
      .where((s) => s.reminderEnabled && !s.completed)
      .length;

  int completedSessionsThisWeek(String userId) {
    final today = Helpers.dayOnly(DateTime.now());
    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 7));
    return schedulesFor(userId).where((s) {
      final d = Helpers.dayOnly(s.date);
      return s.completed && !d.isBefore(weekStart) && d.isBefore(weekEnd);
    }).length;
  }

  int scheduledMinutesToday(String userId) {
    final today = DateTime.now();
    var sum = 0;
    for (final s in schedulesOnDay(userId, today)) {
      if (s.completed) sum += s.durationMinutes;
    }
    return sum;
  }

  Set<int> scheduledDaysInMonth(String userId, int year, int month) {
    final days = <int>{};
    for (final s in _schedules[userId] ?? const <StudySchedule>[]) {
      if (s.date.year == year && s.date.month == month) {
        days.add(s.date.day);
      }
    }
    return days;
  }

  StudyTarget targetFor(String userId) =>
      _targets[userId] ??
      const StudyTarget(dailyMinutesGoal: 45, weeklySessionsGoal: 4);

  void updateTarget(String userId, StudyTarget target) {
    _targets[userId] = target;
    notifyListeners();
  }

  StudySchedule addSchedule({
    required String userId,
    required String title,
    required String materialId,
    required String materialTitle,
    required DateTime date,
    required TimeOfDay time,
    required int durationMinutes,
    required String targetNote,
    required bool reminderEnabled,
  }) {
    final item = StudySchedule(
      id: 'sch-${_counter++}',
      title: title.trim(),
      materialId: materialId,
      materialTitle: materialTitle,
      date: DateTime(date.year, date.month, date.day),
      time: time,
      durationMinutes: durationMinutes,
      targetNote: targetNote.trim(),
      reminderEnabled: reminderEnabled,
    );
    _schedules.putIfAbsent(userId, () => []).add(item);
    notifyListeners();
    return item;
  }

  void toggleCompleted(String userId, String scheduleId) {
    final list = _schedules[userId];
    if (list == null) return;
    final i = list.indexWhere((s) => s.id == scheduleId);
    if (i < 0) return;
    list[i] = list[i].copyWith(completed: !list[i].completed);
    notifyListeners();
  }

  void toggleReminder(String userId, String scheduleId) {
    final list = _schedules[userId];
    if (list == null) return;
    final i = list.indexWhere((s) => s.id == scheduleId);
    if (i < 0) return;
    list[i] = list[i].copyWith(reminderEnabled: !list[i].reminderEnabled);
    notifyListeners();
  }

  void deleteSchedule(String userId, String scheduleId) {
    final list = _schedules[userId];
    if (list == null) return;
    list.removeWhere((s) => s.id == scheduleId);
    notifyListeners();
  }
}

final scheduleService = ScheduleService();
