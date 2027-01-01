import 'dart:math';

import '../data/quiz_questions.dart';

/// Builds quiz rounds and scores them for the Islamic Quiz Game.
/// Pure logic (seedable randomness) so rounds are unit-testable.
class KidsGameService {
  const KidsGameService();

  static const roundSize = 5;

  /// Questions available in [category].
  List<QuizQuestion> poolFor(QuizCategory category) => [
    for (final q in kQuizQuestions)
      if (q.category == category) q,
  ];

  /// A shuffled round of up to [roundSize] questions from [category].
  /// [seed] makes the round reproducible (used in tests).
  List<QuizQuestion> buildRound(QuizCategory category, {int? seed}) {
    final pool = [...poolFor(category)];
    pool.shuffle(Random(seed ?? DateTime.now().microsecondsSinceEpoch));
    return pool.take(roundSize).toList();
  }

  /// Scores [answers] (chosen option index per question) against
  /// [round]: 1 point per correct answer.
  int scoreRound(List<QuizQuestion> round, List<int> answers) {
    var score = 0;
    for (var i = 0; i < round.length && i < answers.length; i++) {
      if (answers[i] == round[i].correctIndex) score++;
    }
    return score;
  }

  bool isCorrect(QuizQuestion question, int answerIndex) =>
      answerIndex == question.correctIndex;
}
