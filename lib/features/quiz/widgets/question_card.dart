// =====================================================================
// question_card.dart — kartu satu soal kuis + grup pilihan jawaban
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../models/quiz_model.dart';
import 'answer_option.dart';

class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.index,
    required this.total,
    required this.question,
    required this.selectedOption,
    required this.onSelect,
  });

  final int index;
  final int total;
  final QuizQuestion question;
  final int? selectedOption;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.cardColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        border: Border.all(color: c.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: c.badgeBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Soal ${index + 1} dari $total',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: context.tone,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            question.prompt,
            style: AppTextStyles.sectionTitle(context).copyWith(height: 1.45),
          ),
          const SizedBox(height: 16),
          RadioGroup<int>(
            groupValue: selectedOption,
            onChanged: (value) {
              if (value != null) onSelect(value);
            },
            child: Column(
              children: [
                for (var i = 0; i < question.options.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: i == question.options.length - 1 ? 0 : 10,
                    ),
                    child: AnswerOption(
                      index: i,
                      label: question.options[i],
                      selected: selectedOption == i,
                      onTap: () => onSelect(i),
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
