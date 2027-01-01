import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/mosque_models.dart';
import '../data/mosque_volunteers.dart';

/// Local-first store for the user's own mosque reviews, merged with
/// the seeded community reviews at read time.
///
/// Reviews persist in SharedPreferences under `mosque_reviews_v1`
/// (same pattern as AskScholarService) until a `mosque_reviews`
/// Supabase table lands; the JSON shape already matches that future
/// table (mosqueId, authorName, rating, textEn/textAr).
class MosqueReviewsService {
  MosqueReviewsService(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'mosque_reviews_v1';

  static Future<MosqueReviewsService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return MosqueReviewsService(prefs);
  }

  /// The user's own reviews (newest feeling first — most recent added
  /// is stored last, so this returns them reversed).
  List<MosqueReview> loadMine() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final item in decoded)
          if (item is Map<String, dynamic>) MosqueReview.fromJson(item),
      ].reversed.toList();
    } catch (_) {
      return const [];
    }
  }

  /// Seeded reviews followed by the user's own, for one mosque.
  List<MosqueReview> reviewsFor(String mosqueId) {
    return [
      for (final r in kSeededMosqueReviews)
        if (r.mosqueId == mosqueId) r,
      for (final r in loadMine())
        if (r.mosqueId == mosqueId) r,
    ];
  }

  /// Adds a review authored by this user and persists it.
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
    final all = [..._loadMineRaw(), review];
    await _prefs.setString(
      _key,
      jsonEncode([for (final r in all) r.toJson()]),
    );
    return review;
  }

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
