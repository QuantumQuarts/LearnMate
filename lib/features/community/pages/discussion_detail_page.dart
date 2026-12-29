// =====================================================================
// discussion_detail_page.dart — detail pertanyaan & daftar komentar
// =====================================================================

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/section_card.dart';
import '../../auth/providers/auth_provider.dart';
import '../services/discussion_service.dart';
import '../widgets/comment_widget.dart';

class DiscussionDetailPage extends StatefulWidget {
  const DiscussionDetailPage({super.key, required this.postId});

  final String postId;

  @override
  State<DiscussionDetailPage> createState() => _DiscussionDetailPageState();
}

class _DiscussionDetailPageState extends State<DiscussionDetailPage> {
  final _commentCtrl = TextEditingController();
  OverlayEntry? _topNoticeEntry;
  Timer? _topNoticeTimer;

  @override
  void dispose() {
    _dismissTopNotice();
    _commentCtrl.dispose();
    super.dispose();
  }

  void _dismissTopNotice() {
    _topNoticeTimer?.cancel();
    _topNoticeTimer = null;
    _topNoticeEntry?.remove();
    _topNoticeEntry = null;
  }

  void _showTopNotice(String message, {bool isError = false}) {
    _dismissTopNotice();
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    final c = context.cc;
    final topOffset = MediaQuery.paddingOf(context).top + kToolbarHeight + 12;

    _topNoticeEntry = OverlayEntry(
      builder: (ctx) => Positioned(
        top: topOffset,
        left: 16,
        right: 16,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _dismissTopNotice,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: c.cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isError ? context.cs.error : c.accent,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(45),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isError
                            ? Icons.error_outline_rounded
                            : Icons.check_circle_outline_rounded,
                        size: 20,
                        color: isError ? context.cs.error : c.accent,
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          message,
                          style: TextStyle(
                            color: c.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    overlay.insert(_topNoticeEntry!);
    _topNoticeTimer = Timer(const Duration(seconds: 3), _dismissTopNotice);
  }

  void _sendComment() {
    final text = _commentCtrl.text.trim();
    final user = authProvider.currentUser;
    if (user == null) return;
    if (text.length < 2) {
      _showTopNotice('Tulis komentar minimal 2 karakter.', isError: true);
      return;
    }

    discussionService.addComment(
      postId: widget.postId,
      author: user,
      content: text,
    );
    _commentCtrl.clear();
    FocusScope.of(context).unfocus();
    _showTopNotice('Komentar berhasil ditambahkan.');
  }

  Future<void> _confirmDeletePost() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus pertanyaan?'),
        content: const Text(
          'Topik diskusi beserta seluruh komentarnya akan dihapus dari sesi lokal.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    discussionService.deletePost(widget.postId);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Pertanyaan dihapus.'),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cc;

    return ListenableBuilder(
      listenable: Listenable.merge([authProvider, discussionService]),
      builder: (context, _) {
        final post = discussionService.byId(widget.postId);
        if (post == null) {
          return Scaffold(
            appBar: const CustomAppBar(title: Text('Detail Diskusi')),
            body: AppErrorWidget(
              message: 'Topik diskusi tidak ditemukan.',
              retryLabel: 'Kembali',
              onRetry: () => Navigator.of(context).pop(),
            ),
          );
        }

        final user = authProvider.currentUser;
        final userId = user?.id ?? '';
        final isAuthor = userId == post.authorId;
        final liked = post.isLikedBy(userId);

        return Scaffold(
          appBar: CustomAppBar(
            title: const Text('Detail Diskusi'),
            actions: [
              if (isAuthor)
                IconButton(
                  tooltip: 'Hapus pertanyaan',
                  onPressed: _confirmDeletePost,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 820),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Kartu pertanyaan utama
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: c.cardColor,
                                borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusCard),
                                border: Border.all(color: c.cardBorder),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: c.badgeBg,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Text(post.authorAvatar,
                                            style:
                                                const TextStyle(fontSize: 20)),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(post.authorName,
                                                style: AppTextStyles.itemTitle(
                                                    context)),
                                            Text(
                                              Helpers.relativeDay(
                                                  post.createdAt),
                                              style: AppTextStyles.caption(
                                                  context),
                                            ),
                                          ],
                                        ),
                                      ),
                                      ActionChip(
                                        avatar: Icon(Icons.menu_book_rounded,
                                            size: 16, color: context.tone),
                                        label: Text(post.materialTitle),
                                        onPressed: () {
                                          Navigator.of(context).pushNamed(
                                            AppRoutes.materialDetail,
                                            arguments: post.materialId,
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    post.title,
                                    style: AppTextStyles.pageTitle(
                                      context,
                                      compact: true,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    post.body,
                                    style: TextStyle(
                                      fontSize: 15,
                                      height: 1.55,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      OutlinedButton.icon(
                                        onPressed: () => discussionService
                                            .toggleLike(post.id, userId),
                                        icon: Icon(
                                          liked
                                              ? Icons.thumb_up_rounded
                                              : Icons.thumb_up_outlined,
                                          size: 16,
                                          color: liked
                                              ? c.highlight
                                              : c.textPrimary,
                                        ),
                                        label: Text('Suka (${post.likes})'),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        '${post.comments.length} komentar',
                                        style: AppTextStyles.caption(context),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.gap),

                            // Daftar komentar
                            SectionCard(
                              title: 'Komentar (${post.comments.length})',
                              child: post.comments.isEmpty
                                  ? const EmptyState(
                                      icon: Icons.chat_bubble_outline_rounded,
                                      mono: '// belum ada komentar',
                                      text:
                                          'Bantu jawab atau tambahkan pendapatmu di kolom bawah.',
                                    )
                                  : Column(
                                      children: [
                                        for (var i = 0;
                                            i < post.comments.length;
                                            i++)
                                          Padding(
                                            padding: EdgeInsets.only(
                                              bottom:
                                                  i == post.comments.length - 1
                                                      ? 0
                                                      : 10,
                                            ),
                                            child: CommentWidget(
                                              comment: post.comments[i],
                                              canDelete: post.comments[i]
                                                      .authorId ==
                                                  userId,
                                              onDelete: () =>
                                                  discussionService
                                                      .deleteComment(
                                                post.id,
                                                post.comments[i].id,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Input komentar di bagian bawah
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  decoration: BoxDecoration(
                    color: c.cardColor,
                    border: Border(top: BorderSide(color: c.cardBorder)),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 820),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _commentCtrl,
                              textInputAction: TextInputAction.send,
                              onSubmitted: (_) => _sendComment(),
                              style: TextStyle(color: c.textPrimary),
                              decoration: InputDecoration(
                                hintText: 'Tulis komentar atau jawaban…',
                                hintStyle: TextStyle(color: c.textSecondary),
                                filled: true,
                                fillColor: c.emptyBg,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(color: c.cardBorder),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(color: c.cardBorder),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide:
                                      BorderSide(color: c.accent, width: 2),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filled(
                            tooltip: 'Kirim komentar',
                            onPressed: _sendComment,
                            style: IconButton.styleFrom(
                              backgroundColor: c.accent,
                              foregroundColor: c.onAccent,
                            ),
                            icon: const Icon(Icons.send_rounded),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
