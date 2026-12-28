// =====================================================================
// quiz_model.dart — model soal, quiz, dan hasil pengerjaan (QuizAttempt)
// =====================================================================

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class Quiz {
  const Quiz({
    required this.id,
    required this.materialId,
    required this.title,
    required this.category,
    required this.description,
    required this.durationMinutes,
    required this.questions,
  });

  final String id;
  final String materialId;
  final String title;
  final String category;
  final String description;
  final int durationMinutes;
  final List<QuizQuestion> questions;
}

class QuizAttempt {
  const QuizAttempt({
    required this.id,
    required this.quizId,
    required this.quizTitle,
    required this.category,
    required this.completedAt,
    required this.answers,
    required this.correctCount,
    required this.totalQuestions,
    required this.score,
    this.unlockedBadgeTitles = const [],
  });

  final String id;
  final String quizId;
  final String quizTitle;
  final String category;
  final DateTime completedAt;
  final Map<String, int> answers;
  final int correctCount;
  final int totalQuestions;
  final int score;
  final List<String> unlockedBadgeTitles;

  bool get passed => score >= 70;
}
