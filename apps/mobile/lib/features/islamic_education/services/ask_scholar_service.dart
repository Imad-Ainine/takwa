import 'package:shared_preferences/shared_preferences.dart';
import 'package:takwa/core/supabase/supabase_service.dart';

import '../data/ask_scholar_models.dart';
import '../data/scholars.dart';

/// Pushes one question to the server; resolves with the server id.
typedef ScholarQuestionSubmitter =
    Future<String> Function({
      required String question,
      String? name,
      required String categoryId,
    });

/// Fetches the signed-in user's server-side questions (raw rows).
typedef ScholarQuestionsFetcher =
    Future<List<Map<String, dynamic>>> Function();

/// Deletes one server-side question by id.
typedef ScholarQuestionDeleter = Future<void> Function(String questionId);

/// Fetches the scholar panel (raw rows).
typedef ScholarsFetcher = Future<List<Map<String, dynamic>>> Function();

/// Ask-a-Scholar store: the on-device outbox plus best-effort sync to
/// the `scholar_questions` table (migration
/// 20261001120000_add_scholars_and_scholar_questions.sql).
///
/// Local-first contract is unchanged: [submit] always persists
/// locally first, then pushes when a remote submitter is wired —
/// swapping the local id for the server uuid on success and keeping
/// the local copy as an offline outbox on failure. [syncQuestions]
/// merges server rows (answers included) over the local store;
/// unsynced local questions survive the merge. All remote failures
/// are swallowed: offline, guest mode, or a not-yet-applied
/// migration must never break asking a question.
class AskScholarService {
  AskScholarService(
    this._prefs, {
    this.remoteSubmit,
    this.remoteFetchMine,
    this.remoteDelete,
    this.remoteFetchScholars,
  });

  factory AskScholarService.fromSupabase(
    SharedPreferences prefs,
    SupabaseService service,
  ) => AskScholarService(
    prefs,
    remoteSubmit: service.submitScholarQuestion,
    remoteFetchMine: service.getMyScholarQuestions,
    remoteDelete: service.deleteScholarQuestion,
    remoteFetchScholars: service.getScholars,
  );

  final SharedPreferences _prefs;
  final ScholarQuestionSubmitter? remoteSubmit;
  final ScholarQuestionsFetcher? remoteFetchMine;
  final ScholarQuestionDeleter? remoteDelete;
  final ScholarsFetcher? remoteFetchScholars;

  static const _kQuestions = 'ask_scholar_questions_v1';

  /// Minimum trimmed length for a question to be worth sending.
  static const minQuestionLength = 10;

  /// The bundled panel — always available offline.
  List<Scholar> scholars() => kScholars;

  /// Server panel when reachable and non-empty, bundled otherwise.
  Future<List<Scholar>> fetchScholars() async {
    final fetcher = remoteFetchScholars;
    if (fetcher == null) return kScholars;
    try {
      final rows = await fetcher();
      final remote = [for (final row in rows) Scholar.fromServerRow(row)];
      return remote.isEmpty ? kScholars : remote;
    } catch (_) {
      return kScholars;
    }
  }

  List<FaqItem> faqItems() => kFaqItems;

  List<ScholarQuestion> loadQuestions() =>
      ScholarQuestion.decodeList(_prefs.getString(_kQuestions));

  Future<void> _saveQuestions(List<ScholarQuestion> questions) =>
      _prefs.setString(_kQuestions, ScholarQuestion.encodeList(questions));

  /// Validates and stores a new question, returning it (status
  /// pending). When a remote submitter is wired, the question is also
  /// pushed and the returned copy carries the server id; a failed
  /// push leaves the local (timestamp-id) copy in the outbox for the
  /// next [syncQuestions] pass.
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
    var questions = [...loadQuestions(), created];
    await _saveQuestions(questions);

    final submitter = remoteSubmit;
    if (submitter != null) {
      try {
        final serverId = await submitter(
          question: trimmed,
          name: created.name,
          categoryId: created.categoryId,
        );
        if (serverId.isNotEmpty) {
          questions = [
            for (final q in questions)
              q.id == created.id ? q.copyWith(id: serverId) : q,
          ];
          await _saveQuestions(questions);
          return created.copyWith(id: serverId);
        }
      } catch (_) {
        // Offline (or signed out): the local copy stays as the outbox.
      }
    }
    return created;
  }

  /// Merges server-side questions (including scholar answers) into
  /// the local store and returns the merged list in stored order.
  /// Local questions the server doesn't know yet (unsynced outbox
  /// entries) are kept. Falls back to the local list on any failure.
  Future<List<ScholarQuestion>> syncQuestions() async {
    final fetcher = remoteFetchMine;
    if (fetcher == null) return loadQuestions();
    try {
      final rows = await fetcher();
      final remote = [
        for (final row in rows) ScholarQuestion.fromServerRow(row),
      ];
      final remoteIds = {for (final q in remote) q.id};
      final merged = [
        ...remote,
        for (final q in loadQuestions())
          if (!remoteIds.contains(q.id)) q,
      ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      await _saveQuestions(merged);
      return loadQuestions();
    } catch (_) {
      return loadQuestions();
    }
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
    final deleter = remoteDelete;
    if (deleter != null) {
      try {
        await deleter(questionId);
      } catch (_) {
        // Local copy is already gone; a stale server row is harmless.
      }
    }
  }

  /// Convenience constructor for screens: resolves SharedPreferences
  /// once, mirroring how the app wires feature repositories in main().
  /// Pass [supabase] to enable sync; omit it for the pure local store.
  static Future<AskScholarService> create({SupabaseService? supabase}) async {
    final prefs = await SharedPreferences.getInstance();
    return supabase == null
        ? AskScholarService(prefs)
        : AskScholarService.fromSupabase(prefs, supabase);
  }
}
