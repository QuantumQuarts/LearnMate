// =====================================================================
// material_detail_page.dart — detail materi, modul interaktif, ubah
// status (Belum / Sedang / Selesai), serta lanjut ke Quiz & Diskusi.
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../shared/models/user_model.dart';
import '../../../shared/widgets/section_card.dart';
import '../../auth/providers/auth_provider.dart';
import '../../profile/models/achievement_model.dart';
import '../models/material_model.dart';
import '../services/material_service.dart';
import '../widgets/material_status.dart';

class MaterialDetailPage extends StatefulWidget {
  const MaterialDetailPage({super.key, required this.materialId});

  final String materialId;

  @override
  State<MaterialDetailPage> createState() => _MaterialDetailPageState();
}

class _MaterialDetailPageState extends State<MaterialDetailPage> {
  String? _expandedLessonId;

  void _notifyAchievements(
    BuildContext context,
    String baseMessage,
    List<Achievement> unlocked,
  ) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    final text = unlocked.isEmpty
        ? baseMessage
        : '$baseMessage · Badge baru: ${unlocked.map((a) => a.title).join(', ')} 🎉';
    messenger.showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cc;

    return ListenableBuilder(
      listenable: Listenable.merge([authProvider, materialService]),
      builder: (context, _) {
        final material = materialService.byId(widget.materialId);
        if (material == null) {
          return Scaffold(
            appBar: const CustomAppBar(title: Text('Detail Materi')),
            body: AppErrorWidget(
              message: 'Materi tidak ditemukan.',
              retryLabel: 'Kembali',
              onRetry: () => Navigator.of(context).pop(),
            ),
          );
        }

        final userId = authProvider.currentUser?.id ?? '';
        final status = materialService.statusFor(userId, material.id);
        final doneLessons =
            materialService.completedLessonsFor(userId, material.id);
        final ratio = materialService.progressRatioFor(userId, material.id);
        final percent = (ratio * 100).round();

        return Scaffold(
          appBar: CustomAppBar(
            title: Text(
              material.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(maxWidth: AppSpacing.maxContent),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Kartu ringkasan materi
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: c.cardColor,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusCard),
                          border: Border.all(color: c.cardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: context.cs.primary.withAlpha(45),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(material.icon,
                                      size: 28, color: context.tone),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 6,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          MaterialStatusBadge(status: status),
                                          _MetaTag(text: material.category),
                                          _MetaTag(
                                              text:
                                                  'Level ${material.level.label}'),
                                          _MetaTag(
                                              text: Helpers.formatMinutes(
                                                  material.estimatedMinutes)),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        material.title,
                                        style: AppTextStyles.pageTitle(
                                          context,
                                          compact: true,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              material.description,
                              style: AppTextStyles.body(context),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Progres modul (${doneLessons.length}/${material.lessons.length})',
                                  style: AppTextStyles.caption(context),
                                ),
                                Text(
                                  '$percent%',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: ratio,
                                minHeight: 10,
                                backgroundColor: c.badgeBg,
                                color: status == MaterialStatus.completed
                                    ? context.cs.primary
                                    : c.accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gap),

                      // Pengaturan status materi
                      SectionCard(
                        title: 'Status Materi',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tandai progres belajarmu atau centang setiap modul di bawah.',
                              style: AppTextStyles.body(context),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: SegmentedButton<MaterialStatus>(
                                showSelectedIcon: false,
                                segments: [
                                  for (final s in MaterialStatus.values)
                                    ButtonSegment(
                                      value: s,
                                      icon: Icon(s.icon, size: 16),
                                      label: Text(s.label),
                                    ),
                                ],
                                selected: {status},
                                onSelectionChanged: (sel) {
                                  final next = sel.first;
                                  final unlocked = materialService.setStatus(
                                    userId: userId,
                                    materialId: material.id,
                                    status: next,
                                  );
                                  _notifyAchievements(
                                    context,
                                    'Status materi diubah ke "${next.label}".',
                                    unlocked,
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gap),

                      // Daftar modul pembelajaran
                      SectionCard(
                        title: 'Modul Pembelajaran',
                        child: Column(
                          children: [
                            for (var i = 0; i < material.lessons.length; i++)
                              Padding(
                                padding: EdgeInsets.only(
                                  bottom:
                                      i == material.lessons.length - 1 ? 0 : 12,
                                ),
                                child: _LessonTile(
                                  index: i + 1,
                                  lesson: material.lessons[i],
                                  completed: doneLessons
                                      .contains(material.lessons[i].id),
                                  expanded: _expandedLessonId ==
                                          material.lessons[i].id ||
                                      (_expandedLessonId == null && i == 0),
                                  onExpand: () => setState(() {
                                    final id = material.lessons[i].id;
                                    _expandedLessonId =
                                        _expandedLessonId == id ? '' : id;
                                  }),
                                  onToggleDone: () {
                                    final unlocked =
                                        materialService.toggleLesson(
                                      userId: userId,
                                      materialId: material.id,
                                      lessonId: material.lessons[i].id,
                                    );
                                    final nowDone = materialService
                                        .completedLessonsFor(
                                            userId, material.id)
                                        .contains(material.lessons[i].id);
                                    _notifyAchievements(
                                      context,
                                      nowDone
                                          ? 'Modul "${material.lessons[i].title}" selesai!'
                                          : 'Centang modul dibatalkan.',
                                      unlocked,
                                    );
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gap),

                      // Poin penting
                      SectionCard(
                        title: 'Ringkasan Utama',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final point in material.keyTakeaways)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(Icons.check_circle_outline_rounded,
                                        size: 18, color: context.tone),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(point,
                                          style: AppTextStyles.body(context)),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gap),

                      // Aksi lanjutan: Materi -> Quiz -> Nilai -> Progress
                      SectionCard(
                        title: 'Langkah Selanjutnya',
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            CustomButton(
                              label: 'Kerjakan Quiz Materi Ini',
                              icon: Icons.quiz_rounded,
                              expand: false,
                              onPressed: () {
                                Navigator.of(context).pushNamed(
                                  AppRoutes.quizSession,
                                  arguments: material.quizId,
                                );
                              },
                            ),
                            CustomButton(
                              label: 'Tandai Selesai',
                              icon: Icons.task_alt_rounded,
                              outlined: true,
                              expand: false,
                              onPressed: status == MaterialStatus.completed
                                  ? null
                                  : () {
                                      final unlocked =
                                          materialService.setStatus(
                                        userId: userId,
                                        materialId: material.id,
                                        status: MaterialStatus.completed,
                                      );
                                      _notifyAchievements(
                                        context,
                                        'Materi "${material.title}" ditandai selesai!',
                                        unlocked,
                                      );
                                    },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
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

class _MetaTag extends StatelessWidget {
  const _MetaTag({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.badgeBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 12, color: c.textSecondary),
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({
    required this.index,
    required this.lesson,
    required this.completed,
    required this.expanded,
    required this.onExpand,
    required this.onToggleDone,
  });

  final int index;
  final MaterialLesson lesson;
  final bool completed;
  final bool expanded;
  final VoidCallback onExpand;
  final VoidCallback onToggleDone;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    return Container(
      decoration: BoxDecoration(
        color: completed ? c.emptyBg : c.cardColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusInner),
        border: Border.all(
          color: completed ? c.accent.withAlpha(140) : c.cardBorder,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(AppSpacing.radiusInner),
            onTap: onExpand,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Checkbox(
                    value: completed,
                    onChanged: (_) => onToggleDone(),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$index. ${lesson.title}',
                          style: AppTextStyles.itemTitle(context),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${lesson.summary} · ${Helpers.formatMinutes(lesson.durationMinutes)}',
                          style: AppTextStyles.caption(context),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: c.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (expanded)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(color: c.cardBorder, height: 16),
                  Text(
                    lesson.content,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.55,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: onToggleDone,
                      icon: Icon(
                        completed
                            ? Icons.replay_rounded
                            : Icons.check_rounded,
                        size: 18,
                      ),
                      label: Text(
                        completed ? 'Tandai belum selesai' : 'Selesaikan modul',
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
