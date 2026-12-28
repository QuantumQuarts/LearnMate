// =====================================================================
// quiz_service.dart — bank soal lokal & penilaian otomatis (front-end)
// Hasil kuis otomatis dicatat ke ProfileService sehingga nilai,
// progres, statistik, dan badge langsung diperbarui.
// =====================================================================

import 'package:flutter/foundation.dart';

import '../../profile/services/profile_service.dart';
import '../models/quiz_model.dart';

class QuizService extends ChangeNotifier {
  static const List<Quiz> catalog = [
    Quiz(
      id: 'quiz-dsa',
      materialId: 'mat-dsa',
      title: 'Quiz Struktur Data',
      category: 'Fundamental',
      description: 'Uji pemahamanmu tentang Big-O, Stack, Queue, Tree, dan Hash Map.',
      durationMinutes: 10,
      questions: [
        QuizQuestion(
          id: 'q-dsa-1',
          prompt: 'Struktur data mana yang bekerja dengan prinsip LIFO (Last-In First-Out)?',
          options: ['Queue', 'Stack', 'Linked List', 'Binary Tree'],
          correctIndex: 1,
          explanation:
              'Stack mengeluarkan elemen terakhir yang dimasukkan terlebih dahulu (LIFO), cocok untuk undo/redo dan call stack.',
        ),
        QuizQuestion(
          id: 'q-dsa-2',
          prompt: 'Berapa kompleksitas waktu rata-rata pencarian data pada Hash Map?',
          options: ['O(1)', 'O(log n)', 'O(n)', 'O(n²)'],
          correctIndex: 0,
          explanation:
              'Hash Map memetakan kunci ke indeks bucket menggunakan fungsi hash sehingga pencarian rata-rata konstan O(1).',
        ),
        QuizQuestion(
          id: 'q-dsa-3',
          prompt: 'Algoritma pencarian biner (Binary Search) membutuhkan data yang...',
          options: [
            'Acak sepenuhnya',
            'Disimpan dalam Stack',
            'Sudah terurut (sorted)',
            'Berjumlah genap',
          ],
          correctIndex: 2,
          explanation:
              'Binary Search membagi ruang pencarian menjadi dua di setiap langkah, sehingga hanya valid pada data yang sudah terurut.',
        ),
        QuizQuestion(
          id: 'q-dsa-4',
          prompt: 'Struktur data yang paling tepat untuk antrean cetak (printer queue) adalah...',
          options: ['Stack', 'Queue', 'Hash Set', 'Graph'],
          correctIndex: 1,
          explanation:
              'Queue menerapkan prinsip FIFO (First-In First-Out), sehingga tugas yang masuk lebih dulu diproses lebih dulu.',
        ),
      ],
    ),
    Quiz(
      id: 'quiz-sql',
      materialId: 'mat-sql',
      title: 'Quiz SQL',
      category: 'Data',
      description: 'Latihan query SELECT, relasi kunci, JOIN, dan fungsi agregasi SQL.',
      durationMinutes: 10,
      questions: [
        QuizQuestion(
          id: 'q-sql-1',
          prompt: 'Klausa SQL mana yang digunakan untuk menyaring baris sebelum pengelompokan?',
          options: ['ORDER BY', 'WHERE', 'GROUP BY', 'LIMIT'],
          correctIndex: 1,
          explanation:
              'WHERE menyaring baris mentah berdasarkan kondisi tertentu sebelum proses GROUP BY dilakukan.',
        ),
        QuizQuestion(
          id: 'q-sql-2',
          prompt: 'Jenis JOIN yang tetap menampilkan semua baris dari tabel kiri meski tidak ada pasangan di tabel kanan adalah...',
          options: ['INNER JOIN', 'LEFT JOIN', 'CROSS JOIN', 'SELF JOIN'],
          correctIndex: 1,
          explanation:
              'LEFT JOIN mempertahankan seluruh baris tabel kiri dan mengisi kolom tabel kanan dengan NULL jika tidak cocok.',
        ),
        QuizQuestion(
          id: 'q-sql-3',
          prompt: 'Fungsi utama Foreign Key pada basis data relasional adalah...',
          options: [
            'Mempercepat pengurutan abjad',
            'Menghubungkan relasi antar tabel dan menjaga integritas referensi',
            'Mengenkripsi seluruh isi kolom',
            'Menghapus data duplikat otomatis',
          ],
          correctIndex: 1,
          explanation:
              'Foreign Key mereferensikan Primary Key tabel lain untuk menjaga konsistensi relasi antar tabel.',
        ),
        QuizQuestion(
          id: 'q-sql-4',
          prompt: 'Klausa yang tepat untuk menyaring hasil agregasi seperti COUNT(*) > 5 adalah...',
          options: ['WHERE', 'HAVING', 'DISTINCT', 'UNION'],
          correctIndex: 1,
          explanation:
              'HAVING digunakan untuk menyaring kelompok hasil agregasi setelah GROUP BY.',
        ),
      ],
    ),
    Quiz(
      id: 'quiz-net',
      materialId: 'mat-net',
      title: 'Quiz Jaringan',
      category: 'Infrastruktur',
      description: 'Evaluasi konsep TCP/IP, TCP vs UDP, DNS, serta protokol HTTP/HTTPS.',
      durationMinutes: 10,
      questions: [
        QuizQuestion(
          id: 'q-net-1',
          prompt: 'Protokol apa yang menerjemahkan nama domain seperti learnmate.id menjadi alamat IP?',
          options: ['FTP', 'DNS', 'SMTP', 'SSH'],
          correctIndex: 1,
          explanation:
              'DNS (Domain Name System) bertindak seperti buku telepon internet yang memetakan nama domain ke alamat IP.',
        ),
        QuizQuestion(
          id: 'q-net-2',
          prompt: 'Mengapa TCP lebih cocok daripada UDP untuk pengiriman halaman web dan email?',
          options: [
            'TCP tidak membutuhkan alamat IP',
            'TCP menjamin urutan dan keutuhan paket melalui handshake & retransmisi',
            'TCP selalu lebih cepat tanpa overhead',
            'UDP tidak dapat bekerja di internet',
          ],
          correctIndex: 1,
          explanation:
              'TCP bersifat connection-oriented dan andal, memastikan semua paket tiba lengkap dan berurutan.',
        ),
        QuizQuestion(
          id: 'q-net-3',
          prompt: 'Lapisan keamanan apa yang ditambahkan HTTPS di atas HTTP?',
          options: ['TLS/SSL', 'ICMP', 'ARP', 'DHCP'],
          correctIndex: 0,
          explanation:
              'HTTPS mengenkripsi komunikasi HTTP menggunakan TLS (Transport Layer Security) agar data aman dari penyadapan.',
        ),
        QuizQuestion(
          id: 'q-net-4',
          prompt: 'Aplikasi mana yang umumnya lebih memilih UDP demi latensi rendah?',
          options: [
            'Transfer berkas perbankan',
            'Video call / game online real-time',
            'Pengiriman email',
            'Unduh pembaruan OS',
          ],
          correctIndex: 1,
          explanation:
              'Video call dan game real-time memprioritaskan kecepatan pengiriman dibanding retransmisi paket yang terlambat.',
        ),
      ],
    ),
    Quiz(
      id: 'quiz-ml',
      materialId: 'mat-ml',
      title: 'Quiz Machine Learning',
      category: 'Kecerdasan Buatan',
      description: 'Uji pemahaman supervised learning, pembagian dataset, dan overfitting.',
      durationMinutes: 12,
      questions: [
        QuizQuestion(
          id: 'q-ml-1',
          prompt: 'Memprediksi apakah sebuah email termasuk spam atau bukan menggunakan data berlabel merupakan contoh...',
          options: [
            'Supervised Learning (Klasifikasi)',
            'Unsupervised Learning (Clustering)',
            'Reinforcement Learning',
            'Dimensionality Reduction',
          ],
          correctIndex: 0,
          explanation:
              'Karena data latih memiliki label kelas (spam/bukan spam), ini termasuk Supervised Learning jenis klasifikasi.',
        ),
        QuizQuestion(
          id: 'q-ml-2',
          prompt: 'Kondisi ketika model meraih akurasi 99% di data latih tetapi hanya 55% di data uji disebut...',
          options: ['Underfitting', 'Overfitting', 'Normalisasi', 'Tokenisasi'],
          correctIndex: 1,
          explanation:
              'Overfitting terjadi saat model terlalu menghafal pola dan noise data latih sehingga gagal menggeneralisasi pada data baru.',
        ),
        QuizQuestion(
          id: 'q-ml-3',
          prompt: 'Apa tujuan utama memisahkan test set dari training set?',
          options: [
            'Memperbesar ukuran file model',
            'Mengukur kemampuan generalisasi model secara objektif pada data baru',
            'Menghapus semua fitur numerik',
            'Menghindari penggunaan GPU',
          ],
          correctIndex: 1,
          explanation:
              'Test set tidak pernah dilihat selama pelatihan sehingga mencerminkan performa nyata model di dunia nyata.',
        ),
        QuizQuestion(
          id: 'q-ml-4',
          prompt: 'Manakah yang merupakan contoh Unsupervised Learning?',
          options: [
            'Prediksi harga rumah',
            'Pengelompokan segmen pelanggan tanpa label sebelumnya',
            'Deteksi tulisan tangan berlabel',
            'Klasifikasi sentimen ulasan berlabel',
          ],
          correctIndex: 1,
          explanation:
              'Clustering segmen pelanggan menemukan kelompok alami tanpa label target yang ditentukan sebelumnya.',
        ),
      ],
    ),
    Quiz(
      id: 'quiz-web',
      materialId: 'mat-web',
      title: 'Quiz Pemrograman Web',
      category: 'Pengembangan',
      description: 'Latihan HTML semantik, CSS Flexbox/Grid, dan interaktivitas DOM.',
      durationMinutes: 10,
      questions: [
        QuizQuestion(
          id: 'q-web-1',
          prompt: 'Mengapa penggunaan tag HTML semantik seperti <nav>, <main>, dan <article> disarankan?',
          options: [
            'Agar halaman otomatis punya dark mode',
            'Meningkatkan aksesibilitas screen reader dan struktur dokumen yang jelas',
            'Menghapus kebutuhan file CSS',
            'Membuat ukuran teks selalu 24px',
          ],
          correctIndex: 1,
          explanation:
              'Tag semantik memberi makna struktural bagi browser, mesin pencari, dan teknologi bantu seperti screen reader.',
        ),
        QuizQuestion(
          id: 'q-web-2',
          prompt: 'Kapan CSS Grid lebih unggul dibanding Flexbox?',
          options: [
            'Saat menata layout dua dimensi (baris dan kolom sekaligus)',
            'Saat mengubah warna teks tombol',
            'Saat menyembunyikan scrollbar',
            'Saat membuat request HTTP',
          ],
          correctIndex: 0,
          explanation:
              'CSS Grid dirancang khusus untuk kontrol layout 2D (baris & kolom bersamaan), sementara Flexbox optimal untuk 1D.',
        ),
        QuizQuestion(
          id: 'q-web-3',
          prompt: 'Apa itu DOM (Document Object Model) pada browser?',
          options: [
            'Basis data SQL di server',
            'Representasi pohon objek dari dokumen HTML yang bisa dimanipulasi skrip',
            'Format kompresi gambar web',
            'Protokol enkripsi jaringan',
          ],
          correctIndex: 1,
          explanation:
              'DOM memetakan elemen HTML menjadi node objek sehingga JavaScript dapat membaca dan mengubah tampilan secara dinamis.',
        ),
        QuizQuestion(
          id: 'q-web-4',
          prompt: 'Atribut apa yang wajib diisi pada elemen <img> demi aksesibilitas?',
          options: ['placeholder', 'alt', 'href', 'autocomplete'],
          correctIndex: 1,
          explanation:
              'Atribut alt menyediakan deskripsi teks bagi pengguna screen reader dan tampil ketika gambar gagal dimuat.',
        ),
      ],
    ),
    Quiz(
      id: 'quiz-os',
      materialId: 'mat-os',
      title: 'Quiz Sistem Operasi',
      category: 'Fundamental',
      description: 'Tantangan seputar proses, thread, penjadwalan CPU, deadlock, dan paging.',
      durationMinutes: 12,
      questions: [
        QuizQuestion(
          id: 'q-os-1',
          prompt: 'Perbedaan utama antara Thread dan Proses adalah...',
          options: [
            'Thread dalam satu proses berbagi ruang alamat memori yang sama',
            'Proses tidak bisa berjalan di CPU modern',
            'Thread tidak pernah membutuhkan sinkronisasi',
            'Proses selalu lebih ringan daripada Thread',
          ],
          correctIndex: 0,
          explanation:
              'Thread berbagi kode, data, dan heap milik proses induknya sehingga perpindahan konteks lebih ringan dibanding antar proses.',
        ),
        QuizQuestion(
          id: 'q-os-2',
          prompt: 'Penjadwalan CPU yang memberi setiap proses jatah waktu (time quantum) bergiliran disebut...',
          options: ['First-Come First-Served', 'Round-Robin', 'Paging', 'Swapping'],
          correctIndex: 1,
          explanation:
              'Round-Robin membagi waktu CPU secara adil dalam potongan time quantum agar sistem interaktif tetap responsif.',
        ),
        QuizQuestion(
          id: 'q-os-3',
          prompt: 'Keadaan di mana dua atau lebih proses saling menunggu sumber daya selamanya disebut...',
          options: ['Caching', 'Deadlock', 'Pipelining', 'Bootstrapping'],
          correctIndex: 1,
          explanation:
              'Deadlock terjadi bila keempat syarat Coffman terpenuhi secara bersamaan sehingga tidak ada proses yang bisa maju.',
        ),
        QuizQuestion(
          id: 'q-os-4',
          prompt: 'Apa manfaat utama mekanisme Paging pada manajemen memori virtual?',
          options: [
            'Menghapus kebutuhan penyimpanan disk',
            'Mengurangi fragmentasi eksternal dan mengisolasi memori antar proses',
            'Meningkatkan kecepatan internet',
            'Menghilangkan semua bug aplikasi',
          ],
          correctIndex: 1,
          explanation:
              'Paging memecah memori menjadi blok berukuran tetap (page/frame) sehingga alokasi fleksibel dan aman antar proses.',
        ),
      ],
    ),
  ];

  final Map<String, List<QuizAttempt>> _attempts = {};
  int _counter = 1;

  List<Quiz> get quizzes => catalog;

  Quiz? byId(String id) {
    for (final q in catalog) {
      if (q.id == id) return q;
    }
    return null;
  }

  Quiz? byMaterialId(String materialId) {
    for (final q in catalog) {
      if (q.materialId == materialId) return q;
    }
    return null;
  }

  List<QuizAttempt> attemptsFor(String userId) {
    final list = [...?_attempts[userId]];
    list.sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return list;
  }

  /// Nilai terbaik pengguna untuk sebuah quiz (juga membaca riwayat demo di ProfileService).
  int? bestScoreFor(String userId, Quiz quiz) {
    int? best = profileService.latestQuizScore(userId, quiz.title);
    for (final a in _attempts[userId] ?? const <QuizAttempt>[]) {
      if (a.quizId == quiz.id && (best == null || a.score > best)) {
        best = a.score;
      }
    }
    return best;
  }

  QuizAttempt submitQuiz({
    required String userId,
    required Quiz quiz,
    required Map<String, int> answers,
  }) {
    var correct = 0;
    for (final q in quiz.questions) {
      if (answers[q.id] == q.correctIndex) correct++;
    }
    final total = quiz.questions.length;
    final score = total == 0 ? 0 : ((correct / total) * 100).round();

    final unlocked = profileService.recordQuizCompleted(
      userId: userId,
      title: quiz.title,
      category: quiz.category,
      minutes: quiz.durationMinutes,
      score: score,
    );

    final attempt = QuizAttempt(
      id: 'qa-${_counter++}',
      quizId: quiz.id,
      quizTitle: quiz.title,
      category: quiz.category,
      completedAt: DateTime.now(),
      answers: Map.unmodifiable(answers),
      correctCount: correct,
      totalQuestions: total,
      score: score,
      unlockedBadgeTitles: [for (final a in unlocked) a.title],
    );

    _attempts.putIfAbsent(userId, () => []).add(attempt);
    notifyListeners();
    return attempt;
  }
}

final quizService = QuizService();
