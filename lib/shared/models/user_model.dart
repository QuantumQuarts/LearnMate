// =====================================================================
// user_model.dart — data pengguna yang dipakai di seluruh aplikasi
// (password TIDAK disimpan di sini; itu urusan AuthService)
// =====================================================================

enum LearningLevel { pemula, menengah, lanjutan }

extension LearningLevelX on LearningLevel {
  String get label => switch (this) {
        LearningLevel.pemula => 'Pemula',
        LearningLevel.menengah => 'Menengah',
        LearningLevel.lanjutan => 'Lanjutan',
      };
}

class UserModel {
  final String id;
  final String name;
  final String email; // dipakai sebagai kunci login, tidak bisa diubah
  final LearningLevel level;
  final String bio;
  final String avatarEmoji;
  final DateTime joinedAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.level,
    required this.joinedAt,
    this.bio = '',
    this.avatarEmoji = '🤖',
  });

  UserModel copyWith({
    String? name,
    LearningLevel? level,
    String? bio,
    String? avatarEmoji,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email,
      level: level ?? this.level,
      joinedAt: joinedAt,
      bio: bio ?? this.bio,
      avatarEmoji: avatarEmoji ?? this.avatarEmoji,
    );
  }
}
