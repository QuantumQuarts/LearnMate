// =====================================================================
// profile_service.dart — riwayat belajar per pengguna (di memori)
// Akun demo diberi riwayat contoh; akun baru mulai kosong. Tombol
// "Tambah contoh" di halaman profil memanggil addSampleActivity() untuk
// mensimulasikan aktivitas, sehingga statistik & badge ikut berubah.
// =====================================================================

import 'package:flutter/foundation.dart';

import '../../auth/services/auth_service.dart';
import '../models/achievement_model.dart';
import '../models/activity_model.dart';

/// Gabungan data yang ditampilkan di halaman profil.
class ProfileData {
  final PersonalStats stats;
  final List<Achievement> achievements;
  final List<LearningHistoryItem> history;

  const ProfileData({
    required this.stats,
    required this.achievements,
    required this.history,
  });
}

class _Sample {
  const _Sample(this.title, this.category, this.type, this.minutes, [this.score]);

  final String title;
  final String category;
  final ActivityType type;
  final int minutes;
  final int? score;
}

class ProfileService extends ChangeNotifier {
  ProfileService() {
    _seedDemo();
  }

  // Urutan contoh aktivitas: materi dan kuis bergantian.
  static const _pool = <_Sample>[
    _Sample('Struktur Data & Algoritma', 'Fundamental', ActivityType.material, 45),
    _Sample('Quiz Struktur Data', 'Fundamental', ActivityType.quiz, 20, 85),
    _Sample('Basis Data & SQL', 'Data', ActivityType.material, 50),
    _Sample('Quiz SQL', 'Data', ActivityType.quiz, 25, 90),
    _Sample('Jaringan Komputer', 'Infrastruktur', ActivityType.material, 40),
    _Sample('Quiz Jaringan', 'Infrastruktur', ActivityType.quiz, 15, 80),
    _Sample('Pengantar Machine Learning', 'Kecerdasan Buatan', ActivityType.material, 60),
    _Sample('Quiz Machine Learning', 'Kecerdasan Buatan', ActivityType.quiz, 30, 75),
    _Sample('Pemrograman Web', 'Pengembangan', ActivityType.material, 55),
    _Sample('Sistem Operasi', 'Fundamental', ActivityType.material, 50),
  ];

  final Map<String, List<LearningHistoryItem>> _history = {};
  int _counter = 0;

  LearningHistoryItem _entry(_Sample s, DateTime date) => LearningHistoryItem(
        id: 'h-${_counter++}',
        title: s.title,
        category: s.category,
        type: s.type,
        date: date,
        minutes: s.minutes,
        score: s.score,
      );

  void _seedDemo() {
    final now = DateTime.now();
    final list = _history.putIfAbsent(AuthService.demoUserId, () => []);
    // 5 hari berturut-turut: 4 hari lalu ... hari ini
    for (var i = 0; i < 5; i++) {
      list.add(_entry(_pool[i], now.subtract(Duration(days: 4 - i))));
    }
  }

  /// Terbaru di atas.
  List<LearningHistoryItem> historyFor(String userId) {
    final list = [...?_history[userId]];
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  PersonalStats statsFor(String userId) =>
      PersonalStats.fromHistory(_history[userId] ?? const []);

  List<Achievement> achievementsFor(String userId) =>
      AchievementCatalog.build(statsFor(userId));

  ProfileData snapshotFor(String userId) => ProfileData(
        stats: statsFor(userId),
        achievements: achievementsFor(userId),
        history: historyFor(userId),
      );

  /// Simulasi pengambilan data dari server (ada jeda, supaya state
  /// loading di halaman profil terlihat).
  Future<ProfileData> load(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return snapshotFor(userId);
  }

  /// Cek apakah pengguna sudah menyelesaikan materi dengan judul tertentu.
  bool hasCompletedMaterial(String userId, String materialTitle) {
    final list = _history[userId];
    if (list == null) return false;
    return list.any((h) => !h.isQuiz && h.title == materialTitle);
  }

  /// Nilai kuis terbaru untuk materi/kuis tertentu (atau null jika belum).
  int? latestQuizScore(String userId, String quizTitle) {
    final list = historyFor(userId);
    for (final h in list) {
      if (h.isQuiz && h.title == quizTitle) return h.score;
    }
    return null;
  }

  /// Catat penyelesaian materi nyata. Mengembalikan badge yang BARU terbuka.
  List<Achievement> recordMaterialCompleted({
    required String userId,
    required String title,
    required String category,
    required int minutes,
  }) {
    final before = _unlockedIds(userId);
    final list = _history.putIfAbsent(userId, () => []);
    list.add(
      LearningHistoryItem(
        id: 'h-${_counter++}',
        title: title,
        category: category,
        type: ActivityType.material,
        date: DateTime.now(),
        minutes: minutes,
      ),
    );
    notifyListeners();
    return _newlyUnlocked(userId, before);
  }

  /// Catat hasil kuis nyata. Mengembalikan badge yang BARU terbuka.
  List<Achievement> recordQuizCompleted({
    required String userId,
    required String title,
    required String category,
    required int minutes,
    required int score,
  }) {
    final before = _unlockedIds(userId);
    final list = _history.putIfAbsent(userId, () => []);
    list.add(
      LearningHistoryItem(
        id: 'h-${_counter++}',
        title: title,
        category: category,
        type: ActivityType.quiz,
        date: DateTime.now(),
        minutes: minutes,
        score: score,
      ),
    );
    notifyListeners();
    return _newlyUnlocked(userId, before);
  }

  /// Menambah satu aktivitas contoh. Mengembalikan badge yang BARU terbuka.
  List<Achievement> addSampleActivity(String userId) {
    final before = _unlockedIds(userId);

    final list = _history.putIfAbsent(userId, () => []);
    final sample = _pool[list.length % _pool.length];
    list.add(_entry(sample, DateTime.now()));
    notifyListeners();

    return _newlyUnlocked(userId, before);
  }

  Set<String> _unlockedIds(String userId) => {
        for (final a in achievementsFor(userId))
          if (a.unlocked) a.id,
      };

  List<Achievement> _newlyUnlocked(String userId, Set<String> before) =>
      achievementsFor(userId)
          .where((a) => a.unlocked && !before.contains(a.id))
          .toList();
}

final profileService = ProfileService();
