// =====================================================================
// discussion_page.dart — daftar diskusi, filter berdasarkan materi,
// dan dialog membuat pertanyaan baru.
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../auth/providers/auth_provider.dart';
import '../../materials/services/material_service.dart';
import '../services/discussion_service.dart';
import '../widgets/discussion_card.dart';

class DiscussionPage extends StatefulWidget {
  const DiscussionPage({
    super.key,
    required this.info,
    required this.onNavigate,
  });

  final ScreenInfo info;
  final NavigateTo onNavigate;

  @override
  State<DiscussionPage> createState() => _DiscussionPageState();
}

class _DiscussionPageState extends State<DiscussionPage> {
  final _searchController = TextEditingController();
  String _selectedMaterialId = 'all';
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCreateDialog() async {
    final user = authProvider.currentUser;
    if (user == null) return;

    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    final materials = materialService.materials;
    var selectedMaterialId = _selectedMaterialId == 'all'
        ? materials.first.id
        : _selectedMaterialId;

    final created = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final c = ctx.cc;
          return AlertDialog(
            title: const Text('Buat Pertanyaan Baru'),
            content: SizedBox(
              width: 460,
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: selectedMaterialId,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'Materi Terkait',
                          prefixIcon: Icon(Icons.menu_book_rounded,
                              size: 20, color: c.textSecondary),
                          filled: true,
                          fillColor: c.cardColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                                AppSpacing.radiusInner),
                            borderSide: BorderSide(color: c.cardBorder),
                          ),
                        ),
                        items: [
                          for (final m in materials)
                            DropdownMenuItem(
                              value: m.id,
                              child: Text(
                                m.title,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            setDialogState(() => selectedMaterialId = v);
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        label: 'Judul Pertanyaan',
                        controller: titleCtrl,
                        prefixIcon: Icons.help_outline_rounded,
                        validator: (v) => (v == null || v.trim().length < 6)
                            ? 'Judul pertanyaan minimal 6 karakter'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        label: 'Detail Pertanyaan',
                        controller: bodyCtrl,
                        maxLines: 4,
                        prefixIcon: Icons.notes_rounded,
                        validator: (v) => (v == null || v.trim().length < 10)
                            ? 'Jelaskan pertanyaan minimal 10 karakter'
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () {
                  if (!formKey.currentState!.validate()) return;
                  final mat = materialService.byId(selectedMaterialId)!;
                  discussionService.createPost(
                    author: user,
                    materialId: mat.id,
                    materialTitle: mat.title,
                    title: titleCtrl.text,
                    body: bodyCtrl.text,
                  );
                  Navigator.of(ctx).pop(true);
                },
                child: const Text('Posting Pertanyaan'),
              ),
            ],
          );
        },
      ),
    );

    titleCtrl.dispose();
    bodyCtrl.dispose();

    if (created == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Pertanyaan berhasil dipublikasikan ke komunitas lokal.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    final dense = widget.info.isDense;
    final isMobile = widget.info.size == ScreenSize.mobile;

    return ListenableBuilder(
      listenable: Listenable.merge([authProvider, discussionService]),
      builder: (context, _) {
        final userId = authProvider.currentUser?.id ?? '';
        final materials = materialService.materials;
        final filtered = discussionService.posts.where((p) {
          if (_selectedMaterialId != 'all' &&
              p.materialId != _selectedMaterialId) {
            return false;
          }
          if (_query.isEmpty) return true;
          final q = _query.toLowerCase();
          return p.title.toLowerCase().contains(q) ||
              p.body.toLowerCase().contains(q) ||
              p.materialTitle.toLowerCase().contains(q);
        }).toList();

        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openCreateDialog,
            icon: const Icon(Icons.edit_rounded),
            label: const Text('Buat Pertanyaan'),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.pagePadding(widget.info.size, dense: dense),
                AppSpacing.pagePadding(widget.info.size, dense: dense),
                AppSpacing.pagePadding(widget.info.size, dense: dense),
                88,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(maxWidth: AppSpacing.maxContent),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Diskusi & Komunitas Belajar',
                        style: AppTextStyles.pageTitle(
                          context,
                          compact: isMobile || dense,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tanyakan kesulitanmu, berbagi pemahaman, dan jelajahi diskusi berdasarkan materi.',
                        style: AppTextStyles.body(context),
                      ),
                      SizedBox(height: AppSpacing.headerGap(dense)),

                      // Pencarian diskusi
                      TextField(
                        controller: _searchController,
                        onChanged: (v) => setState(() => _query = v.trim()),
                        style: TextStyle(color: c.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'Cari topik diskusi atau materi…',
                          hintStyle: TextStyle(color: c.textSecondary),
                          prefixIcon: Icon(Icons.search_rounded,
                              color: c.textSecondary),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Hapus pencarian',
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _query = '');
                                  },
                                  icon: Icon(Icons.close_rounded,
                                      color: c.textSecondary),
                                ),
                          filled: true,
                          fillColor: c.cardColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                                AppSpacing.radiusInner),
                            borderSide: BorderSide(color: c.cardBorder),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                                AppSpacing.radiusInner),
                            borderSide: BorderSide(color: c.cardBorder),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                                AppSpacing.radiusInner),
                            borderSide: BorderSide(color: c.accent, width: 2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Filter diskusi berdasarkan materi
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('Semua Materi'),
                            selected: _selectedMaterialId == 'all',
                            showCheckmark: false,
                            onSelected: (_) =>
                                setState(() => _selectedMaterialId = 'all'),
                            backgroundColor: c.cardColor,
                            selectedColor: c.accent,
                            side: BorderSide(color: c.cardBorder),
                            labelStyle: TextStyle(
                              fontSize: 13,
                              fontWeight: _selectedMaterialId == 'all'
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: _selectedMaterialId == 'all'
                                  ? c.onAccent
                                  : c.textPrimary,
                            ),
                          ),
                          for (final m in materials)
                            ChoiceChip(
                              label: Text(m.title),
                              selected: _selectedMaterialId == m.id,
                              showCheckmark: false,
                              onSelected: (_) =>
                                  setState(() => _selectedMaterialId = m.id),
                              backgroundColor: c.cardColor,
                              selectedColor: c.accent,
                              side: BorderSide(color: c.cardBorder),
                              labelStyle: TextStyle(
                                fontSize: 13,
                                fontWeight: _selectedMaterialId == m.id
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: _selectedMaterialId == m.id
                                    ? c.onAccent
                                    : c.textPrimary,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gap),

                      if (filtered.isEmpty)
                        EmptyState(
                          icon: Icons.forum_rounded,
                          mono: '// belum ada diskusi untuk filter ini',
                          text:
                              'Jadilah yang pertama membuat pertanyaan untuk materi ini!',
                          action: CustomButton(
                            label: 'Buat Pertanyaan',
                            icon: Icons.add_rounded,
                            expand: false,
                            onPressed: _openCreateDialog,
                          ),
                        )
                      else
                        Column(
                          children: [
                            for (final post in filtered)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: DiscussionCard(
                                  post: post,
                                  liked: post.isLikedBy(userId),
                                  onToggleLike: () => discussionService
                                      .toggleLike(post.id, userId),
                                  onTap: () {
                                    Navigator.of(context).pushNamed(
                                      AppRoutes.discussionDetail,
                                      arguments: post.id,
                                    );
                                  },
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
