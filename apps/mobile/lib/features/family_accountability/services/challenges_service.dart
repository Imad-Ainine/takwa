import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/challenge_models.dart';

/// Local-first store for group-challenge participation.
///
/// Joining/checking in persists to SharedPreferences under
/// `group_challenges_v1` (same pattern as AskScholarService) until a
/// `challenge_participants` sync table lands; ChallengeParticipation's
/// JSON shape already matches that future row.
class ChallengesService {
  ChallengesService(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'group_challenges_v1';

  static Future<ChallengesService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return ChallengesService(prefs);
  }

  /// All participations keyed by challenge id.
  Map<String, ChallengeParticipation> loadAll() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const {};
      return {
        for (final item in decoded)
          if (item is Map<String, dynamic>)
            (item['challengeId'] as String? ?? ''): ChallengeParticipation.fromJson(
              item,
            ),
      };
    } catch (_) {
      return const {};
    }
  }

  ChallengeParticipation? participationFor(String challengeId) =>
      loadAll()[challengeId];

  Future<void> _save(Map<String, ChallengeParticipation> all) async {
    await _prefs.setString(
      _key,
      jsonEncode([for (final p in all.values) p.toJson()]),
    );
  }

  /// Joins (or re-joins fresh) a challenge from the catalog.
  Future<ChallengeParticipation> join(ChallengeCatalogItem item) async {
    final all = {...loadAll()};
    final participation = ChallengeParticipation(
      challengeId: item.id,
      durationDays: item.durationDays,
      joinedAt: challengeDayKey(DateTime.now()),
      checkInDays: const [],
    );
    all[item.id] = participation;
    await _save(all);
    return participation;
  }

  Future<void> leave(String challengeId) async {
    final all = {...loadAll()}..remove(challengeId);
    await _save(all);
  }

  bool isCheckedInToday(String challengeId) {
    final participation = participationFor(challengeId);
    if (participation == null) return false;
    return participation.checkedInOn(challengeDayKey(DateTime.now()));
  }

  /// Records today's check-in. Returns the updated participation.
  Future<ChallengeParticipation?> checkInToday(String challengeId) async {
    final all = {...loadAll()};
    final current = all[challengeId];
    if (current == null) return null;
    final updated = current.withCheckIn(challengeDayKey(DateTime.now()));
    all[challengeId] = updated;
    await _save(all);
    return updated;
  }
}
