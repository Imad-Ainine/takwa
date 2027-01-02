import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:takwa/core/supabase/supabase_config.dart';
import 'package:takwa/core/supabase/supabase_service.dart';

import '../data/mosque_models.dart';
import '../data/mosque_volunteers.dart';

/// Fetches raw `mosque_reviews` rows for one mosque.
typedef MosqueReviewsFetcher =
    Future<List<Map<String, dynamic>>> Function(String mosqueId);

/// Inserts one review; resolves with the inserted server row.
typedef MosqueReviewAdder =
    Future<Map<String, dynamic>> Function({
      required String mosqueId,
      required String authorName,
      required int rating,
      required String textEn,
      required String textAr,
    });

/// Local-first store for the user's own mosque reviews, synced to the
/// `mosque_reviews` table (migration
/// 20261001120500_add_mosque_reviews_volunteers_and_admins.sql) when a
/// remote is wired, and merged with the seeded community reviews at
/// read time.
///
/// [addReview] persists locally first (SharedPreferences key
/// `mosque_reviews_v1`, as before), then pushes best-effort — swapping
/// the local `mine-…` id for the server uuid on success so later
/// merges can dedupe. [fetchReviewsFor] returns seeded + server +
/// still-unsynced local reviews; any remote failure falls back to
/// the previous purely-local [reviewsFor] behavior.
class MosqueReviewsService {
  MosqueReviewsService(
    this._prefs, {
    this.remoteFetch,
    this.remoteAdd,
    this.currentUserId,
  });

  factory MosqueReviewsService.fromSupabase(
    SharedPreferences prefs,
    SupabaseService service,
  ) => MosqueReviewsService(
    prefs,
    remoteFetch: service.getMosqueReviews,
    remoteAdd: service.addMosqueReview,
    currentUserId: () => SupabaseConfig.userId,
  );

  final SharedPreferences _prefs;
  final MosqueReviewsFetcher? remoteFetch;
  final MosqueReviewAdder? remoteAdd;

  /// Resolves the signed-in user's id to flag their server reviews as
  /// "mine"; null when unknown (signed out / unwired).
  final String? Function()? currentUserId;

  static const _key = 'mosque_reviews_v1';

  static Future<MosqueReviewsService> create({
    SupabaseService? supabase,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    return supabase == null
        ? MosqueReviewsService(prefs)
        : MosqueReviewsService.fromSupabase(prefs, supabase);
  }

  /// The user's own reviews (newest feeling first — most recent added
  /// is stored last, so this returns them reversed).
  List<MosqueReview> loadMine() => _loadMineRaw().reversed.toList();

  /// Seeded reviews followed by the user's own local ones, for one
  /// mosque. Synchronous, offline-safe read used before/without sync.
  List<MosqueReview> reviewsFor(String mosqueId) {
    return [
      for (final r in kSeededMosqueReviews)
        if (r.mosqueId == mosqueId) r,
      for (final r in loadMine())
        if (r.mosqueId == mosqueId) r,
    ];
  }

  /// Seeded + server + unsynced-local reviews for one mosque. Server
  /// rows whose id matches a local review replace the local copy
  /// (same review, now with its server id).
  Future<List<MosqueReview>> fetchReviewsFor(String mosqueId) async {
    final fetcher = remoteFetch;
    if (fetcher == null) return reviewsFor(mosqueId);
    try {
      final rows = await fetcher(mosqueId);
      final uid = currentUserId?.call();
      final localIds = {for (final r in loadMine()) r.id};
      final remote = [
        for (final row in rows)
          MosqueReview.fromServerRow(
            row,
            isMine:
                (uid != null && row['user_id'] == uid) ||
                localIds.contains(row['id'] as String?),
          ),
      ];
      final remoteIds = {for (final r in remote) r.id};
      return [
        for (final r in kSeededMosqueReviews)
          if (r.mosqueId == mosqueId) r,
        ...remote,
        for (final r in loadMine())
          if (r.mosqueId == mosqueId && !remoteIds.contains(r.id)) r,
      ];
    } catch (_) {
      return reviewsFor(mosqueId);
    }
  }

  /// Adds a review authored by this user and persists it locally,
  /// then pushes it best-effort when a remote adder is wired
  /// (the returned copy carries the server id on success).
  Future<MosqueReview> addReview({
    required String mosqueId,
    required String authorName,
    required int rating,
    required String textEn,
    String textAr = '',
  }) async {
    final review = MosqueReview(
      id: 'mine-${DateTime.now().microsecondsSinceEpoch}',
      mosqueId: mosqueId,
      authorName: authorName.trim().isEmpty ? 'You' : authorName.trim(),
      rating: rating.clamp(1, 5),
      textEn: textEn.trim(),
      textAr: textAr.trim(),
      daysAgo: 0,
      isMine: true,
    );
    await _saveMine([..._loadMineRaw(), review]);

    final adder = remoteAdd;
    if (adder != null) {
      try {
        final row = await adder(
          mosqueId: mosqueId,
          authorName: review.authorName,
          rating: review.rating,
          textEn: review.textEn,
          textAr: review.textAr,
        );
        final serverId = row['id'] as String?;
        if (serverId != null && serverId.isNotEmpty) {
          await _saveMine([
            for (final r in _loadMineRaw())
              r.id == review.id ? r.copyWith(id: serverId) : r,
          ]);
          return review.copyWith(id: serverId);
        }
      } catch (_) {
        // Offline (or signed out): the local copy stays queued.
      }
    }
    return review;
  }

  Future<void> _saveMine(List<MosqueReview> mine) => _prefs.setString(
    _key,
    jsonEncode([for (final r in mine) r.toJson()]),
  );

  List<MosqueReview> _loadMineRaw() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final item in decoded)
          if (item is Map<String, dynamic>) MosqueReview.fromJson(item),
      ];
    } catch (_) {
      return const [];
    }
  }
}
