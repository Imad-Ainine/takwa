import 'dart:async';
import 'dart:developer' as developer;
import 'dart:io';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart'; // Added for secure config

/// All Supabase reads/writes the app makes, as an interface.
///
/// This exists so callers (SyncManager in particular) depend on an
/// injectable abstraction instead of a hard-wired [SupabaseClient] — the
/// production implementation is [SupabaseClientService] below; tests can
/// substitute an in-memory fake instead of talking to a real backend.
abstract class SupabaseService {
  // ─────────────── AUTH ───────────────
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String username,
  });

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  });

  Future<AuthResponse?> signInWithGoogle();

  Future<void> signOut();

  Future<void> updateProfile(Map<String, dynamic> data);

  // ─────────────── DATA ───────────────
  Future<void> upsertDailyRecord(Map<String, dynamic> record);

  Future<void> upsertQadaCounter(Map<String, dynamic> counter);

  Future<List<Map<String, dynamic>>> getQadaCounters();

  Future<List<Map<String, dynamic>>> getRecordsRange({
    required DateTime from,
    required DateTime to,
  });

  Future<Map<String, dynamic>?> getSettings();

  Future<void> updateSettings(Map<String, dynamic> settings);

  Future<void> updateUserStats({
    required int totalPoints,
    required int currentStreak,
    required int longestStreak,
    required int quranPages,
  });

  // ─────────────── PROHIBITIONS ───────────────
  Future<void> upsertProhibitionLog(Map<String, dynamic> log);

  Future<List<Map<String, dynamic>>> getProhibitionLogs({
    required DateTime from,
    required DateTime to,
  });

  // ─────────────── CUSTOM IBADAH ───────────────
  Future<void> upsertCustomIbadah(Map<String, dynamic> ibadah);

  Future<List<Map<String, dynamic>>> getCustomIbadah();

  Future<void> upsertCustomIbadahLog(Map<String, dynamic> log);

  Future<void> deleteCustomIbadah(int id);

  Future<List<Map<String, dynamic>>> getCustomIbadahLogs({
    required DateTime from,
    required DateTime to,
  });

  // ─────────────── ACHIEVEMENTS ───────────────
  Future<void> upsertAchievement(Map<String, dynamic> achievement);

  Future<List<Map<String, dynamic>>> getEarnedAchievements();

  // ─────────────── USER PERSONAL ADHKAR ───────────────
  Future<List<Map<String, dynamic>>> getUserAdhkar();

  Future<void> addUserAdhkar({
    String? id,
    required String textAr,
    int count = 1,
    String categoryHint = 'general',
  });

  Future<void> deleteUserAdhkar(String id);

  // ─────────────── USER PERSONAL DUAS ───────────────
  Future<List<Map<String, dynamic>>> getUserDuas();

  Future<void> addUserDua({
    String? id,
    required String titleAr,
    required String textAr,
    String occasion = '',
    String source = '',
    String emoji = '🤲',
  });

  Future<void> deleteUserDua(String id);

  // ─────────────── COMMUNITY ADHKAR ───────────────
  Future<List<Map<String, dynamic>>> getCommunityAdhkar();

  Future<void> likeAdhkar(String id);

  Future<void> shareAdhkarToCommunity({
    required String textAr,
    int count = 1,
    String categoryHint = 'general',
  });

  // ─────────────── COMMUNITY DUAS ───────────────
  Future<List<Map<String, dynamic>>> getCommunityDuas();

  Future<void> likeDua(String id);

  Future<void> shareDuaToCommunity({
    required String titleAr,
    required String textAr,
    String occasion = '',
    String source = '',
    String emoji = '🤲',
  });

  // ─────────────── BOOKS & READING PROGRESS ───────────────
  Future<List<Map<String, dynamic>>> getBooks();

  Future<void> upsertBookProgress(String bookId, Map<String, dynamic> data);

  Future<List<Map<String, dynamic>>> getAllBookProgress();

  // ─────────────── PDF SESSION (timer + page) ───────────────
  Future<void> upsertPdfSession(
    String bookId,
    int pdfPage,
    int totalPdfPages,
    int readingSeconds,
  );

  Future<Map<String, dynamic>?> getPdfSession(String bookId);

  // ─────────────── REMINDERS ───────────────
  Future<void> upsertReminder(Map<String, dynamic> data);

  Future<void> deleteReminder(int localId);

  Future<List<Map<String, dynamic>>> getReminders();

  // ─────────────── QURAN (bookmarks, last read, khatma sessions) ───────────────
  Future<void> upsertQuranBookmark(Map<String, dynamic> bookmark);

  Future<void> deleteQuranBookmark(int surahNum, int ayahNum);

  Future<List<Map<String, dynamic>>> getQuranBookmarks();

  Future<void> upsertQuranLastRead(Map<String, dynamic> lastRead);

  Future<Map<String, dynamic>?> getQuranLastRead();

  Future<void> upsertKhatmaSession(Map<String, dynamic> session);

  Future<void> deleteKhatmaSession(String id);

  Future<List<Map<String, dynamic>>> getKhatmaSessions();

  // ─────────────── FAMILY / COMMUNITY CIRCLES ───────────────
  // See docs/specs/family-community-features.md. Every one of these calls a
  // SECURITY DEFINER RPC (migration 20260916120000_add_family_circles.sql)
  // rather than a raw table read/write — membership, invite-code validation
  // and the opt-in-only leaderboard fields all need server-side checks a
  // plain RLS policy can't express (see that migration's own comments).
  Future<Map<String, dynamic>> createCircle(String name);

  Future<Map<String, dynamic>> joinCircleByCode(String inviteCode);

  Future<List<Map<String, dynamic>>> getMyCircles();

  Future<List<Map<String, dynamic>>> getCircleLeaderboard(String circleId);

  Future<void> updateCircleSharing({
    required String circleId,
    required bool shareStreak,
    required bool sharePoints,
    required bool shareChecklistDone,
    required bool shareQuranPages,
    required bool shareFasting,
  });

  Future<void> leaveCircle(String circleId);

  Future<void> sendCircleReaction({
    required String circleId,
    required String toUserId,
    required String phraseKey,
  });

  /// Reactions this user has received in [circleId], most recent first —
  /// this is the read side of R6 in the spec ("deliver it ... to the
  /// recipient"). No RPC needed: the migration's own `circle_reactions`
  /// SELECT policy (`is_circle_member`) already permits this read directly.
  Future<List<Map<String, dynamic>>> getCircleReactionsReceived(
    String circleId,
    String userId,
  );

  // ─────────────── CIRCLE CHAT ───────────────
  // Backed by public.circle_messages (migration
  // 20260930120000_add_circle_messages.sql). RLS restricts both to
  // circle members; sending additionally requires sender = caller.

  /// Recent messages in [circleId], oldest first (chat order).
  Future<List<Map<String, dynamic>>> getCircleMessages(
    String circleId, {
    int limit = 100,
  });

  /// Posts [body] (1–1000 chars) to [circleId] as the signed-in user.
  /// Throws [NotAuthenticatedException] when signed out.
  Future<void> sendCircleMessage({
    required String circleId,
    required String body,
  });

  // ─────────────── ASK A SCHOLAR ───────────────
  // Backed by public.scholars / public.scholar_questions (migration
  // 20261001120000_add_scholars_and_scholar_questions.sql). Askers read
  // and delete their own questions; the linked scholar panel reads the
  // queue and answers (RLS via is_scholar()).

  /// Active panel entries, for the Ask-a-Scholar roster.
  Future<List<Map<String, dynamic>>> getScholars();

  /// The signed-in user's own questions, newest first — including
  /// answers once a scholar has replied.
  Future<List<Map<String, dynamic>>> getMyScholarQuestions();

  /// Asks a question as the signed-in user; returns the server id.
  /// Throws [NotAuthenticatedException] when signed out.
  Future<String> submitScholarQuestion({
    required String question,
    String? name,
    required String categoryId,
  });

  /// Deletes one of the caller's own questions.
  Future<void> deleteScholarQuestion(String questionId);

  // ─────────────── MOSQUE COMMUNITY ───────────────
  // Backed by public.mosque_reviews / public.volunteer_applications
  // (migration 20261001120500_add_mosque_reviews_volunteers_and_admins.sql).
  // Reviews are readable by every signed-in user; applications are
  // the applicant's own (plus mosque admins', server-side).

  /// Reviews for one curated mosque, newest first.
  Future<List<Map<String, dynamic>>> getMosqueReviews(String mosqueId);

  /// Adds a review as the signed-in user and returns the inserted row
  /// (server id + created_at). Throws [NotAuthenticatedException]
  /// when signed out.
  Future<Map<String, dynamic>> addMosqueReview({
    required String mosqueId,
    required String authorName,
    required int rating,
    required String textEn,
    required String textAr,
  });

  /// The caller's own volunteer applications.
  Future<List<Map<String, dynamic>>> getMyVolunteerApplications();

  /// Applies as the signed-in user to one volunteer need.
  /// Throws [NotAuthenticatedException] when signed out.
  Future<void> applyToVolunteer({
    required String needId,
    required String mosqueId,
  });

  /// Withdraws the caller's application to [needId].
  Future<void> cancelVolunteerApplication(String needId);

  // ─────────────── CIRCLE CHALLENGES ───────────────
  // Backed by public.circle_challenge_participations (migration
  // 20261001121000_add_circle_challenge_participations.sql). Rows are
  // visible to circle members only; each member writes only their own.

  /// Upserts the caller's progress row for one circle challenge.
  /// Throws [NotAuthenticatedException] when signed out.
  Future<void> upsertCircleChallengeParticipation({
    required String circleId,
    required String challengeId,
    required int durationDays,
    required String joinedAt,
    required List<String> checkInDays,
  });

  /// Every circle member's progress row for one challenge.
  Future<List<Map<String, dynamic>>> getCircleChallengeParticipations({
    required String circleId,
    required String challengeId,
  });

  /// Removes the caller's progress row (leaving the challenge).
  Future<void> deleteCircleChallengeParticipation({
    required String circleId,
    required String challengeId,
  });

  // ─────────────── CIRCLE OWNER CONTROLS ───────────────

  /// Rename a circle the caller owns. Throws [CircleOperationException] if
  /// the caller is not the owner or the name is invalid (empty, whitespace-only,
  /// or longer than 50 characters).
  Future<void> renameCircle({
    required String circleId,
    required String newName,
  });

  /// Delete a circle and all its [circle_members] rows atomically (server-side).
  /// Throws [CircleOperationException] if the caller is not the owner.
  Future<void> deleteCircle(String circleId);

  /// Remove a specific member from a circle the caller owns.
  /// Throws [CircleOperationException] if the caller is not the owner or
  /// tries to remove themselves.
  Future<void> removeCircleMember({
    required String circleId,
    required String userId,
  });
}

/// Thrown when a circle owner-control RPC returns a known Postgres error.
///
/// [code] is one of:
/// - `'not_owner'` — the caller does not own the circle
/// - `'invalid_name'` — the name is empty, whitespace-only, or > 50 characters
/// - `'cannot_remove_self'` — the owner attempted to remove their own membership
class CircleOperationException implements Exception {
  const CircleOperationException(this.code);

  /// Raw code string from the Postgres RAISE EXCEPTION message.
  final String code;

  @override
  String toString() => 'CircleOperationException($code)';
}

/// How many absent `user_settings` columns one push may skip before the error
/// is allowed to surface. A real migration gap costs one; beyond that the
/// payload is wrong in some other way and silence would hide it.
const _kMaxMissingColumnsDropped = 3;

/// The [settings] key PostgREST is rejecting because no column backs it, or
/// null when the error is not that kind.
///
/// [PostgrestException] reports a missing column two ways depending on the
/// route: `PGRST204` "Could not find the 'x' column of 'user_settings' in the
/// schema cache" from the schema cache, and Postgres `42703` "column ... does
/// not exist". Only a quoted name that is actually in [pushedKeys] is returned,
/// so no other failure — RLS, a constraint, a bad value type — can make a
/// setting get dropped.
@visibleForTesting
String? undefinedUserSettingsColumn(
  PostgrestException error,
  Iterable<String> pushedKeys,
) {
  final code = error.code;
  if (code != 'PGRST204' && code != '42703') return null;
  for (final match in _quotedNames.allMatches(error.message)) {
    final name = match.group(1);
    if (name != null && pushedKeys.contains(name)) return name;
  }
  return null;
}

final _quotedNames = RegExp(r'''['"]([A-Za-z_][A-Za-z0-9_]*)['"]''');

/// Thrown by the write methods below when there is no authenticated session.
///
/// The distinction matters for [SyncManager]: it clears a `SyncOutbox` entry
/// only after a push returns successfully. When these methods returned
/// normally for a signed-out user, an entry was deleted for data that was
/// never sent — a session that ends between the `currentUserProvider` check
/// and the push silently dropped those rows for good. Throwing keeps the entry
/// pending so the next signed-in pass retries it.
class NotAuthenticatedException implements Exception {
  const NotAuthenticatedException();

  @override
  String toString() => 'NotAuthenticatedException: no Supabase session';
}

/// Real implementation, talking to an injected [SupabaseClient].
class SupabaseClientService implements SupabaseService {
  SupabaseClientService(this._db);

  final SupabaseClient _db;

  String? get _uid => _db.auth.currentUser?.id;

  /// [uid] for a write that must not be silently skipped — see
  /// [NotAuthenticatedException].
  String get _requireUid => _uid ?? (throw const NotAuthenticatedException());

  /// Helper لإجراء الطلبات مع إعادة المحاولة في حال فشل الشبكة
  Future<T> _safeRequest<T>(Future<T> Function() request) async {
    int attempts = 0;
    const maxAttempts = 3;

    while (true) {
      attempts++;
      try {
        return await request();
      } on SocketException catch (e) {
        if (attempts >= maxAttempts) rethrow;
        developer.log(
          'Supabase Request failed (SocketException), retrying $attempts/$maxAttempts: $e',
          name: 'SupabaseService',
        );
        await Future.delayed(const Duration(seconds: 1));
      } on http.ClientException catch (e) {
        if (attempts >= maxAttempts) rethrow;
        developer.log(
          'Supabase Request failed (ClientException), retrying $attempts/$maxAttempts: $e',
          name: 'SupabaseService',
        );
        await Future.delayed(const Duration(seconds: 1));
      } catch (e) {
        // الأخطاء الأخرى نمررها مباشرة (مثل أخطاء الـ SQL أو الصلاحيات)
        rethrow;
      }
    }
  }

  // ─────────────── AUTH ───────────────
  @override
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    final res = await _db.auth.signUp(
      email: email,
      password: password,
      data: {'username': username, 'avatar_emoji': '🌙'},
    );
    if (res.user != null) {
      await _createProfile(res.user!, username);
    }
    return res;
  }

  @override
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _db.auth.signInWithPassword(email: email, password: password);
  }

  @override
  Future<AuthResponse?> signInWithGoogle() async {
    final webClientId = dotenv.env['SUPABASE_WEB_CLIENT_ID'];
    final iosClientId = dotenv.env['SUPABASE_IOS_CLIENT_ID'];

    if (webClientId == null || iosClientId == null) {
      throw 'Security Error: Google Client IDs are not configured in environment.';
    }

    final googleSignIn = GoogleSignIn(
      clientId: (Platform.isIOS || Platform.isMacOS) ? iosClientId : null,
      serverClientId: webClientId,
    );

    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) return null;

    final googleAuth = await googleUser.authentication;
    final accessToken = googleAuth.accessToken;
    final idToken = googleAuth.idToken;

    if (idToken == null) {
      throw 'No ID Token found.';
    }

    final res = await _db.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: accessToken,
    );

    // If it's a new user, internal profiles are handled by DB triggers
    // but we can ensure username is set if available
    if (res.user != null) {
      final username =
          googleUser.displayName ?? 'user_${res.user!.id.substring(0, 5)}';
      await _db.from('profiles').upsert({
        'id': res.user!.id,
        'username': username,
        'email': res.user!.email,
        'avatar_emoji': '🌙',
        'created_at': DateTime.now().toIso8601String(),
      });
    }

    return res;
  }

  @override
  Future<void> signOut() async {
    await GoogleSignIn().signOut();
    await _db.auth.signOut();
  }

  Future<void> _createProfile(User user, String username) async {
    await _db.from('profiles').upsert({
      'id': user.id,
      'username': username,
      'email': user.email,
      'avatar_emoji': '🌙',
      'created_at': DateTime.now().toIso8601String(),
    });

    // Default settings
    await _db.from('user_settings').upsert({
      'user_id': user.id,
      'madhab': 'shafi',
      'calc_method': 'MWL',
      'language': 'ar',
      'prayer_reminder': true,
      'pre_adhan_notif': true,
      'iqama_notif': true,
      'wake_up_before_fajr': false,
      'wake_up_time': '04:30',
      'morning_adhkar_reminder': true,
      'evening_adhkar_reminder': true,
      'adhkar_notif_enabled': true,
      'morning_adhkar_time': '06:30',
      'evening_adhkar_time': '17:00',
      'sleep_adhkar_time': '22:00',
      'after_fajr_adhkar': true,
      'after_asr_adhkar': true,
      'muhasaba_reminder': true,
      'evening_reminder_time': '21:00',
      'daily_duas_on': true,
      'special_reminders_on': true,
      'fasting_reminders_on': true,
      'ramadan_mode': false,
      'theme_mode': 'system',
      'adhan_sound': 'Adhan-Makkah.mp3',
      'overlay_popups_enabled': true,
      'adhan_screen_enabled': true,
      'popup_interval_minutes': 24,
      'adhan_mode': 'sound',
      'ongoing_notif_enabled': true,
      'auto_silent_after_adhan': false,
      'vibrate_with_adhan': false,
      'adhan_volume_level': 1.0,
      'silent_mode_enabled': false,
      'silent_duration_mins': 20,
      'silent_vibration_enabled': true,
      'silent_mode_alert_style': 'vibrate',
      'silent_adhan_prayers': 'fajr,dhuhr,asr,maghrib,isha,jumuah',
      'silent_notif_prayers': 'fajr,sunrise,dhuhr,asr,maghrib,isha,jumuah',
      'flip_to_silence_enabled': true,
      'adhan_alarm_enabled': true,
      'wake_screen_enabled': true,
    });
  }

  @override
  Future<void> updateProfile(Map<String, dynamic> data) async {
    final uid = _requireUid;

    await _safeRequest(() => _db.from('profiles').update(data).eq('id', uid));
  }

  // ─────────────── DATA ───────────────
  @override
  Future<void> upsertDailyRecord(Map<String, dynamic> record) async {
    final uid = _requireUid;

    await _safeRequest(
      () => _db.from('daily_records').upsert({
        ...record,
        'user_id': uid,
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'user_id,date'),
    );
  }

  @override
  Future<void> upsertQadaCounter(Map<String, dynamic> counter) async {
    final uid = _requireUid;

    // NOTE: unlike upsertDailyRecord, `updated_at` is NOT stamped here —
    // the caller passes the local row's own mutation timestamp so the
    // cross-device last-write-wins merge in SyncManager compares mutation
    // times, not push (or retry) times.
    await _safeRequest(
      () => _db.from('qada_counters').upsert(
        {...counter, 'user_id': uid},
        onConflict: 'user_id,prayer_name',
      ),
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getQadaCounters() async {
    final uid = _uid;
    if (uid == null) return [];

    final data = await _db
        .from('qada_counters')
        .select()
        .eq('user_id', uid);
    return List<Map<String, dynamic>>.from(data);
  }

  @override
  Future<List<Map<String, dynamic>>> getRecordsRange({
    required DateTime from,
    required DateTime to,
  }) async {
    final uid = _uid;
    if (uid == null) return [];

    final data = await _db
        .from('daily_records')
        .select()
        .eq('user_id', uid)
        .gte('date', _dateStr(from))
        .lte('date', _dateStr(to))
        .order('date', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  @override
  Future<Map<String, dynamic>?> getSettings() async {
    final uid = _uid;
    if (uid == null) return null;

    return await _safeRequest(
      () => _db.from('user_settings').select().eq('user_id', uid).maybeSingle(),
    );
  }

  @override
  Future<void> updateSettings(Map<String, dynamic> settings) async {
    final uid = _uid;
    if (uid == null) return;

    // We assume 'settings' contains snake_case keys mapped accurately using UserPreferences.toMap()
    final payload = <String, dynamic>{
      ...settings,
      'user_id': uid,
      'updated_at': DateTime.now().toIso8601String(),
    };

    // PostgREST rejects the *whole* upsert when the payload carries one key the
    // table has no column for, so a preference that ships ahead of its
    // migration silently freezes every other setting — twice in this table's
    // history (supabase/migrations/20260912130000_...). Sending the rest and
    // logging the gap keeps the row current; the pull side already ignores
    // unknown columns, so nothing here is lost once the migration lands.
    for (var dropped = 0; ; dropped++) {
      try {
        await _safeRequest(
          () =>
              _db.from('user_settings').upsert(payload, onConflict: 'user_id'),
        );
        return;
      } on PostgrestException catch (e) {
        final column = dropped < _kMaxMissingColumnsDropped
            ? undefinedUserSettingsColumn(e, payload.keys)
            : null;
        if (column == null) rethrow;
        payload.remove(column);
        developer.log(
          'user_settings has no column "$column" — pushed the other settings '
          'without it; add a migration for it',
          name: 'SupabaseService',
        );
      }
    }
  }

  @override
  Future<void> updateUserStats({
    required int totalPoints,
    required int currentStreak,
    required int longestStreak,
    required int quranPages,
  }) async {
    final uid = _uid;
    if (uid == null) return;

    await _db
        .from('profiles')
        .update({
          'total_points': totalPoints,
          'current_streak': currentStreak,
          'highest_streak': longestStreak,
          'quran_pages': quranPages,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', uid);
  }

  // ─────────────── PROHIBITIONS ───────────────
  @override
  Future<void> upsertProhibitionLog(Map<String, dynamic> log) async {
    final uid = _requireUid;

    await _safeRequest(
      () => _db.from('prohibitions_log').upsert({
        ...log,
        'user_id': uid,
      }, onConflict: 'record_id,category'),
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getProhibitionLogs({
    required DateTime from,
    required DateTime to,
  }) async {
    final uid = _uid;
    if (uid == null) return [];

    final data = await _db
        .from('prohibitions_log')
        .select()
        .eq('user_id', uid)
        .gte('date', _dateStr(from))
        .lte('date', _dateStr(to));
    return List<Map<String, dynamic>>.from(data);
  }

  // ─────────────── CUSTOM IBADAH ───────────────
  @override
  Future<void> upsertCustomIbadah(Map<String, dynamic> ibadah) async {
    final uid = _requireUid;

    await _safeRequest(
      () => _db.from('custom_ibadah').upsert({...ibadah, 'user_id': uid}),
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getCustomIbadah() async {
    final uid = _uid;
    if (uid == null) return [];

    final data = await _db.from('custom_ibadah').select().eq('user_id', uid);
    return List<Map<String, dynamic>>.from(data);
  }

  @override
  Future<void> upsertCustomIbadahLog(Map<String, dynamic> log) async {
    final uid = _requireUid;

    await _safeRequest(
      () => _db.from('custom_ibadah_log').upsert({...log, 'user_id': uid}),
    );
  }

  @override
  Future<void> deleteCustomIbadah(int id) async {
    final uid = _uid;
    if (uid == null) return;

    await _safeRequest(
      () => _db.from('custom_ibadah').delete().eq('id', id).eq('user_id', uid),
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getCustomIbadahLogs({
    required DateTime from,
    required DateTime to,
  }) async {
    final uid = _uid;
    if (uid == null) return [];

    final data = await _db
        .from('custom_ibadah_log')
        .select()
        .eq('user_id', uid)
        .gte('date', _dateStr(from))
        .lte('date', _dateStr(to));
    return List<Map<String, dynamic>>.from(data);
  }

  // ─────────────── ACHIEVEMENTS ───────────────
  @override
  Future<void> upsertAchievement(Map<String, dynamic> achievement) async {
    final uid = _requireUid;

    await _db.from('achievements').upsert({
      ...achievement,
      'user_id': uid,
      'earned_at': achievement['earned_at'] ?? DateTime.now().toIso8601String(),
    }, onConflict: 'user_id,type');
  }

  @override
  Future<List<Map<String, dynamic>>> getEarnedAchievements() async {
    final uid = _uid;
    if (uid == null) return [];

    final data = await _db.from('achievements').select().eq('user_id', uid);
    return List<Map<String, dynamic>>.from(data);
  }

  static String _dateStr(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  // ─────────────── USER PERSONAL ADHKAR ───────────────
  @override
  Future<List<Map<String, dynamic>>> getUserAdhkar() async {
    final uid = _uid;
    if (uid == null) return [];
    final data = await _db
        .from('user_adhkar')
        .select()
        .eq('user_id', uid)
        .order('created_at');
    return List<Map<String, dynamic>>.from(data);
  }

  @override
  Future<void> addUserAdhkar({
    String? id,
    required String textAr,
    int count = 1,
    String categoryHint = 'general',
  }) async {
    final uid = _uid;
    if (uid == null) return;
    await _db.from('user_adhkar').insert({
      if (id != null) 'id': id,
      'user_id': uid,
      'text_ar': textAr,
      'count': count,
      'category_hint': categoryHint,
    });
  }

  @override
  Future<void> deleteUserAdhkar(String id) async {
    await _db.from('user_adhkar').delete().eq('id', id);
  }

  // ─────────────── USER PERSONAL DUAS ───────────────
  @override
  Future<List<Map<String, dynamic>>> getUserDuas() async {
    final uid = _uid;
    if (uid == null) return [];
    final data = await _db
        .from('user_duas')
        .select()
        .eq('user_id', uid)
        .order('created_at');
    return List<Map<String, dynamic>>.from(data);
  }

  @override
  Future<void> addUserDua({
    String? id,
    required String titleAr,
    required String textAr,
    String occasion = '',
    String source = '',
    String emoji = '🤲',
  }) async {
    final uid = _uid;
    if (uid == null) return;
    await _db.from('user_duas').insert({
      if (id != null) 'id': id,
      'user_id': uid,
      'title_ar': titleAr,
      'text_ar': textAr,
      'occasion': occasion,
      'source': source,
      'emoji': emoji,
    });
  }

  @override
  Future<void> deleteUserDua(String id) async {
    await _db.from('user_duas').delete().eq('id', id);
  }

  // ─────────────── COMMUNITY ADHKAR ───────────────
  @override
  Future<List<Map<String, dynamic>>> getCommunityAdhkar() async {
    final data = await _db
        .from('community_adhkar')
        .select()
        .eq('approved', true)
        .order('likes', ascending: false)
        .limit(50);
    return List<Map<String, dynamic>>.from(data);
  }

  @override
  Future<void> likeAdhkar(String id) async {
    // A SECURITY DEFINER function (migration
    // 20260906190603_fix_community_content_policies.sql), not a client-side
    // read-then-write: the old approach both raced (two likes in quick
    // succession could read the same count and both write current+1) and
    // needed an RLS policy broad enough to let any signed-in user UPDATE
    // any column on any row. The function only ever touches `likes`, only
    // on already-approved rows, atomically.
    await _db.rpc('increment_community_adhkar_likes', params: {'row_id': id});
  }

  @override
  Future<void> shareAdhkarToCommunity({
    required String textAr,
    int count = 1,
    String categoryHint = 'general',
  }) async {
    final uid = _uid;
    if (uid == null) return;
    await _db.from('community_adhkar').insert({
      'shared_by': uid,
      'text_ar': textAr,
      'count': count,
      'category_hint': categoryHint,
      // `approved` has no server-side default, and getCommunityAdhkar()'s
      // `.eq('approved', true)` filter is backed by a matching RLS SELECT
      // policy (see supabase/audit/table_checklist.md) — a row left null
      // is invisible to everyone forever, with no moderation UI anywhere
      // in this app to ever flip it. The INSERT policy only checks
      // `shared_by = auth.uid()`, so setting it true here is allowed and
      // is what makes a share actually show up in the community tab.
      'approved': true,
    });
  }

  // ─────────────── COMMUNITY DUAS ───────────────
  @override
  Future<List<Map<String, dynamic>>> getCommunityDuas() async {
    final data = await _db
        .from('community_duas')
        .select()
        .eq('approved', true)
        .order('likes', ascending: false)
        .limit(50);
    return List<Map<String, dynamic>>.from(data);
  }

  @override
  Future<void> likeDua(String id) async {
    // See likeAdhkar() above — same SECURITY DEFINER-function fix.
    await _db.rpc('increment_community_duas_likes', params: {'row_id': id});
  }

  @override
  Future<void> shareDuaToCommunity({
    required String titleAr,
    required String textAr,
    String occasion = '',
    String source = '',
    String emoji = '🤲',
  }) async {
    final uid = _uid;
    if (uid == null) return;
    await _db.from('community_duas').insert({
      'shared_by': uid,
      'title_ar': titleAr,
      'text_ar': textAr,
      'occasion': occasion,
      'source': source,
      'emoji': emoji,
      // See the matching comment in shareAdhkarToCommunity() above: without
      // this, the row's `approved` column stays null, getCommunityDuas()'s
      // `.eq('approved', true)` (backed by an RLS SELECT policy, not just a
      // client-side filter) hides it from everyone, and nothing in this
      // app can ever flip it — the dua "shares" successfully but silently
      // never appears in the Community tab.
      'approved': true,
    });
  }

  // ─────────────────────────────────────────
  //  BOOKS & READING PROGRESS
  // ─────────────────────────────────────────
  @override
  Future<List<Map<String, dynamic>>> getBooks() async {
    return _safeRequest<List<Map<String, dynamic>>>(() async {
      final data = await _db.from('books').select().order('title_ar');
      return List<Map<String, dynamic>>.from(data);
    });
  }

  @override
  Future<void> upsertBookProgress(
    String bookId,
    Map<String, dynamic> data,
  ) async {
    final userId = _uid;
    if (userId == null) return;

    await _safeRequest(
      () async => await _db.from('book_reading_progress').upsert({
        'user_id': userId,
        'book_id': bookId,
        'chapter_index': data['chapter_index'],
        'page_index': data['page_index'],
        'read_pages': data['read_pages'],
        'updated_at': DateTime.now().toIso8601String(),
      }),
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getAllBookProgress() async {
    final userId = _uid;
    if (userId == null) return [];

    return _safeRequest<List<Map<String, dynamic>>>(() async {
      final data = await _db
          .from('book_reading_progress')
          .select('book_id, chapter_index, page_index, read_pages')
          .eq('user_id', userId);
      return List<Map<String, dynamic>>.from(data);
    });
  }

  // ─────────────────────────────────────────
  //  PDF SESSION (timer + page)
  // ─────────────────────────────────────────

  /// Save or update the PDF reading session:
  /// current page, total PDF pages, and accumulated reading seconds.
  @override
  Future<void> upsertPdfSession(
    String bookId,
    int pdfPage,
    int totalPdfPages,
    int readingSeconds,
  ) async {
    final userId = _uid;
    if (userId == null) return;

    await _safeRequest(
      () async => await _db.from('book_reading_progress').upsert({
        'user_id': userId,
        'book_id': bookId,
        'pdf_page': pdfPage,
        'total_pdf_pages': totalPdfPages,
        'reading_seconds': readingSeconds,
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'user_id,book_id'),
    );
  }

  /// Fetch saved PDF session for a book (pdf_page, total_pdf_pages, reading_seconds).
  @override
  Future<Map<String, dynamic>?> getPdfSession(String bookId) async {
    final userId = _uid;
    if (userId == null) return null;

    return _safeRequest<Map<String, dynamic>?>(() async {
      final data = await _db
          .from('book_reading_progress')
          .select('pdf_page, total_pdf_pages, reading_seconds')
          .eq('user_id', userId)
          .eq('book_id', bookId)
          .maybeSingle();
      return data;
    });
  }

  // ─────────────────────────────────────────
  //  REMINDERS
  // ─────────────────────────────────────────
  @override
  Future<void> upsertReminder(Map<String, dynamic> data) async {
    final userId = _uid;
    if (userId == null) return;

    await _safeRequest(
      () async => await _db.from('reminders').upsert({
        'user_id': userId,
        'local_id': data['local_id'],
        'title': data['title'],
        'icon_name': data['icon_name'],
        'time': data['time'],
        'is_enabled': data['is_enabled'],
        'updated_at': DateTime.now().toIso8601String(),
      }),
    );
  }

  @override
  Future<void> deleteReminder(int localId) async {
    final userId = _uid;
    if (userId == null) return;

    await _safeRequest(
      () async => await _db
          .from('reminders')
          .delete()
          .eq('user_id', userId)
          .eq('local_id', localId),
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getReminders() async {
    final userId = _uid;
    if (userId == null) return [];

    return _safeRequest<List<Map<String, dynamic>>>(() async {
      final data = await _db
          .from('reminders')
          .select('local_id, title, icon_name, time, is_enabled')
          .eq('user_id', userId);
      return List<Map<String, dynamic>>.from(data);
    });
  }

  // ─────────────────────────────────────────
  //  QURAN (bookmarks, last read, khatma sessions)
  // ─────────────────────────────────────────
  @override
  Future<void> upsertQuranBookmark(Map<String, dynamic> bookmark) async {
    final userId = _uid;
    if (userId == null) return;

    await _safeRequest(
      () async => await _db.from('quran_bookmarks').upsert({
        'user_id': userId,
        'surah_num': bookmark['surah_num'],
        'ayah_num': bookmark['ayah_num'],
        'page': bookmark['page'],
        'surah_name': bookmark['surah_name'],
        'saved_at': bookmark['saved_at'],
      }, onConflict: 'user_id,surah_num,ayah_num'),
    );
  }

  @override
  Future<void> deleteQuranBookmark(int surahNum, int ayahNum) async {
    final userId = _uid;
    if (userId == null) return;

    await _safeRequest(
      () async => await _db
          .from('quran_bookmarks')
          .delete()
          .eq('user_id', userId)
          .eq('surah_num', surahNum)
          .eq('ayah_num', ayahNum),
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getQuranBookmarks() async {
    final userId = _uid;
    if (userId == null) return [];

    return _safeRequest<List<Map<String, dynamic>>>(() async {
      final data = await _db
          .from('quran_bookmarks')
          .select('surah_num, ayah_num, page, surah_name, saved_at')
          .eq('user_id', userId);
      return List<Map<String, dynamic>>.from(data);
    });
  }

  @override
  Future<void> upsertQuranLastRead(Map<String, dynamic> lastRead) async {
    final userId = _uid;
    if (userId == null) return;

    await _safeRequest(
      () async => await _db.from('quran_last_read').upsert({
        'user_id': userId,
        'surah_num': lastRead['surah_num'],
        'ayah_num': lastRead['ayah_num'],
        'page': lastRead['page'],
        'surah_name': lastRead['surah_name'],
        'saved_at': lastRead['saved_at'],
      }),
    );
  }

  @override
  Future<Map<String, dynamic>?> getQuranLastRead() async {
    final userId = _uid;
    if (userId == null) return null;

    return _safeRequest<Map<String, dynamic>?>(() async {
      final data = await _db
          .from('quran_last_read')
          .select('surah_num, ayah_num, page, surah_name, saved_at')
          .eq('user_id', userId)
          .maybeSingle();
      return data;
    });
  }

  @override
  Future<void> upsertKhatmaSession(Map<String, dynamic> session) async {
    final userId = _uid;
    if (userId == null) return;

    // `session` is a KhatmaSessionEx.toRemoteRow() — the model owns the
    // column mapping, so the payload's keys can't drift from the table.
    await _safeRequest(
      () async => await _db.from('khatma_sessions').upsert({
        'user_id': userId,
        ...session,
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'user_id,id'),
    );
  }

  @override
  Future<void> deleteKhatmaSession(String id) async {
    final userId = _uid;
    if (userId == null) return;

    await _safeRequest(
      () async => await _db
          .from('khatma_sessions')
          .delete()
          .eq('user_id', userId)
          .eq('id', id),
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getKhatmaSessions() async {
    final userId = _uid;
    if (userId == null) return [];

    return _safeRequest<List<Map<String, dynamic>>>(() async {
      final data = await _db
          .from('khatma_sessions')
          .select()
          .eq('user_id', userId);
      return List<Map<String, dynamic>>.from(data);
    });
  }

  // ─────────────── FAMILY / COMMUNITY CIRCLES ───────────────
  @override
  Future<Map<String, dynamic>> createCircle(String name) async {
    final data = await _db.rpc('create_circle', params: {'p_name': name});
    return Map<String, dynamic>.from(data as Map);
  }

  @override
  Future<Map<String, dynamic>> joinCircleByCode(String inviteCode) async {
    final data = await _db.rpc(
      'join_circle_by_code',
      params: {'p_invite_code': inviteCode},
    );
    return Map<String, dynamic>.from(data as Map);
  }

  @override
  Future<List<Map<String, dynamic>>> getMyCircles() async {
    final data = await _db.rpc('my_circles');
    return List<Map<String, dynamic>>.from(data as List);
  }

  @override
  Future<List<Map<String, dynamic>>> getCircleLeaderboard(
    String circleId,
  ) async {
    final data = await _db.rpc(
      'get_circle_leaderboard',
      params: {'p_circle_id': circleId},
    );
    return List<Map<String, dynamic>>.from(data as List);
  }

  @override
  Future<void> updateCircleSharing({
    required String circleId,
    required bool shareStreak,
    required bool sharePoints,
    required bool shareChecklistDone,
    required bool shareQuranPages,
    required bool shareFasting,
  }) async {
    await _db.rpc(
      'update_circle_sharing',
      params: {
        'p_circle_id': circleId,
        'p_share_streak': shareStreak,
        'p_share_points': sharePoints,
        'p_share_checklist_done': shareChecklistDone,
        'p_share_quran_pages': shareQuranPages,
        'p_share_fasting': shareFasting,
      },
    );
  }

  @override
  Future<void> leaveCircle(String circleId) async {
    final userId = _uid;
    if (userId == null) return;
    // Direct delete, not an RPC — the "member and circle_id" primary key
    // means there's nothing to tamper with here (see the migration's own
    // comment on why UPDATE needed an RPC but this DELETE doesn't).
    await _db
        .from('circle_members')
        .delete()
        .eq('circle_id', circleId)
        .eq('user_id', userId);
  }

  @override
  Future<void> sendCircleReaction({
    required String circleId,
    required String toUserId,
    required String phraseKey,
  }) async {
    await _db.rpc(
      'send_circle_reaction',
      params: {
        'p_circle_id': circleId,
        'p_to_user_id': toUserId,
        'p_phrase_key': phraseKey,
      },
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getCircleReactionsReceived(
    String circleId,
    String userId,
  ) async {
    final data = await _db
        .from('circle_reactions')
        .select()
        .eq('circle_id', circleId)
        .eq('to_user_id', userId)
        .order('created_at', ascending: false)
        .limit(20);
    return List<Map<String, dynamic>>.from(data);
  }

  // ─────────────── CIRCLE CHAT ───────────────

  @override
  Future<List<Map<String, dynamic>>> getCircleMessages(
    String circleId, {
    int limit = 100,
  }) async {
    final data = await _db
        .from('circle_messages')
        .select()
        .eq('circle_id', circleId)
        .order('created_at', ascending: true)
        .limit(limit);
    return List<Map<String, dynamic>>.from(data);
  }

  @override
  Future<void> sendCircleMessage({
    required String circleId,
    required String body,
  }) async {
    await _db.from('circle_messages').insert({
      'circle_id': circleId,
      'sender_id': _requireUid,
      'body': body,
    });
  }

  // ─────────────── ASK A SCHOLAR ───────────────

  @override
  Future<List<Map<String, dynamic>>> getScholars() async {
    final data = await _db
        .from('scholars')
        .select()
        .eq('is_active', true)
        .order('name_en', ascending: true);
    return List<Map<String, dynamic>>.from(data);
  }

  @override
  Future<List<Map<String, dynamic>>> getMyScholarQuestions() async {
    final data = await _db
        .from('scholar_questions')
        .select()
        .eq('user_id', _requireUid)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  @override
  Future<String> submitScholarQuestion({
    required String question,
    String? name,
    required String categoryId,
  }) async {
    final data = await _db
        .from('scholar_questions')
        .insert({
          'user_id': _requireUid,
          'question': question,
          'name': name,
          'category_id': categoryId,
        })
        .select('id')
        .single();
    return data['id'] as String;
  }

  @override
  Future<void> deleteScholarQuestion(String questionId) async {
    await _db.from('scholar_questions').delete().eq('id', questionId);
  }

  // ─────────────── MOSQUE COMMUNITY ───────────────

  @override
  Future<List<Map<String, dynamic>>> getMosqueReviews(
    String mosqueId,
  ) async {
    final data = await _db
        .from('mosque_reviews')
        .select()
        .eq('mosque_id', mosqueId)
        .order('created_at', ascending: false)
        .limit(50);
    return List<Map<String, dynamic>>.from(data);
  }

  @override
  Future<Map<String, dynamic>> addMosqueReview({
    required String mosqueId,
    required String authorName,
    required int rating,
    required String textEn,
    required String textAr,
  }) async {
    final data = await _db
        .from('mosque_reviews')
        .insert({
          'mosque_id': mosqueId,
          'user_id': _requireUid,
          'author_name': authorName,
          'rating': rating,
          'text_en': textEn,
          'text_ar': textAr,
        })
        .select()
        .single();
    return Map<String, dynamic>.from(data);
  }

  @override
  Future<List<Map<String, dynamic>>> getMyVolunteerApplications() async {
    final data = await _db
        .from('volunteer_applications')
        .select()
        .eq('user_id', _requireUid)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  @override
  Future<void> applyToVolunteer({
    required String needId,
    required String mosqueId,
  }) async {
    await _db.from('volunteer_applications').insert({
      'need_id': needId,
      'mosque_id': mosqueId,
      'user_id': _requireUid,
    });
  }

  @override
  Future<void> cancelVolunteerApplication(String needId) async {
    await _db
        .from('volunteer_applications')
        .delete()
        .eq('need_id', needId)
        .eq('user_id', _requireUid);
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
    final uid = _requireUid;
    // Denormalize the caller's own display name so circle members can
    // label progress rows without reading anyone else's profile
    // (profiles RLS is owner-only by design).
    var displayName = '';
    try {
      final profile = await _db
          .from('profiles')
          .select('username')
          .eq('id', uid)
          .maybeSingle();
      displayName = profile?['username'] as String? ?? '';
    } catch (_) {
      // A missing profile row shouldn't block the check-in.
    }
    await _db.from('circle_challenge_participations').upsert(
      {
        'circle_id': circleId,
        'user_id': uid,
        'challenge_id': challengeId,
        'display_name': displayName,
        'duration_days': durationDays,
        'joined_at': joinedAt,
        'check_in_days': checkInDays,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      onConflict: 'circle_id,user_id,challenge_id',
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getCircleChallengeParticipations({
    required String circleId,
    required String challengeId,
  }) async {
    final data = await _db
        .from('circle_challenge_participations')
        .select()
        .eq('circle_id', circleId)
        .eq('challenge_id', challengeId)
        .order('updated_at', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  @override
  Future<void> deleteCircleChallengeParticipation({
    required String circleId,
    required String challengeId,
  }) async {
    await _db
        .from('circle_challenge_participations')
        .delete()
        .eq('circle_id', circleId)
        .eq('user_id', _requireUid)
        .eq('challenge_id', challengeId);
  }

  // ─────────────── CIRCLE OWNER CONTROLS ───────────────

  @override
  Future<void> renameCircle({
    required String circleId,
    required String newName,
  }) async {
    try {
      await _safeRequest(
        () => _db.rpc(
          'rename_circle',
          params: {'circle_id': circleId, 'new_name': newName},
        ),
      );
    } on PostgrestException catch (e) {
      throw CircleOperationException(e.message);
    }
  }

  @override
  Future<void> deleteCircle(String circleId) async {
    try {
      await _safeRequest(
        () => _db.rpc('delete_circle', params: {'p_circle_id': circleId}),
      );
    } on PostgrestException catch (e) {
      throw CircleOperationException(e.message);
    }
  }

  @override
  Future<void> removeCircleMember({
    required String circleId,
    required String userId,
  }) async {
    try {
      await _safeRequest(
        () => _db.rpc(
          'remove_circle_member',
          params: {'p_circle_id': circleId, 'p_member_user_id': userId},
        ),
      );
    } on PostgrestException catch (e) {
      throw CircleOperationException(e.message);
    }
  }
}
