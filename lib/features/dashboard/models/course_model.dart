// =====================================================================
// course_model.dart — data materi (dummy, UI only)
// =====================================================================

import 'package:material_ui/material_ui.dart';

class Course {
  final String title;
  final String category;
  final IconData icon;
  const Course(this.title, this.category, this.icon);
}

/// Judul harus sama dengan judul materi di riwayat belajar (ProfileService),
/// supaya status "Selesai" di kartu materi bisa dicocokkan.
const latestCourses = <Course>[
  Course('Struktur Data & Algoritma', 'Fundamental', Icons.account_tree_rounded),
  Course('Basis Data & SQL', 'Data', Icons.storage_rounded),
  Course('Jaringan Komputer', 'Infrastruktur', Icons.lan_rounded),
  Course('Pengantar Machine Learning', 'Kecerdasan Buatan', Icons.psychology_rounded),
];
