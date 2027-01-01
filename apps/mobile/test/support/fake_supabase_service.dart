// An in-memory implementation of SupabaseService for tests, standing in
// for a real Supabase backend. Behavior (upsert-by-key semantics, filters)
// mirrors what SupabaseClientService actually does against Postgres, just
// backed by Dart collections instead of network calls.

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:takwa/core/supabase/supabase_service.dart'
    show SupabaseService, CircleOperationException, NotAuthenticatedException;

class FakeSupabaseService implements SupabaseService {
  // Keyed storage, mirroring each table's real unique constraint.
  final Map<String, Map<String, dynamic>> dailyRecordsByDate = {};
  final List<Map<String, dynamic>> prohibitionLogs = [];
  final Map<int, Map<String, dynamic>> customIbadah = {};
  final List<Map<String, dynamic>> customIbadahLogs = [];
  final Map<String, Map<String, dynamic>> achievementsByType = {};
  Map<String, dynamic>? settings;
  Map<String, dynamic>? userStats;
  final Map<int, Map<String, dynamic>> remindersByLocalId = {};
  final Map<String, Map<String, dynamic>> userAdhkarById = {};
  final Map<String, Map<String, dynamic>> userDuasById = {};
  final List<Map<String, dynamic>> communityAdhkar = [];
  final List<Map<String, dynamic>> communityDuas = [];
  final List<Map<String, dynamic>> books = [];
  final Map<String, Map<String, dynamic>> bookProgressByBookId = {};
  final Map<String, Map<String, dynamic>> pdfSessionsByBookId = {};
  // Keyed by "surahNum:ayahNum", mirroring the real table's unique constraint.
  final Map<String, Map<String, dynamic>> quranBookmarksByKey = {};
  Map<String, dynamic>? quranLastRead;
  final Map<String, Map<String, dynamic>> khatmaSessionsById = {};

  /// Calls made, in order — lets a test assert what was pushed without
  /// caring about internal storage shape (e.g. "was upsertDailyRecord
  /// called for 2026-01-01 with fajr_status performed?").
  final List<String> callLog = [];

  /// When true, the Quran/Khatma *push* methods throw instead of storing,
  /// simulating an offline or failing backend so the callers' outbox
  /// retry/delete-journal paths can be exercised.
  bool failQuranPushes = false;

  /// When true, `upsertDailyRecord` throws the same way the real service does
  /// for a session that ended after SyncManager's signed-in check — which is
  /// exactly the moment the outbox entry must NOT be cleared.
  bool signedOutDuringPush = false;

  /// Remote `qada_counters` rows keyed by prayer_name, mirroring how
  /// [dailyRecordsByDate] stores daily records. Tests seed this directly
  /// to simulate another device's counters.
  final Map<String, Map<String, dynamic>> qadaCountersByPrayer = {};

  /// When true, `upsertQadaCounter` throws (simulated failing backend) so
  /// the SyncOutbox pending/retry path can be exercised.
  bool failQadaPushes = false;

  void _maybeFailQuranPush() {
    if (failQuranPushes) throw Exception('fake offline');
  }

  static String _dateStr(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-'
      '${dt.month.toString().padLeft(2, '0')}-'
      '${dt.day.toString().padLeft(2, '0')}';

  // ─────────────── AUTH (not exercised by fullSync; no-ops) ───────────────
  @override
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String username,
  }) => throw UnimplementedError('not used by these tests');

  @override
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) => throw UnimplementedError('not used by these tests');

  @override
  Future<AuthResponse?> signInWithGoogle() =>
      throw UnimplementedError('not used by these tests');

  @override
  Future<void> signOut() async {}

  @override
  Future<void> updateProfile(Map<String, dynamic> data) async {
    callLog.add('updateProfile');
  }

  // ─────────────── DATA ───────────────
  @override
  Future<void> upsertDailyRecord(Map<String, dynamic> record) async {
    if (signedOutDuringPush) throw const NotAuthenticatedException();
    callLog.add('upsertDailyRecord:${record['date']}');
    dailyRecordsByDate[record['date'] as String] = Map.of(record);
  }

  @override
  Future<void> upsertQadaCounter(Map<String, dynamic> counter) async {
    if (failQadaPushes) {
      throw Exception('fake qada push failure');
    }
    callLog.add('upsertQadaCounter:${counter['prayer_name']}');
    qadaCountersByPrayer[counter['prayer_name'] as String] = Map.of(counter);
  }

  @override
  Future<List<Map<String, dynamic>>> getQadaCounters() async {
    return qadaCountersByPrayer.values
        .map((row) => Map<String, dynamic>.of(row))
        .toList();
  }

  @override
  Future<List<Map<String, dynamic>>> getRecordsRange({
    required DateTime from,
    required DateTime to,
  }) async {
    final fromStr = _dateStr(from);
    final toStr = _dateStr(to);
    return dailyRecordsByDate.entries
        .where(
          (e) => e.key.compareTo(fromStr) >= 0 && e.key.compareTo(toStr) <= 0,
        )
        .map((e) => e.value)
        .toList();
  }

  @override
  Future<Map<String, dynamic>?> getSettings() async => settings;

  @override
  Future<void> updateSettings(Map<String, dynamic> newSettings) async {
    callLog.add('updateSettings');
    settings = {...?settings, ...newSettings};
  }

  @override
  Future<void> updateUserStats({
    required int totalPoints,
    required int currentStreak,
    required int longestStreak,
    required int quranPages,
  }) async {
    callLog.add('updateUserStats');
    userStats = {
      'total_points': totalPoints,
      'current_streak': currentStreak,
      'highest_streak': longestStreak,
      'quran_pages': quranPages,
    };
  }

  // ─────────────── PROHIBITIONS ───────────────
  @override
  Future<void> upsertProhibitionLog(Map<String, dynamic> log) async {
    callLog.add('upsertProhibitionLog');
    prohibitionLogs.removeWhere(
      (l) =>
          l['record_id'] == log['record_id'] &&
          l['category'] == log['category'],
    );
    prohibitionLogs.add(Map.of(log));
  }

  @override
  Future<List<Map<String, dynamic>>> getProhibitionLogs({
    required DateTime from,
    required DateTime to,
  }) async {
    final fromStr = _dateStr(from);
    final toStr = _dateStr(to);
    return prohibitionLogs
        .where(
          (l) =>
              (l['date'] as String).compareTo(fromStr) >= 0 &&
              (l['date'] as String).compareTo(toStr) <= 0,
        )
        .toList();
  }

  // ─────────────── CUSTOM IBADAH ───────────────
  @override
  Future<void> upsertCustomIbadah(Map<String, dynamic> ibadah) async {
    callLog.add('upsertCustomIbadah:${ibadah['id']}');
    customIbadah[ibadah['id'] as int] = Map.of(ibadah);
  }

  @override
  Future<List<Map<String, dynamic>>> getCustomIbadah() async =>
      customIbadah.values.toList();

  @override
  Future<void> upsertCustomIbadahLog(Map<String, dynamic> log) async {
    callLog.add('upsertCustomIbadahLog');
    customIbadahLogs.removeWhere(
      (l) => l['ibadah_id'] == log['ibadah_id'] && l['date'] == log['date'],
    );
    customIbadahLogs.add(Map.of(log));
  }

  @override
  Future<void> deleteCustomIbadah(int id) async {
    callLog.add('deleteCustomIbadah:$id');
    customIbadah.remove(id);
  }

  @override
  Future<List<Map<String, dynamic>>> getCustomIbadahLogs({
    required DateTime from,
    required DateTime to,
  }) async {
    final fromStr = _dateStr(from);
    final toStr = _dateStr(to);
    return customIbadahLogs
        .where(
          (l) =>
              (l['date'] as String).compareTo(fromStr) >= 0 &&
              (l['date'] as String).compareTo(toStr) <= 0,
        )
        .toList();
  }

  // ─────────────── ACHIEVEMENTS ───────────────
  @override
  Future<void> upsertAchievement(Map<String, dynamic> achievement) async {
    callLog.add('upsertAchievement:${achievement['type']}');
    achievementsByType[achievement['type'] as String] = Map.of(achievement);
  }

  @override
  Future<List<Map<String, dynamic>>> getEarnedAchievements() async =>
      achievementsByType.values.toList();

  // ─────────────── USER PERSONAL ADHKAR ───────────────
  @override
  Future<List<Map<String, dynamic>>> getUserAdhkar() async =>
      userAdhkarById.values.toList();

  @override
  Future<void> addUserAdhkar({
    String? id,
    required String textAr,
    int count = 1,
    String categoryHint = 'general',
  }) async {
    final key = id ?? 'generated-${userAdhkarById.length}';
    userAdhkarById[key] = {
      'id': key,
      'text_ar': textAr,
      'count': count,
      'category_hint': categoryHint,
    };
  }

  @override
  Future<void> deleteUserAdhkar(String id) async {
    userAdhkarById.remove(id);
  }

  // ─────────────── USER PERSONAL DUAS ───────────────
  @override
  Future<List<Map<String, dynamic>>> getUserDuas() async =>
      userDuasById.values.toList();

  @override
  Future<void> addUserDua({
    String? id,
    required String titleAr,
    required String textAr,
    String occasion = '',
    String source = '',
    String emoji = '🤲',
  }) async {
    final key = id ?? 'generated-${userDuasById.length}';
    userDuasById[key] = {
      'id': key,
      'title_ar': titleAr,
      'text_ar': textAr,
      'occasion': occasion,
      'source': source,
      'emoji': emoji,
    };
  }

  @override
  Future<void> deleteUserDua(String id) async {
    userDuasById.remove(id);
  }

  // ─────────────── COMMUNITY ADHKAR / DUAS ───────────────
  @override
  Future<List<Map<String, dynamic>>> getCommunityAdhkar() async =>
      communityAdhkar;

  @override
  Future<void> likeAdhkar(String id) async {}

  @override
  Future<void> shareAdhkarToCommunity({
    required String textAr,
    int count = 1,
    String categoryHint = 'general',
  }) async {
    communityAdhkar.add({'text_ar': textAr, 'count': count, 'likes': 0});
  }

  @override
  Future<List<Map<String, dynamic>>> getCommunityDuas() async => communityDuas;

  @override
  Future<void> likeDua(String id) async {}

  @override
  Future<void> shareDuaToCommunity({
    required String titleAr,
    required String textAr,
    String occasion = '',
    String source = '',
    String emoji = '🤲',
  }) async {
    communityDuas.add({'title_ar': titleAr, 'text_ar': textAr, 'likes': 0});
  }

  // ─────────────── BOOKS & READING PROGRESS ───────────────
  @override
  Future<List<Map<String, dynamic>>> getBooks() async => books;

  @override
  Future<void> upsertBookProgress(
    String bookId,
    Map<String, dynamic> data,
  ) async {
    bookProgressByBookId[bookId] = {...?bookProgressByBookId[bookId], ...data};
  }

  @override
  Future<List<Map<String, dynamic>>> getAllBookProgress() async =>
      bookProgressByBookId.values.toList();

  // ─────────────── PDF SESSION ───────────────
  @override
  Future<void> upsertPdfSession(
    String bookId,
    int pdfPage,
    int totalPdfPages,
    int readingSeconds,
  ) async {
    pdfSessionsByBookId[bookId] = {
      'pdf_page': pdfPage,
      'total_pdf_pages': totalPdfPages,
      'reading_seconds': readingSeconds,
    };
  }

  @override
  Future<Map<String, dynamic>?> getPdfSession(String bookId) async =>
      pdfSessionsByBookId[bookId];

  // ─────────────── REMINDERS ───────────────
  @override
  Future<void> upsertReminder(Map<String, dynamic> data) async {
    callLog.add('upsertReminder');
    remindersByLocalId[data['local_id'] as int] = Map.of(data);
  }

  @override
  Future<void> deleteReminder(int localId) async {
    callLog.add('deleteReminder:$localId');
    remindersByLocalId.remove(localId);
  }

  @override
  Future<List<Map<String, dynamic>>> getReminders() async =>
      remindersByLocalId.values.toList();

  // ─────────────── QURAN (bookmarks, last read, khatma sessions) ───────────────
  @override
  Future<void> upsertQuranBookmark(Map<String, dynamic> bookmark) async {
    _maybeFailQuranPush();
    callLog.add('upsertQuranBookmark');
    final key = '${bookmark['surah_num']}:${bookmark['ayah_num']}';
    quranBookmarksByKey[key] = Map.of(bookmark);
  }

  @override
  Future<void> deleteQuranBookmark(int surahNum, int ayahNum) async {
    _maybeFailQuranPush();
    callLog.add('deleteQuranBookmark');
    quranBookmarksByKey.remove('$surahNum:$ayahNum');
  }

  @override
  Future<List<Map<String, dynamic>>> getQuranBookmarks() async =>
      quranBookmarksByKey.values.toList();

  @override
  Future<void> upsertQuranLastRead(Map<String, dynamic> lastRead) async {
    _maybeFailQuranPush();
    callLog.add('upsertQuranLastRead');
    quranLastRead = Map.of(lastRead);
  }

  @override
  Future<Map<String, dynamic>?> getQuranLastRead() async => quranLastRead;

  @override
  Future<void> upsertKhatmaSession(Map<String, dynamic> session) async {
    _maybeFailQuranPush();
    callLog.add('upsertKhatmaSession:${session['id']}');
    khatmaSessionsById[session['id'] as String] = Map.of(session);
  }

  @override
  Future<void> deleteKhatmaSession(String id) async {
    _maybeFailQuranPush();
    callLog.add('deleteKhatmaSession:$id');
    khatmaSessionsById.remove(id);
  }

  @override
  Future<List<Map<String, dynamic>>> getKhatmaSessions() async =>
      khatmaSessionsById.values.toList();

  // ─────────────── FAMILY / COMMUNITY CIRCLES ───────────────
  final List<Map<String, dynamic>> circles = [];
  final List<Map<String, dynamic>> circleReactions = [];
  final List<Map<String, dynamic>> circleMessages = [];

  // Ask-a-Scholar / mosque community / circle challenges storage.
  final List<Map<String, dynamic>> scholars = [];
  final List<Map<String, dynamic>> scholarQuestions = [];
  final List<Map<String, dynamic>> mosqueReviews = [];
  final List<Map<String, dynamic>> volunteerApplications = [];
  final Map<String, Map<String, dynamic>> circleChallengeParticipations = {};

  static const _fakeUid = 'fake-current-user';

  @override
  Future<Map<String, dynamic>> createCircle(String name) async {
    final circle = {
      'id': 'circle-${circles.length + 1}',
      'name': name,
      'invite_code': 'CODE${circles.length + 1}',
      'owner_id': 'fake-user',
    };
    circles.add(circle);
    return circle;
  }

  @override
  Future<Map<String, dynamic>> joinCircleByCode(String inviteCode) async {
    return circles.firstWhere(
      (c) => c['invite_code'] == inviteCode,
      orElse: () => throw Exception('Invalid invite code'),
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getMyCircles() async => circles;

  @override
  Future<List<Map<String, dynamic>>> getCircleLeaderboard(
    String circleId,
  ) async => [];

  @override
  Future<void> updateCircleSharing({
    required String circleId,
    required bool shareStreak,
    required bool sharePoints,
    required bool shareChecklistDone,
    required bool shareQuranPages,
    required bool shareFasting,
  }) async {
    callLog.add('updateCircleSharing:$circleId');
  }

  @override
  Future<void> leaveCircle(String circleId) async {
    circles.removeWhere((c) => c['id'] == circleId);
  }

  @override
  Future<void> sendCircleReaction({
    required String circleId,
    required String toUserId,
    required String phraseKey,
  }) async {
    circleReactions.add({
      'circle_id': circleId,
      'to_user_id': toUserId,
      'phrase_key': phraseKey,
    });
  }

  @override
  Future<List<Map<String, dynamic>>> getCircleReactionsReceived(
    String circleId,
    String userId,
  ) async {
    return circleReactions
        .where((r) => r['circle_id'] == circleId && r['to_user_id'] == userId)
        .toList();
  }

  @override
  Future<List<Map<String, dynamic>>> getCircleMessages(
    String circleId, {
    int limit = 100,
  }) async {
    final mine = circleMessages
        .where((m) => m['circle_id'] == circleId)
        .toList()
      ..sort((a, b) => (a['created_at'] as String).compareTo(b['created_at'] as String));
    return mine.length > limit ? mine.sublist(mine.length - limit) : mine;
  }

  @override
  Future<void> sendCircleMessage({
    required String circleId,
    required String body,
  }) async {
    circleMessages.add({
      'id': 'msg-${circleMessages.length + 1}',
      'circle_id': circleId,
      'sender_id': 'fake-current-user',
      'body': body,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  // ─────────────── ASK A SCHOLAR ───────────────

  @override
  Future<List<Map<String, dynamic>>> getScholars() async =>
      scholars.where((s) => s['is_active'] != false).toList();

  @override
  Future<List<Map<String, dynamic>>> getMyScholarQuestions() async =>
      scholarQuestions.where((q) => q['user_id'] == _fakeUid).toList();

  @override
  Future<String> submitScholarQuestion({
    required String question,
    String? name,
    required String categoryId,
  }) async {
    final id = 'question-${scholarQuestions.length + 1}';
    scholarQuestions.add({
      'id': id,
      'user_id': _fakeUid,
      'scholar_id': null,
      'category_id': categoryId,
      'name': name,
      'question': question,
      'status': 'pending',
      'answer': null,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
    return id;
  }

  @override
  Future<void> deleteScholarQuestion(String questionId) async {
    scholarQuestions.removeWhere(
      (q) => q['id'] == questionId && q['user_id'] == _fakeUid,
    );
  }

  // ─────────────── MOSQUE COMMUNITY ───────────────

  @override
  Future<List<Map<String, dynamic>>> getMosqueReviews(
    String mosqueId,
  ) async => mosqueReviews
      .where((r) => r['mosque_id'] == mosqueId)
      .toList()
      .reversed
      .toList();

  @override
  Future<Map<String, dynamic>> addMosqueReview({
    required String mosqueId,
    required String authorName,
    required int rating,
    required String textEn,
    required String textAr,
  }) async {
    final row = {
      'id': 'review-${mosqueReviews.length + 1}',
      'mosque_id': mosqueId,
      'user_id': _fakeUid,
      'author_name': authorName,
      'rating': rating,
      'text_en': textEn,
      'text_ar': textAr,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    };
    mosqueReviews.add(row);
    return row;
  }

  @override
  Future<List<Map<String, dynamic>>> getMyVolunteerApplications() async =>
      volunteerApplications.where((a) => a['user_id'] == _fakeUid).toList();

  @override
  Future<void> applyToVolunteer({
    required String needId,
    required String mosqueId,
  }) async {
    final exists = volunteerApplications.any(
      (a) => a['need_id'] == needId && a['user_id'] == _fakeUid,
    );
    if (exists) return;
    volunteerApplications.add({
      'id': 'application-${volunteerApplications.length + 1}',
      'need_id': needId,
      'mosque_id': mosqueId,
      'user_id': _fakeUid,
      'status': 'pending',
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  @override
  Future<void> cancelVolunteerApplication(String needId) async {
    volunteerApplications.removeWhere(
      (a) => a['need_id'] == needId && a['user_id'] == _fakeUid,
    );
  }

  // ─────────────── CIRCLE CHALLENGES ───────────────

  @override
  Future<void> upsertCircleChallengeParticipation({
    required String circleId,
    required String challengeId,
    required int durationDays,
    required String joinedAt,
    required List<String> checkInDays,
  }) async {
    final key = '$circleId:$_fakeUid:$challengeId';
    circleChallengeParticipations[key] = {
      'circle_id': circleId,
      'user_id': _fakeUid,
      'challenge_id': challengeId,
      'display_name': 'Fake User',
      'duration_days': durationDays,
      'joined_at': joinedAt,
      'check_in_days': checkInDays,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
  }

  @override
  Future<List<Map<String, dynamic>>> getCircleChallengeParticipations({
    required String circleId,
    required String challengeId,
  }) async => circleChallengeParticipations.values
      .where(
        (r) => r['circle_id'] == circleId && r['challenge_id'] == challengeId,
      )
      .toList();

  @override
  Future<void> deleteCircleChallengeParticipation({
    required String circleId,
    required String challengeId,
  }) async {
    circleChallengeParticipations.remove(
      '$circleId:$_fakeUid:$challengeId',
    );
  }

  // ─────────────── CIRCLE OWNER CONTROLS ───────────────

  @override
  Future<void> renameCircle({
    required String circleId,
    required String newName,
  }) async {
    callLog.add('renameCircle:$circleId:$newName');
    final idx = circles.indexWhere((c) => c['id'] == circleId);
    if (idx == -1) throw const CircleOperationException('not_owner');
    circles[idx] = {...circles[idx], 'name': newName};
  }

  @override
  Future<void> deleteCircle(String circleId) async {
    callLog.add('deleteCircle:$circleId');
    circles.removeWhere((c) => c['id'] == circleId);
  }

  @override
  Future<void> removeCircleMember({
    required String circleId,
    required String userId,
  }) async {
    callLog.add('removeCircleMember:$circleId:$userId');
    // No-op in fake — members list is managed by the caller in tests
  }
}
