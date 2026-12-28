// =====================================================================
// quiz_result_page.dart — tampilan nilai quiz & pembahasan tiap soal
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../shared/widgets/section_card.dart';
import '../models/quiz_model.dart';
import '../services/quiz_service.dart';

class QuizResultPage extends StatelessWidget {
  const QuizResultPage({super.key, required this.attempt});

  final QuizAttempt attempt;

  @override
  Widget build(BuildContext context) {
    final quiz = quizService.byId(attempt.quizId);
    if (quiz == null) {
      return Scaffold(
        appBar: const CustomAppBar(title: Text('Hasil Quiz')),
        body: AppErrorWidget(
          message: 'Data pembahasan quiz tidak ditemukan.',
          retryLabel: 'Kembali',
          onRetry: () => Navigator.of(context).pop(),
        ),
      );
    }

    final c = context.cc;
    final ratio = attempt.score / 100.0;
    final wrongCount = attempt.totalQuestions - attempt.correctCount;
    final headline = attempt.score >= 85
        ? 'Luar Biasa! Penguasaan Sangat Baik'
        : attempt.passed
            ? 'Bagus! Kamu Lulus Quiz Ini'
            : 'Tetap Semangat! Yuk Tinjau Pembahasannya';

    return Scaffold(
      appBar: CustomAppBar(title: Text('Hasil · ${attempt.quizTitle}')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Kartu Nilai (CircularProgressIndicator)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: c.cardColor,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusCard),
                      border: Border.all(color: c.cardBorder),
                    ),
                    child: Column(
                      children: [
                        SizedBox(
                          width: 120,
                          height: 120,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              CircularProgressIndicator(
                                value: ratio,
                                strokeWidth: 10,
                                backgroundColor: c.badgeBg,
                                color: attempt.passed
                                    ? context.cs.primary
                                    : c.highlight,
                              ),
                              Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${attempt.score}',
                                      style: AppTextStyles.statValue(context),
                                    ),
                                    Text(
                                      'Nilai',
                                      style: AppTextStyles.caption(context),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          headline,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.sectionTitle(context),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Benar ${attempt.correctCount} · Salah $wrongCount · Total ${attempt.totalQuestions} soal',
                          style: AppTextStyles.body(context),
                        ),
                        if (attempt.unlockedBadgeTitles.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: c.highlight.withAlpha(38),
                              borderRadius: BorderRadius.circular(20),
                              border:
                                  Border.all(color: c.highlight.withAlpha(120)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.emoji_events_rounded,
                                    size: 18, color: c.highlight),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'Badge baru: ${attempt.unlockedBadgeTitles.join(', ')}',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
                          children: [
                            CustomButton(
                              label: 'Ulangi Quiz',
                              icon: Icons.replay_rounded,
                              expand: false,
                              onPressed: () {
                                Navigator.of(context).pushReplacementNamed(
                                  AppRoutes.quizSession,
                                  arguments: quiz.id,
                                );
                              },
                            ),
                            CustomButton(
                              label: 'Buka Materi Terkait',
                              icon: Icons.menu_book_rounded,
                              outlined: true,
                              expand: false,
                              onPressed: () {
                                Navigator.of(context).pushReplacementNamed(
                                  AppRoutes.materialDetail,
                                  arguments: quiz.materialId,
                                );
                              },
                            ),
                            OutlinedButton(
                              onPressed: () => Navigator.of(context).pop(),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: c.textPrimary,
                                side: BorderSide(color: c.cardBorder),
                                minimumSize: const Size(0, AppSpacing.minTap),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Selesai'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.gap),

                  // Pembahasan soal
                  SectionCard(
                    title: 'Pembahasan Soal',
                    child: Column(
                      children: [
                        for (var i = 0; i < quiz.questions.length; i++)
                          Padding(
                            padding: EdgeInsets.only(
                              bottom: i == quiz.questions.length - 1 ? 0 : 12,
                            ),
                            child: _ExplanationCard(
                              index: i + 1,
                              question: quiz.questions[i],
                              selectedIndex:
                                  attempt.answers[quiz.questions[i].id],
                            ),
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
  }
}

class _ExplanationCard extends StatelessWidget {
  const _ExplanationCard({
    required this.index,
    required this.question,
    required this.selectedIndex,
  });

  final int index;
  final QuizQuestion question;
  final int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    final isCorrect = selectedIndex == question.correctIndex;
    final statusColor = isCorrect ? context.cs.primary : context.cs.error;
    final userAnswer = selectedIndex == null
        ? 'Tidak dijawab'
        : question.options[selectedIndex!];
    final correctAnswer = question.options[question.correctIndex];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.emptyBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusInner),
        border: Border.all(color: statusColor.withAlpha(120)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                size: 18,
                color: statusColor,
              ),
              const SizedBox(width: 8),
              Text(
                'Soal $index · ${isCorrect ? 'Benar' : 'Perlu ditinjau'}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: statusColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(question.prompt, style: AppTextStyles.itemTitle(context)),
          const SizedBox(height: 8),
          Text(
            'Jawaban kamu: $userAnswer',
            style: AppTextStyles.caption(context).copyWith(
              color: isCorrect ? context.tone : context.cs.error,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (!isCorrect) ...[
            const SizedBox(height: 2),
            Text(
              'Jawaban benar: $correctAnswer',
              style: AppTextStyles.caption(context).copyWith(
                color: context.tone,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            'Pembahasan: ${question.explanation}',
            style: AppTextStyles.body(context),
          ),
        ],
      ),
    );
  }
}
