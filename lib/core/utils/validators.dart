// =====================================================================
// validators.dart — validasi input untuk TextFormField.validator
// Mengembalikan null kalau valid, atau pesan error kalau tidak.
// =====================================================================

class Validators {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? _notEmpty(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? '$label wajib diisi' : null;

  static String? username(String? v) {
    final empty = _notEmpty(v, 'Username');
    if (empty != null) return empty;
    return v!.trim().length < 3 ? 'Username minimal 3 karakter' : null;
  }

  static String? displayName(String? v) {
    final empty = _notEmpty(v, 'Nama');
    if (empty != null) return empty;
    return v!.trim().length < 3 ? 'Nama minimal 3 karakter' : null;
  }

  static String? email(String? v) {
    final empty = _notEmpty(v, 'Email');
    if (empty != null) return empty;
    return _emailPattern.hasMatch(v!.trim()) ? null : 'Format email tidak valid';
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password wajib diisi';
    return v.length < 6 ? 'Password minimal 6 karakter' : null;
  }
}
