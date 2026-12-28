// =====================================================================
// quiz_page.dart — katalog Quiz & Practice + halaman pengerjaan soal
// Alur: Materi -> Quiz -> Nilai -> Progress
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/auto_grid.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/section_card.dart';
import '../../../shared/widgets/stat_card.dart';
import '../../auth/providers/auth_provider.dart';
import '../../materials/services/material_service.dart';
import '../../profile/services/profile_service.dart';
import '../models/quiz_model.dart';
import '../services/quiz_service.dart';
import '../widgets/question_card.dart';

class QuizPage extends StatefulWidget {
  const QuizPage({
    super.key,
    required this.info,
    required this.onNavigate,
  });

  final ScreenInfo info;
  final NavigateTo onNavigate;

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  String _selectedCategory = 'Semua';

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    final dense = widget.info.isDense;
    final isMobile = widget.info.size == ScreenSize.mobile;

    return SafeArea(
      child: ListenableBuilder(
        listenable: Listenable.merge([
          authProvider,
          quizService,
          profileService,
          materialService,
        ]),
        builder: (context, _) {
          final userId = authProvider.currentUser?.id ?? '';
          final stats = profileService.statsFor(userId);
          final categories = materialService.categories;
          final quizzes = quizService.quizzes.where((q) {
            if (_selectedCategory == 'Semua') return true;
            return q.category == _selectedCategory;
          }).toList();
          final recentAttempts = quizService.attemptsFor(userId);

          return SingleChildScrollView(
            padding: EdgeInsets.all(
              AppSpacing.pagePadding(widget.info.size, dense: dense),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSpacing.maxContent),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quiz & Practice',
                      style: AppTextStyles.pageTitle(
                        context,
                        compact: isMobile || dense,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Uji pemahaman dari materi yang sudah dipelajari dan tinjau pembahasannya.',
                      style: AppTextStyles.body(context),
                    ),
                    SizedBox(height: AppSpacing.headerGap(dense)),

                    AutoGrid(
                      minItemWidth: 185,
                      children: [
                        StatCard(
                          icon: Icons.quiz_rounded,
                          value: '${quizService.quizzes.length}',
                          label: 'Paket quiz tersedia',
                          color: context.cs.primary,
                        ),
                        StatCard(
                          icon: Icons.assignment_turned_in_rounded,
                          value: '${stats.quizzesTaken}',
                          label: 'Quiz dikerjakan',
                          color: c.accent,
                        ),
                        StatCard(
                          icon: Icons.emoji_events_rounded,
                          value: stats.averageScoreLabel,
                          label: 'Rata-rata nilai',
                          color: c.highlight,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.gap),

                    // Filter kategori quiz
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final cat in categories)
                          ChoiceChip(
                            label: Text(cat),
                            selected: _selectedCategory == cat,
                            showCheckmark: false,
                            onSelected: (_) =>
                                setState(() => _selectedCategory = cat),
                            backgroundColor: c.cardColor,
                            selectedColor: c.accent,
                            side: BorderSide(color: c.cardBorder),
                            labelStyle: TextStyle(
                              fontSize: 13,
                              fontWeight: _selectedCategory == cat
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: _selectedCategory == cat
                                  ? c.onAccent
                                  : c.textPrimary,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.gap),

                    AutoGrid(
                      minItemWidth: 320,
                      children: [
                        for (final quiz in quizzes)
                          _QuizCatalogCard(
                            quiz: quiz,
                            bestScore: quizService.bestScoreFor(userId, quiz),
                            onStart: () {
                              Navigator.of(context).pushNamed(
                                AppRoutes.quizSession,
                                arguments: quiz.id,
                              );
                            },
                            onOpenMaterial: () {
                              Navigator.of(context).pushNamed(
                                AppRoutes.materialDetail,
                                arguments: quiz.materialId,
                              );
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.gap),

                    SectionCard(
                      title: 'Riwayat Percobaan Sesi Ini',
                      child: recentAttempts.isEmpty
                          ? const EmptyState(
                              icon: Icons.fact_check_rounded,
                              mono: '// belum ada percobaan baru',
                              text:
                                  'Mulai salah satu quiz di atas untuk melihat nilai dan pembahasan.',
                            )
                          : Column(
                              children: [
                                for (final a in recentAttempts.take(5))
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: _AttemptTile(
                                      attempt: a,
                                      onTap: () {
                                        Navigator.of(context).pushNamed(
                                          AppRoutes.quizResult,
                                          arguments: a,
                                        );
                                      },
                                    ),
                                  ),
                              ],
                            ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _QuizCatalogCard extends StatelessWidget {
  const _QuizCatalogCard({
    required this.quiz,
    required this.bestScore,
    required this.onStart,
    required this.onOpenMaterial,
  });

  final Quiz quiz;
  final int? bestScore;
  final VoidCallback onStart;
  final VoidCallback onOpenMaterial;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.cardColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        border: Border.all(color: c.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: c.accent.withAlpha(46),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.quiz_rounded, color: context.tone),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(quiz.category, style: AppTextStyles.caption(context)),
                    Text(
                      quiz.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sectionTitle(context),
                    ),
                  ],
                ),
              ),
              if (bestScore != null)
                Badge(
                  backgroundColor: c.highlight,
                  textColor: Colors.white,
                  label: Text('Skor $bestScore'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            quiz.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.body(context),
          ),
          const SizedBox(height: 12),
          Text(
            '${quiz.questions.length} soal · ${Helpers.formatMinutes(quiz.durationMinutes)}',
            style: AppTextStyles.caption(context),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  label: bestScore == null ? 'Mulai Quiz' : 'Ulangi Quiz',
                  icon: Icons.play_arrow_rounded,
                  onPressed: onStart,
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: onOpenMaterial,
                style: OutlinedButton.styleFrom(
                  foregroundColor: c.textPrimary,
                  side: BorderSide(color: c.cardBorder),
                  minimumSize: const Size(0, AppSpacing.minTap),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Materi'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AttemptTile extends StatelessWidget {
  const _AttemptTile({required this.attempt, required this.onTap});

  final QuizAttempt attempt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    return Material(
      color: c.emptyBg,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusInner),
        side: BorderSide(color: c.cardBorder),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(
                attempt.passed
                    ? Icons.check_circle_rounded
                    : Icons.refresh_rounded,
                color: attempt.passed ? context.tone : c.highlight,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(attempt.quizTitle,
                        style: AppTextStyles.itemTitle(context)),
                    Text(
                      'Benar ${attempt.correctCount}/${attempt.totalQuestions} · ${Helpers.relativeDay(attempt.completedAt)}',
                      style: AppTextStyles.caption(context),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: c.accent.withAlpha(55),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Nilai ${attempt.score}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Halaman pengerjaan soal satu paket quiz (daftar soal, pilih jawaban, submit).
class QuizSessionPage extends StatefulWidget {
  const QuizSessionPage({super.key, required this.quizId});

  final String quizId;

  @override
  State<QuizSessionPage> createState() => _QuizSessionPageState();
}

class _QuizSessionPageState extends State<QuizSessionPage> {
  int _currentIndex = 0;
  final Map<String, int> _answers = {};

  Future<void> _confirmAndSubmit(Quiz quiz) async {
    final answered = _answers.length;
    final total = quiz.questions.length;
    final remaining = total - answered;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Submit jawaban quiz?'),
        content: Text(
          remaining == 0
              ? 'Semua $total soal sudah terjawab. Nilai dan pembahasan akan langsung ditampilkan.'
              : 'Kamu sudah menjawab $answered dari $total soal ($remaining soal belum dijawab). Tetap submit sekarang?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Periksa lagi'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Submit Jawaban'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final userId = authProvider.currentUser?.id ?? '';
    final attempt = quizService.submitQuiz(
      userId: userId,
      quiz: quiz,
      answers: _answers,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(
          attempt.unlockedBadgeTitles.isEmpty
              ? 'Quiz selesai! Nilai kamu ${attempt.score}.'
              : 'Quiz selesai! Nilai ${attempt.score} · Badge baru: ${attempt.unlockedBadgeTitles.join(', ')} 🎉',
        ),
      ),
    );

    Navigator.of(context).pushReplacementNamed(
      AppRoutes.quizResult,
      arguments: attempt,
    );
  }

  @override
  Widget build(BuildContext context) {
    final quiz = quizService.byId(widget.quizId);
    if (quiz == null) {
      return Scaffold(
        appBar: const CustomAppBar(title: Text('Quiz')),
        body: AppErrorWidget(
          message: 'Paket quiz tidak ditemukan.',
          retryLabel: 'Kembali',
          onRetry: () => Navigator.of(context).pop(),
        ),
      );
    }

    final c = context.cc;
    final total = quiz.questions.length;
    final question = quiz.questions[_currentIndex];
    final answeredCount = _answers.length;
    final progress = total == 0 ? 0.0 : answeredCount / total;

    return Scaffold(
      appBar: CustomAppBar(
        title: Text(
          quiz.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Progres pengerjaan quiz
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Terjawab $answeredCount dari $total soal',
                        style: AppTextStyles.caption(context),
                      ),
                      Text(
                        '${(progress * 100).round()}%',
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
                      value: progress,
                      minHeight: 8,
                      backgroundColor: c.badgeBg,
                      color: c.accent,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Navigasi nomor soal
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var i = 0; i < total; i++)
                        ChoiceChip(
                          label: Text('${i + 1}'),
                          selected: i == _currentIndex,
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _currentIndex = i),
                          backgroundColor: _answers.containsKey(quiz.questions[i].id)
                              ? context.cs.primary.withAlpha(45)
                              : c.cardColor,
                          selectedColor: c.accent,
                          side: BorderSide(color: c.cardBorder),
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: i == _currentIndex
                                ? c.onAccent
                                : c.textPrimary,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.gap),

                  QuestionCard(
                    index: _currentIndex,
                    total: total,
                    question: question,
                    selectedOption: _answers[question.id],
                    onSelect: (opt) =>
                        setState(() => _answers[question.id] = opt),
                  ),
                  const SizedBox(height: 20),

                  // Tombol navigasi soal & Submit
                  Row(
                    children: [
                      if (_currentIndex > 0)
                        OutlinedButton.icon(
                          onPressed: () => setState(() => _currentIndex--),
                          icon: const Icon(Icons.arrow_back_rounded, size: 18),
                          label: const Text('Sebelumnya'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: c.textPrimary,
                            side: BorderSide(color: c.cardBorder),
                            minimumSize: const Size(0, AppSpacing.minTap),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      const Spacer(),
                      if (_currentIndex < total - 1)
                        CustomButton(
                          label: 'Soal Berikutnya',
                          icon: Icons.arrow_forward_rounded,
                          expand: false,
                          onPressed: () => setState(() => _currentIndex++),
                        )
                      else
                        CustomButton(
                          label: 'Submit Jawaban',
                          icon: Icons.check_circle_rounded,
                          expand: false,
                          onPressed: () => _confirmAndSubmit(quiz),
                        ),
                    ],
                  ),
                  if (_currentIndex < total - 1) ...[
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => _confirmAndSubmit(quiz),
                        child: const Text('Selesai & Submit Sekarang'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
