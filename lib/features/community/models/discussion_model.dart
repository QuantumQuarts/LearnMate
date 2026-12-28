// =====================================================================
// discussion_model.dart — model diskusi & komentar komunitas belajar
// =====================================================================

class DiscussionComment {
  const DiscussionComment({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.authorAvatar,
    required this.content,
    required this.createdAt,
  });

  final String id;
  final String authorId;
  final String authorName;
  final String authorAvatar;
  final String content;
  final DateTime createdAt;
}

class DiscussionPost {
  const DiscussionPost({
    required this.id,
    required this.materialId,
    required this.materialTitle,
    required this.authorId,
    required this.authorName,
    required this.authorAvatar,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.likes,
    required this.likedByUserIds,
    required this.comments,
  });

  final String id;
  final String materialId;
  final String materialTitle;
  final String authorId;
  final String authorName;
  final String authorAvatar;
  final String title;
  final String body;
  final DateTime createdAt;
  final int likes;
  final Set<String> likedByUserIds;
  final List<DiscussionComment> comments;

  bool isLikedBy(String userId) => likedByUserIds.contains(userId);

  DiscussionPost copyWith({
    int? likes,
    Set<String>? likedByUserIds,
    List<DiscussionComment>? comments,
  }) {
    return DiscussionPost(
      id: id,
      materialId: materialId,
      materialTitle: materialTitle,
      authorId: authorId,
      authorName: authorName,
      authorAvatar: authorAvatar,
      title: title,
      body: body,
      createdAt: createdAt,
      likes: likes ?? this.likes,
      likedByUserIds: likedByUserIds ?? this.likedByUserIds,
      comments: comments ?? this.comments,
    );
  }
}
