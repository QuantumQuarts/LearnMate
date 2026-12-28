// =====================================================================
// discussion_service.dart — data mock diskusi & state lokal komunitas
// Semua posting dan komentar tersimpan di memori (tanpa backend).
// =====================================================================

import 'package:flutter/foundation.dart';

import '../../../shared/models/user_model.dart';
import '../models/discussion_model.dart';

class DiscussionService extends ChangeNotifier {
  DiscussionService() {
    _seed();
  }

  final List<DiscussionPost> _posts = [];
  int _postCounter = 1;
  int _commentCounter = 1;

  void _seed() {
    final now = DateTime.now();
    _posts.addAll([
      DiscussionPost(
        id: 'disc-${_postCounter++}',
        materialId: 'mat-dsa',
        materialTitle: 'Struktur Data & Algoritma',
        authorId: 'u-mentor-1',
        authorName: 'Raka Pratama',
        authorAvatar: '🦉',
        title: 'Kapan sebaiknya pakai Hash Map dibanding Binary Search Tree?',
        body:
            'Saya sering bingung memilih antara Hash Map dan BST saat menyelesaikan soal pencarian data. Apakah ada patokan praktisnya?',
        createdAt: now.subtract(const Duration(hours: 6)),
        likes: 12,
        likedByUserIds: const {'u-mentor-2'},
        comments: [
          DiscussionComment(
            id: 'cmt-${_commentCounter++}',
            authorId: 'u-mentor-2',
            authorName: 'Nadia Putri',
            authorAvatar: '🦊',
            content:
                'Kalau cuma butuh lookup cepat O(1) tanpa urutan, pakai Hash Map. Kalau butuh data terurut atau range query (misal nilai antara A dan B), pakai BST.',
            createdAt: now.subtract(const Duration(hours: 4)),
          ),
          DiscussionComment(
            id: 'cmt-${_commentCounter++}',
            authorId: 'u-mentor-3',
            authorName: 'Budi Santoso',
            authorAvatar: '🐼',
            content:
                'Tambahan: perhatikan juga worst-case collision pada Hash Map, meski di praktik rata-rata sangat cepat.',
            createdAt: now.subtract(const Duration(hours: 2)),
          ),
        ],
      ),
      DiscussionPost(
        id: 'disc-${_postCounter++}',
        materialId: 'mat-sql',
        materialTitle: 'Basis Data & SQL',
        authorId: 'u-mentor-2',
        authorName: 'Nadia Putri',
        authorAvatar: '🦊',
        title: 'Perbedaan nyata WHERE dan HAVING di query GROUP BY?',
        body:
            'Waktu latihan Quiz SQL tadi, kenapa kondisi COUNT(*) > 5 tidak boleh ditaruh di WHERE?',
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        likes: 9,
        likedByUserIds: const {},
        comments: [
          DiscussionComment(
            id: 'cmt-${_commentCounter++}',
            authorId: 'u-mentor-1',
            authorName: 'Raka Pratama',
            authorAvatar: '🦉',
            content:
                'Urutan eksekusi SQL menjalankan WHERE sebelum GROUP BY, jadi agregasi COUNT(*) belum dihitung. HAVING dijalankan setelah GROUP BY.',
            createdAt: now.subtract(const Duration(days: 1)),
          ),
        ],
      ),
      DiscussionPost(
        id: 'disc-${_postCounter++}',
        materialId: 'mat-ml',
        materialTitle: 'Pengantar Machine Learning',
        authorId: 'u-mentor-3',
        authorName: 'Budi Santoso',
        authorAvatar: '🐼',
        title: 'Cara cepat mendeteksi overfitting saat evaluasi model?',
        body:
            'Selain membandingkan akurasi training dan validation, tanda apa lagi yang biasanya diperhatikan pemula?',
        createdAt: now.subtract(const Duration(days: 2)),
        likes: 7,
        likedByUserIds: const {},
        comments: [
          DiscussionComment(
            id: 'cmt-${_commentCounter++}',
            authorId: 'u-mentor-1',
            authorName: 'Raka Pratama',
            authorAvatar: '🦉',
            content:
                'Cek learning curve: kalau training loss terus turun tapi validation loss mulai naik lagi, itu tanda klasik overfitting.',
            createdAt: now.subtract(const Duration(days: 1, hours: 18)),
          ),
        ],
      ),
      DiscussionPost(
        id: 'disc-${_postCounter++}',
        materialId: 'mat-net',
        materialTitle: 'Jaringan Komputer',
        authorId: 'u-mentor-4',
        authorName: 'Siti Rahma',
        authorAvatar: '🌟',
        title: 'Mengapa streaming video tetap nyaman pakai UDP meski paket bisa hilang?',
        body:
            'Di materi Jaringan Komputer disebutkan UDP tidak mengirim ulang paket hilang. Kenapa tidak pakai TCP saja?',
        createdAt: now.subtract(const Duration(days: 3)),
        likes: 5,
        likedByUserIds: const {},
        comments: const [],
      ),
    ]);
  }

  List<DiscussionPost> get posts {
    final list = [..._posts];
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  DiscussionPost? byId(String id) {
    for (final p in _posts) {
      if (p.id == id) return p;
    }
    return null;
  }

  DiscussionPost createPost({
    required UserModel author,
    required String materialId,
    required String materialTitle,
    required String title,
    required String body,
  }) {
    final post = DiscussionPost(
      id: 'disc-${_postCounter++}',
      materialId: materialId,
      materialTitle: materialTitle,
      authorId: author.id,
      authorName: author.name,
      authorAvatar: author.avatarEmoji,
      title: title.trim(),
      body: body.trim(),
      createdAt: DateTime.now(),
      likes: 0,
      likedByUserIds: const {},
      comments: const [],
    );
    _posts.insert(0, post);
    notifyListeners();
    return post;
  }

  void addComment({
    required String postId,
    required UserModel author,
    required String content,
  }) {
    final idx = _posts.indexWhere((p) => p.id == postId);
    if (idx < 0) return;
    final current = _posts[idx];
    final nextComments = [
      ...current.comments,
      DiscussionComment(
        id: 'cmt-${_commentCounter++}',
        authorId: author.id,
        authorName: author.name,
        authorAvatar: author.avatarEmoji,
        content: content.trim(),
        createdAt: DateTime.now(),
      ),
    ];
    _posts[idx] = current.copyWith(comments: nextComments);
    notifyListeners();
  }

  void toggleLike(String postId, String userId) {
    final idx = _posts.indexWhere((p) => p.id == postId);
    if (idx < 0) return;
    final current = _posts[idx];
    final nextLiked = {...current.likedByUserIds};
    var nextLikes = current.likes;
    if (nextLiked.contains(userId)) {
      nextLiked.remove(userId);
      nextLikes = (nextLikes - 1).clamp(0, 999999);
    } else {
      nextLiked.add(userId);
      nextLikes++;
    }
    _posts[idx] = current.copyWith(likes: nextLikes, likedByUserIds: nextLiked);
    notifyListeners();
  }

  void deletePost(String postId) {
    _posts.removeWhere((p) => p.id == postId);
    notifyListeners();
  }

  void deleteComment(String postId, String commentId) {
    final idx = _posts.indexWhere((p) => p.id == postId);
    if (idx < 0) return;
    final current = _posts[idx];
    _posts[idx] = current.copyWith(
      comments: current.comments.where((c) => c.id != commentId).toList(),
    );
    notifyListeners();
  }
}

final discussionService = DiscussionService();
