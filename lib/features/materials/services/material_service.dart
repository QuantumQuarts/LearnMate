// =====================================================================
// material_service.dart — katalog materi lokal + state status per user
// Terintegrasi dengan ProfileService sehingga menyelesaikan materi
// langsung memperbarui progres, riwayat, statistik, dan achievement.
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../shared/models/user_model.dart';
import '../../auth/services/auth_service.dart';
import '../../profile/models/achievement_model.dart';
import '../../profile/services/profile_service.dart';
import '../models/material_model.dart';

class _UserMaterialState {
  _UserMaterialState({
    this.status = MaterialStatus.notStarted,
    Set<String>? completedLessons,
  }) : completedLessons = completedLessons ?? <String>{};

  MaterialStatus status;
  final Set<String> completedLessons;
}

class MaterialService extends ChangeNotifier {
  MaterialService() {
    _seedDemoProgress();
  }

  static const List<LearningMaterial> catalog = [
    LearningMaterial(
      id: 'mat-dsa',
      title: 'Struktur Data & Algoritma',
      category: 'Fundamental',
      level: LearningLevel.pemula,
      summary: 'Pelajari array, linked list, stack, queue, tree, dan analisis kompleksitas.',
      description:
          'Materi ini membangun fondasi pemecahan masalah komputasional. Kamu akan memahami cara memilih struktur data yang tepat agar kode efisien dalam waktu dan memori.',
      estimatedMinutes: 45,
      icon: Icons.account_tree_rounded,
      quizId: 'quiz-dsa',
      lessons: [
        MaterialLesson(
          id: 'dsa-1',
          title: 'Pengenalan Kompleksitas Big-O',
          summary: 'Mengukur efisiensi waktu dan ruang pada algoritma.',
          content:
              'Notasi Big-O menggambarkan bagaimana waktu eksekusi atau kebutuhan memori bertambah seiring ukuran input (n). Contoh umum meliputi O(1) konstan, O(log n) logaritmik seperti binary search, O(n) linear, dan O(n²) kuadratik pada nested loop.',
          durationMinutes: 15,
        ),
        MaterialLesson(
          id: 'dsa-2',
          title: 'Array, List, Stack & Queue',
          summary: 'Struktur data linear dan kasus penggunaannya sehari-hari.',
          content:
              'Stack bekerja dengan prinsip LIFO (Last-In First-Out), ideal untuk fitur undo/redo dan call stack. Queue bekerja dengan prinsip FIFO (First-In First-Out), cocok untuk antrean tugas dan Breadth-First Search (BFS).',
          durationMinutes: 15,
        ),
        MaterialLesson(
          id: 'dsa-3',
          title: 'Tree, Hash Map & Pencarian Cepat',
          summary: 'Menyimpan data hierarkis dan akses O(1) dengan hash table.',
          content:
              'Hash Map memetakan kunci ke nilai dengan rata-rata waktu pencarian O(1). Sementara Binary Search Tree (BST) menjaga data terurut sehingga pencarian, penyisipan, dan traversal terurut tetap cepat.',
          durationMinutes: 15,
        ),
      ],
      keyTakeaways: [
        'Gunakan notasi Big-O untuk membandingkan performa algoritma.',
        'Pilih Stack (LIFO) atau Queue (FIFO) sesuai urutan pemrosesan data.',
        'Manfaatkan Hash Map untuk pencarian cepat berdasarkan kunci.',
      ],
    ),
    LearningMaterial(
      id: 'mat-sql',
      title: 'Basis Data & SQL',
      category: 'Data',
      level: LearningLevel.pemula,
      summary: 'Desain tabel relasional, relasi primary/foreign key, serta query SELECT & JOIN.',
      description:
          'Pahami cara merancang skema basis data relasional yang bersih tanpa duplikasi berlebihan, serta menulis query SQL untuk membaca, memfilter, dan menggabungkan data.',
      estimatedMinutes: 50,
      icon: Icons.storage_rounded,
      quizId: 'quiz-sql',
      lessons: [
        MaterialLesson(
          id: 'sql-1',
          title: 'Model Relasional & Normalisasi',
          summary: 'Primary key, foreign key, dan aturan 1NF–3NF.',
          content:
              'Basis data relasional menyimpan data dalam tabel baris dan kolom. Primary key mengidentifikasi setiap baris secara unik, sedangkan foreign key menghubungkan baris ke tabel lain agar integritas data terjaga.',
          durationMinutes: 15,
        ),
        MaterialLesson(
          id: 'sql-2',
          title: 'Query SELECT, WHERE & ORDER BY',
          summary: 'Menyaring dan mengurutkan data dengan tepat.',
          content:
              'Perintah SELECT mengambil kolom tertentu, WHERE menyaring baris berdasarkan kondisi logika, dan ORDER BY mengurutkan hasil secara ASC atau DESC. Gunakan LIMIT untuk membatasi jumlah baris.',
          durationMinutes: 15,
        ),
        MaterialLesson(
          id: 'sql-3',
          title: 'JOIN & Agregasi GROUP BY',
          summary: 'Menggabungkan banyak tabel dan menghitung ringkasan.',
          content:
              'INNER JOIN hanya mengembalikan data yang cocok di kedua tabel, sementara LEFT JOIN mempertahankan semua baris tabel kiri. Fungsi agregat seperti COUNT, AVG, dan SUM sering dipadukan dengan GROUP BY dan HAVING.',
          durationMinutes: 20,
        ),
      ],
      keyTakeaways: [
        'Selalu tentukan Primary Key yang unik pada setiap tabel.',
        'Gunakan INNER JOIN dan LEFT JOIN sesuai kebutuhan relasi data.',
        'Pakai GROUP BY dan HAVING untuk analisis agregasi.',
      ],
    ),
    LearningMaterial(
      id: 'mat-net',
      title: 'Jaringan Komputer',
      category: 'Infrastruktur',
      level: LearningLevel.menengah,
      summary: 'Model OSI/TCP-IP, alamat IP, DNS, HTTP/HTTPS, dan keamanan koneksi dasar.',
      description:
          'Ketahui bagaimana perangkat saling bertukar data di internet mulai dari lapisan fisik hingga aplikasi web modern menggunakan HTTP/HTTPS.',
      estimatedMinutes: 40,
      icon: Icons.lan_rounded,
      quizId: 'quiz-net',
      lessons: [
        MaterialLesson(
          id: 'net-1',
          title: 'Lapisan TCP/IP & Model OSI',
          summary: 'Memahami pembagian tanggung jawab pengiriman paket.',
          content:
              'Model TCP/IP membagi komunikasi jaringan menjadi 4 lapisan utama: Network Access, Internet (IP), Transport (TCP/UDP), dan Application (HTTP, DNS, SMTP).',
          durationMinutes: 12,
        ),
        MaterialLesson(
          id: 'net-2',
          title: 'TCP vs UDP & Port Jaringan',
          summary: 'Perbedaan koneksi andal dan pengiriman cepat tanpa handshake.',
          content:
              'TCP menjamin urutan dan keutuhan paket melalui three-way handshake, cocok untuk web dan email. UDP lebih ringan tanpa jaminan pengiriman ulang, ideal untuk streaming dan game real-time.',
          durationMinutes: 14,
        ),
        MaterialLesson(
          id: 'net-3',
          title: 'DNS, HTTP & Enkripsi HTTPS',
          summary: 'Resolusi nama domain dan perlindungan data dengan TLS.',
          content:
              'DNS menerjemahkan nama domain seperti learnmate.id menjadi alamat IP. HTTPS menambahkan lapisan enkripsi TLS di atas HTTP untuk mencegah penyadapan dan manipulasi data di perjalanan.',
          durationMinutes: 14,
        ),
      ],
      keyTakeaways: [
        'TCP mengutamakan keandalan; UDP mengutamakan latensi rendah.',
        'DNS memetakan nama domain ke alamat IP.',
        'HTTPS menggunakan TLS untuk menjaga kerahasiaan dan integritas data.',
      ],
    ),
    LearningMaterial(
      id: 'mat-ml',
      title: 'Pengantar Machine Learning',
      category: 'Kecerdasan Buatan',
      level: LearningLevel.menengah,
      summary: 'Konsep supervised vs unsupervised learning, fitur, evaluasi model, dan overfitting.',
      description:
          'Pelajari alur kerja machine learning dari persiapan dataset, pelatihan model regresi dan klasifikasi, hingga mengevaluasi akurasi dan generalisasi model.',
      estimatedMinutes: 60,
      icon: Icons.psychology_rounded,
      quizId: 'quiz-ml',
      lessons: [
        MaterialLesson(
          id: 'ml-1',
          title: 'Supervised vs Unsupervised Learning',
          summary: 'Perbedaan data berlabel dan pengelompokan pola otomatis.',
          content:
              'Supervised learning melatih model menggunakan data berlabel (contoh: prediksi harga rumah atau klasifikasi spam). Unsupervised learning menemukan pola tersembunyi tanpa label seperti clustering pelanggan.',
          durationMinutes: 20,
        ),
        MaterialLesson(
          id: 'ml-2',
          title: 'Train-Validation-Test Split',
          summary: 'Membagi data agar evaluasi model objektif.',
          content:
              'Memisahkan data latih dan data uji mencegah evaluasi yang bias. Validation set digunakan untuk menyetel hyperparameter sebelum pengujian akhir pada test set.',
          durationMinutes: 20,
        ),
        MaterialLesson(
          id: 'ml-3',
          title: 'Overfitting, Underfitting & Metrik',
          summary: 'Menjaga keseimbangan model dengan akurasi, precision, dan recall.',
          content:
              'Overfitting terjadi ketika model terlalu menghafal data latih sehingga performanya turun pada data baru. Regularisasi, lebih banyak data, atau model yang lebih sederhana membantu mengatasi overfitting.',
          durationMinutes: 20,
        ),
      ],
      keyTakeaways: [
        'Supervised learning membutuhkan label; unsupervised mencari struktur pola.',
        'Selalu pisahkan data latih dan data uji untuk mengukur generalisasi.',
        'Kenali tanda overfitting saat akurasi latih tinggi tetapi akurasi uji rendah.',
      ],
    ),
    LearningMaterial(
      id: 'mat-web',
      title: 'Pemrograman Web',
      category: 'Pengembangan',
      level: LearningLevel.pemula,
      summary: 'HTML semantik, CSS responsif (Flexbox & Grid), dan interaktivitas DOM.',
      description:
          'Bangun antarmuka web modern yang aksesibel, responsif di berbagai ukuran layar, dan terstruktur dengan praktik terbaik front-end.',
      estimatedMinutes: 55,
      icon: Icons.language_rounded,
      quizId: 'quiz-web',
      lessons: [
        MaterialLesson(
          id: 'web-1',
          title: 'HTML Semantik & Aksesibilitas',
          summary: 'Memakai tag bermakna seperti header, main, article, dan nav.',
          content:
              'HTML semantik membantu screen reader dan mesin pencari memahami struktur halaman. Gunakan heading berurutan, label form yang jelas, dan teks alt pada gambar.',
          durationMinutes: 15,
        ),
        MaterialLesson(
          id: 'web-2',
          title: 'Layout Responsif dengan Flexbox & Grid',
          summary: 'Menata antarmuka adaptif untuk ponsel hingga desktop.',
          content:
              'Flexbox unggul untuk tata letak satu dimensi (baris atau kolom), sedangkan CSS Grid sangat kuat untuk tata letak dua dimensi. Gabungkan dengan media queries untuk breakpoint layar.',
          durationMinutes: 20,
        ),
        MaterialLesson(
          id: 'web-3',
          title: 'Manipulasi DOM & Event Handling',
          summary: 'Membuat halaman merespons klik, input, dan perubahan state.',
          content:
              'DOM merepresentasikan dokumen HTML sebagai pohon objek. Event listener memungkinkan aplikasi bereaksi terhadap interaksi pengguna secara dinamis tanpa memuat ulang halaman.',
          durationMinutes: 20,
        ),
      ],
      keyTakeaways: [
        'HTML semantik meningkatkan aksesibilitas dan keterbacaan kode.',
        'Gunakan Flexbox untuk 1D layout dan CSS Grid untuk 2D layout.',
        'Tangani interaksi pengguna secara terstruktur melalui event listener.',
      ],
    ),
    LearningMaterial(
      id: 'mat-os',
      title: 'Sistem Operasi',
      category: 'Fundamental',
      level: LearningLevel.lanjutan,
      summary: 'Manajemen proses, thread, penjadwalan CPU, memori virtual, dan deadlock.',
      description:
          'Pelajari cara sistem operasi mengelola sumber daya perangkat keras agar banyak aplikasi dapat berjalan bersamaan dengan aman dan responsif.',
      estimatedMinutes: 50,
      icon: Icons.memory_rounded,
      quizId: 'quiz-os',
      lessons: [
        MaterialLesson(
          id: 'os-1',
          title: 'Proses, Thread & Concurrency',
          summary: 'Perbedaan isolasi memori proses dan berbagi memori pada thread.',
          content:
              'Proses adalah program yang sedang berjalan dengan ruang alamat memori sendiri. Thread adalah unit eksekusi ringan di dalam proses yang berbagi memori, sehingga komunikasi lebih cepat namun memerlukan sinkronisasi.',
          durationMinutes: 18,
        ),
        MaterialLesson(
          id: 'os-2',
          title: 'Penjadwalan CPU & Deadlock',
          summary: 'Round-Robin, Priority Scheduling, dan 4 syarat terjadinya deadlock.',
          content:
              'Scheduler menentukan proses mana yang mendapat giliran CPU. Deadlock muncul ketika proses saling menunggu sumber daya yang dipegang proses lain (mutual exclusion, hold & wait, no preemption, circular wait).',
          durationMinutes: 16,
        ),
        MaterialLesson(
          id: 'os-3',
          title: 'Manajemen Memori & Paging',
          summary: 'Memori virtual memungkinkan program lebih besar dari RAM fisik.',
          content:
              'Paging membagi memori menjadi blok berukuran tetap (page dan frame) sehingga mengurangi fragmentasi eksternal dan mengisolasi ruang memori antar proses.',
          durationMinutes: 16,
        ),
      ],
      keyTakeaways: [
        'Thread berbagi memori dalam satu proses; proses memiliki ruang memori terpisah.',
        'Deadlock dapat dicegah dengan memutus salah satu dari empat syarat Coffman.',
        'Memori virtual dengan paging melindungi isolasi memori aplikasi.',
      ],
    ),
  ];

  // userId -> (materialId -> state)
  final Map<String, Map<String, _UserMaterialState>> _states = {};

  void _seedDemoProgress() {
    final demoMap = _states.putIfAbsent(AuthService.demoUserId, () => {});
    for (final m in catalog) {
      if (profileService.hasCompletedMaterial(AuthService.demoUserId, m.title)) {
        demoMap[m.id] = _UserMaterialState(
          status: MaterialStatus.completed,
          completedLessons: {for (final l in m.lessons) l.id},
        );
      }
    }
    // Beri 1 materi berstatus "Sedang" untuk akun demo agar Dashboard hidup.
    demoMap['mat-ml'] = _UserMaterialState(
      status: MaterialStatus.inProgress,
      completedLessons: {'ml-1'},
    );
  }

  List<LearningMaterial> get materials => catalog;

  List<String> get categories {
    final seen = <String>{};
    final list = <String>['Semua'];
    for (final m in catalog) {
      if (seen.add(m.category)) list.add(m.category);
    }
    return list;
  }

  LearningMaterial? byId(String id) {
    for (final m in catalog) {
      if (m.id == id) return m;
    }
    return null;
  }

  LearningMaterial? byTitle(String title) {
    for (final m in catalog) {
      if (m.title == title) return m;
    }
    return null;
  }

  _UserMaterialState _stateFor(String userId, String materialId) {
    final userMap = _states.putIfAbsent(userId, () => {});
    final existing = userMap[materialId];
    if (existing != null) return existing;

    final material = byId(materialId);
    if (material != null &&
        profileService.hasCompletedMaterial(userId, material.title)) {
      final created = _UserMaterialState(
        status: MaterialStatus.completed,
        completedLessons: {for (final l in material.lessons) l.id},
      );
      userMap[materialId] = created;
      return created;
    }
    final fresh = _UserMaterialState();
    userMap[materialId] = fresh;
    return fresh;
  }

  MaterialStatus statusFor(String userId, String materialId) {
    final m = byId(materialId);
    final st = _stateFor(userId, materialId);
    // Sinkronkan bila materi ditandai selesai lewat "Tambah contoh" di Profil.
    if (m != null &&
        st.status != MaterialStatus.completed &&
        profileService.hasCompletedMaterial(userId, m.title)) {
      st.status = MaterialStatus.completed;
      st.completedLessons.addAll(m.lessons.map((l) => l.id));
    }
    return st.status;
  }

  Set<String> completedLessonsFor(String userId, String materialId) {
    statusFor(userId, materialId);
    return Set.unmodifiable(_stateFor(userId, materialId).completedLessons);
  }

  double progressRatioFor(String userId, String materialId) {
    final m = byId(materialId);
    if (m == null || m.lessons.isEmpty) return 0;
    final st = statusFor(userId, materialId);
    if (st == MaterialStatus.completed) return 1.0;
    final done = _stateFor(userId, materialId).completedLessons.length;
    if (done == 0 && st == MaterialStatus.inProgress) return 0.15;
    return (done / m.lessons.length).clamp(0.0, 1.0);
  }

  /// Materi aktif yang sedang dipelajari oleh pengguna (prioritas status Sedang).
  LearningMaterial? activeMaterialFor(String userId) {
    for (final m in catalog) {
      if (statusFor(userId, m.id) == MaterialStatus.inProgress) return m;
    }
    return null;
  }

  int countByStatus(String userId, MaterialStatus status) =>
      catalog.where((m) => statusFor(userId, m.id) == status).length;

  /// Centang / batalkan centang satu sub-topik materi.
  List<Achievement> toggleLesson({
    required String userId,
    required String materialId,
    required String lessonId,
  }) {
    final material = byId(materialId);
    if (material == null) return const [];

    final st = _stateFor(userId, materialId);
    final wasCompleted = st.status == MaterialStatus.completed;

    if (st.completedLessons.contains(lessonId)) {
      st.completedLessons.remove(lessonId);
    } else {
      st.completedLessons.add(lessonId);
    }

    if (st.completedLessons.isEmpty) {
      st.status = MaterialStatus.notStarted;
    } else if (st.completedLessons.length >= material.lessons.length) {
      st.status = MaterialStatus.completed;
    } else {
      st.status = MaterialStatus.inProgress;
    }

    var unlocked = const <Achievement>[];
    if (!wasCompleted && st.status == MaterialStatus.completed) {
      unlocked = profileService.recordMaterialCompleted(
        userId: userId,
        title: material.title,
        category: material.category,
        minutes: material.estimatedMinutes,
      );
    }

    notifyListeners();
    return unlocked;
  }

  /// Ubah status materi secara langsung (Belum / Sedang / Selesai).
  List<Achievement> setStatus({
    required String userId,
    required String materialId,
    required MaterialStatus status,
  }) {
    final material = byId(materialId);
    if (material == null) return const [];

    final st = _stateFor(userId, materialId);
    final wasCompleted = st.status == MaterialStatus.completed;
    st.status = status;

    if (status == MaterialStatus.notStarted) {
      st.completedLessons.clear();
    } else if (status == MaterialStatus.completed) {
      st.completedLessons.addAll(material.lessons.map((l) => l.id));
    } else if (status == MaterialStatus.inProgress &&
        st.completedLessons.length >= material.lessons.length) {
      st.completedLessons.remove(material.lessons.last.id);
    }

    var unlocked = const <Achievement>[];
    if (!wasCompleted && status == MaterialStatus.completed) {
      unlocked = profileService.recordMaterialCompleted(
        userId: userId,
        title: material.title,
        category: material.category,
        minutes: material.estimatedMinutes,
      );
    }

    notifyListeners();
    return unlocked;
  }
}

final materialService = MaterialService();
