// =====================================================================
// app_constants.dart — konstanta yang dipakai banyak fitur
// =====================================================================

/// Kelas ukuran layar.
enum ScreenSize { mobile, tablet, desktop }

/// Breakpoint & ukuran (satu sumber kebenaran).
class Breakpoints {
  static const double tablet = 700; // lebar LAYAR mulai tablet
  static const double desktop = 1000; // lebar LAYAR mulai desktop
  static const double splitInner = 700; // lebar AREA KONTEN: dua kartu berdampingan
  static const double shortHeight = 500; // tinggi jendela di bawah ini = "pendek"

  static ScreenSize of(double width) {
    if (width >= desktop) return ScreenSize.desktop;
    if (width >= tablet) return ScreenSize.tablet;
    return ScreenSize.mobile;
  }
}

/// Tampilkan chip debug (lebar, orientasi, skala teks) di pojok layar.
const bool kShowScreenInfo = false;

class AppConstants {
  static const appName = 'LearnMate';

  /// Jumlah materi yang tersedia (dasar perhitungan progres).
  static const totalMaterials = 6;

  /// Pilihan avatar (emoji) di halaman edit profil.
  static const avatarOptions = ['🤖', '🚀', '🦊', '🐼', '🦉', '🌟'];

  static const bioMaxLength = 120;
}
