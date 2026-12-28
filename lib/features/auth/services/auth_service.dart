// =====================================================================
// auth_service.dart — "database" dummy di memori + logika login/sign up
// Data hilang saat aplikasi ditutup. Untuk data permanen, ganti isi
// kelas ini dengan shared_preferences / SQLite / API; kelas lain tidak
// perlu diubah.
// =====================================================================

import '../../../shared/models/user_model.dart';

/// Error yang pesannya boleh langsung ditampilkan ke pengguna.
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

/// Satu baris di tabel user: profil + password.
class _StoredUser {
  _StoredUser(this.profile, this.password);

  UserModel profile;

  // DUMMY: password disimpan apa adanya. Di aplikasi nyata WAJIB di-hash
  // dan diverifikasi di server.
  final String password;
}

class AuthService {
  AuthService() {
    _table[_key(demoEmail)] = _StoredUser(
      UserModel(
        id: demoUserId,
        name: 'Demo Learner',
        email: demoEmail,
        level: LearningLevel.pemula,
        bio: 'Lagi semangat belajar ngoding, satu materi setiap hari.',
        avatarEmoji: '🚀',
        joinedAt: DateTime.now().subtract(const Duration(days: 30)),
      ),
      demoPassword,
    );
  }

  static const demoUserId = 'u-demo';
  static const demoEmail = 'demo@learnmate.id';
  static const demoPassword = 'demo1234';

  final Map<String, _StoredUser> _table = {};
  int _nextId = 1;

  static String _key(String email) => email.trim().toLowerCase();

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    await _fakeNetwork();

    final stored = _table[_key(email)];
    if (stored == null) {
      throw const AuthException('Email belum terdaftar. Silakan Sign Up dulu.');
    }
    if (stored.password != password) {
      throw const AuthException('Password salah. Coba lagi.');
    }
    return stored.profile;
  }

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required LearningLevel level,
  }) async {
    await _fakeNetwork();

    if (_table.containsKey(_key(email))) {
      throw const AuthException('Email sudah terdaftar. Silakan login.');
    }

    final profile = UserModel(
      id: 'u-${_nextId++}',
      name: name.trim(),
      email: email.trim(),
      level: level,
      joinedAt: DateTime.now(),
    );
    _table[_key(email)] = _StoredUser(profile, password);
    return profile;
  }

  Future<UserModel> updateProfile(UserModel updated) async {
    await _fakeNetwork(const Duration(milliseconds: 500));

    final stored = _table[_key(updated.email)];
    if (stored == null) {
      throw const AuthException('Akun tidak ditemukan.');
    }
    stored.profile = updated;
    return updated;
  }

  // Simulasi jeda jaringan supaya indikator loading terlihat.
  Future<void> _fakeNetwork([
    Duration delay = const Duration(milliseconds: 900),
  ]) =>
      Future<void>.delayed(delay);
}
