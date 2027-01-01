import 'package:shared_preferences/shared_preferences.dart';

import '../data/ask_scholar_models.dart';
import '../data/scholars.dart';

/// Local-first store for Ask-a-Scholar: loads/saves the user's questions
/// in SharedPreferences (same pattern as QuranPrefsRepository), exposes
/// the scholar panel and FAQ datasets, and validates submissions.
///
/// When the Supabase integration lands, [submit] additionally enqueues
/// the question for sync (the local copy stays as the offline outbox),
/// and answers arrive by updating the stored record's status/answer.
class AskScholarService {
  AskScholarService(this._prefs);

  final SharedPreferences _prefs;

  static const _kQuestions = 'ask_scholar_questions_v1';

  /// Minimum trimmed length for a question to be worth sending.
  static const minQuestionLength = 10;

  List<Scholar> scholars() => kScholars;

  List<FaqItem> faqItems() => kFaqItems;

  List<ScholarQuestion> loadQuestions() =>
      ScholarQuestion.decodeList(_prefs.getString(_kQuestions));

  Future<void> _saveQuestions(List<ScholarQuestion> questions) =>
      _prefs.setString(_kQuestions, ScholarQuestion.encodeList(questions));

  /// Validates and stores a new question, returning it (status pending).
  ///
  /// Throws [ArgumentError] when the trimmed question is shorter than
  /// [minQuestionLength] — the screen maps that to its localized hint.
  Future<ScholarQuestion> submit({
    required String question,
    String? name,
    required String categoryId,
  }) async {
    final trimmed = question.trim();
    if (trimmed.length < minQuestionLength) {
      throw ArgumentError('question-too-short');
    }
    final known = kScholarQuestionCategories.any((c) => c.id == categoryId);
    final created = ScholarQuestion(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      question: trimmed,
      name: (name?.trim().isEmpty ?? true) ? null : name!.trim(),
      categoryId: known ? categoryId : 'other',
      createdAt: DateTime.now(),
    );
    final questions = [...loadQuestions(), created];
    await _saveQuestions(questions);
    return created;
  }

  /// Marks a stored question answered. Used by the future sync path and
  /// by tests; harmless today (no caller invents answers in the UI).
  Future<void> markAnswered(String questionId, String answer) async {
    final questions = loadQuestions();
    var changed = false;
    final updated = [
      for (final q in questions)
        if (q.id == questionId)
          (changed = true)
              ? q.copyWith(
                  status: ScholarQuestionStatus.answered,
                  answer: answer,
                )
              : q
        else
          q,
    ];
    if (changed) await _saveQuestions(updated);
  }

  Future<void> deleteQuestion(String questionId) async {
    final questions = [
      for (final q in loadQuestions())
        if (q.id != questionId) q,
    ];
    await _saveQuestions(questions);
  }

  /// Convenience constructor for screens: resolves SharedPreferences
  /// once, mirroring how the app wires feature repositories in main().
  static Future<AskScholarService> create() async {
    return AskScholarService(await SharedPreferences.getInstance());
  }
}
