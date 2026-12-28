// =====================================================================
// auth_provider.dart — state sesi login (ChangeNotifier)
// Widget mendengarkan lewat ListenableBuilder / AnimatedBuilder.
// (Kalau nanti memakai package `provider`, kelas ini bisa dipakai apa
// adanya lewat ChangeNotifierProvider.)
// =====================================================================

import 'package:flutter/foundation.dart';

import '../../../shared/models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._service);

  final AuthService _service;

  UserModel? _currentUser;
  String? _rememberedEmail;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  /// Email yang diingat (fitur "Remember me"), dipakai mengisi form login.
  String? get rememberedEmail => _rememberedEmail;

  Future<void> login({
    required String email,
    required String password,
    required bool remember,
  }) async {
    final user = await _service.login(email: email, password: password);
    _currentUser = user;
    _rememberedEmail = remember ? user.email : null;
    notifyListeners();
  }

  /// Menyimpan akun baru ke "database", lalu langsung login.
  Future<void> register({
    required String name,
    required String email,
    required String password,
    required LearningLevel level,
  }) async {
    final user = await _service.register(
      name: name,
      email: email,
      password: password,
      level: level,
    );
    _currentUser = user;
    notifyListeners();
  }

  Future<void> updateProfile(UserModel updated) async {
    _currentUser = await _service.updateProfile(updated);
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}

final authProvider = AuthProvider(AuthService());
