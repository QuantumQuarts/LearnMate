// =====================================================================
// helpers.dart — ScreenInfo, tanggal, dan fungsi bantu kecil
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';

/// Pindah ke tab/halaman lain di dalam shell, mis. onNavigate('/profile').
typedef NavigateTo = void Function(String route);

/// Satu objek yang merangkum semua fakta layar dari tiga sumber:
/// LayoutBuilder (width), MediaQuery (window), OrientationBuilder.
class ScreenInfo {
  final double width; // lebar area tersedia (LayoutBuilder)
  final Size window; // ukuran jendela penuh (MediaQuery.sizeOf)
  final Orientation orientation; // portrait / landscape
  final ScreenSize size; // mobile / tablet / desktop

  ScreenInfo({
    required this.width,
    required this.window,
    required this.orientation,
  }) : size = Breakpoints.of(width);

  bool get isLandscape => orientation == Orientation.landscape;

  /// Mode padat: landscape DAN tinggi jendela pendek (HP miring).
  bool get isDense => isLandscape && window.height < Breakpoints.shortHeight;
}

class Helpers {
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  /// Hanya tanggalnya (jam dibuang). Memakai UTC supaya selisih hari tidak
  /// terganggu pergantian jam musim panas.
  static DateTime dayOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  /// 13 Des 2026
  static String formatDate(DateTime d) =>
      '${d.day} ${_months[d.month - 1]} ${d.year}';

  /// Hari ini / Kemarin / 3 hari lalu / 13 Des 2026
  static String relativeDay(DateTime date, {DateTime? now}) {
    final today = dayOnly(now ?? DateTime.now());
    final diff = today.difference(dayOnly(date)).inDays;
    if (diff <= 0) return 'Hari ini';
    if (diff == 1) return 'Kemarin';
    if (diff < 7) return '$diff hari lalu';
    return formatDate(date);
  }

  /// 45 mnt / 2 jam / 3 jam 5 mnt
  static String formatMinutes(int minutes) {
    if (minutes < 60) return '$minutes mnt';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? '$h jam' : '$h jam $m mnt';
  }

  static String firstName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return trimmed;
    return trimmed.split(RegExp(r'\s+')).first;
  }
}
