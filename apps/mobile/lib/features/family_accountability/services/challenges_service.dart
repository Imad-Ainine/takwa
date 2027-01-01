import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:takwa/core/supabase/supabase_service.dart';

import '../data/challenge_models.dart';

/// Upserts one circle participation server-side.
typedef ChallengeParticipationSyncer =
    Future<void> Function(ChallengeParticipation participation);

/// Deletes the caller's participation in one circle challenge.
typedef CircleChallengeParticipationDeleter =
    Future<void> Function(String circleId, String challengeId);

/// Fetches raw `circle_challenge_participations` rows for one
/// circle + challenge.
typedef CircleChallengeProgressFetcher =
    Future<List<Map<String, dynamic>>> Function(
      String circleId,
      String challengeId,
    );

/// Local-first store for group-challenge participation.
///
/// Joining/checking in persists to SharedPreferences under
/// `group_challenges_v1` (unchanged). When a participation was
/// joined *for a circle* (`circleId` set), every mutation also
/// syncs best-effort to `circle_challenge_participations`
/// (migration 20261001121000_add_circle_challenge_participations.sql)
/// so circle members can see each other's progress via
/// [fetchCircleProgress]; personal participations never leave the
/// device. All remote failures are swallowed — check-ins must work
/// offline, and the local record stays authoritative.
class ChallengesService {
  ChallengesService(
    this._prefs, {
    this.remoteSync,
    this.remoteDelete,
    this.remoteFetchCircle,
  });

  factory ChallengesService.fromSupabase(
    SharedPreferences prefs,
    SupabaseService service,
  ) => ChallengesService(
    prefs,
    remoteSync: (participation) => service.upsertCircleChallengeParticipation(
      circleId: participation.circleId ?? '',
      challengeId: participation.challengeId,
      durationDays: participation.durationDays,
      joinedAt: participation.joinedAt,
      checkInDays: participation.checkInDays,
    ),
    remoteDelete: (circleId, challengeId) =>
        service.deleteCircleChallengeParticipation(
          circleId: circleId,
          challengeId: challengeId,
        ),
    remoteFetchCircle: (circleId, challengeId) =>
        service.getCircleChallengeParticipations(
          circleId: circleId,
          challengeId: challengeId,
        ),
  );

  final SharedPreferences _prefs;
  final ChallengeParticipationSyncer? remoteSync;
  final CircleChallengeParticipationDeleter? remoteDelete;
  final CircleChallengeProgressFetcher? remoteFetchCircle;

  static const _key = 'group_challenges_v1';

  static Future<ChallengesService> create({SupabaseService? supabase}) async {
    final prefs = await SharedPreferences.getInstance();
    return supabase == null
        ? ChallengesService(prefs)
        : ChallengesService.fromSupabase(prefs, supabase);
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

  Future<void> _syncQuietly(ChallengeParticipation participation) async {
    final syncer = remoteSync;
    if (syncer == null || participation.circleId == null) return;
    try {
      await syncer(participation);
    } catch (_) {
      // Offline: the local check-in stands; next mutation re-syncs.
    }
  }

  /// Joins (or re-joins fresh) a challenge from the catalog. Pass
  /// [circleId] to share progress with that circle.
  Future<ChallengeParticipation> join(
    ChallengeCatalogItem item, {
    String? circleId,
  }) async {
    final all = {...loadAll()};
    final participation = ChallengeParticipation(
      challengeId: item.id,
      durationDays: item.durationDays,
      joinedAt: challengeDayKey(DateTime.now()),
      checkInDays: const [],
      circleId: circleId,
    );
    all[item.id] = participation;
    await _save(all);
    await _syncQuietly(participation);
    return participation;
  }

  Future<void> leave(String challengeId) async {
    final existing = participationFor(challengeId);
    final all = {...loadAll()}..remove(challengeId);
    await _save(all);

    final circleId = existing?.circleId;
    final deleter = remoteDelete;
    if (circleId != null && deleter != null) {
      try {
        await deleter(circleId, challengeId);
      } catch (_) {
        // Local record already removed.
      }
    }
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
    await _syncQuietly(updated);
    return updated;
  }

  /// Every circle member's progress in one shared challenge, most
  /// check-ins first. Empty when unwired/offline (the detail screen
  /// simply shows no roster then).
  Future<List<CircleChallengeProgress>> fetchCircleProgress(
    String circleId,
    String challengeId,
  ) async {
    final fetcher = remoteFetchCircle;
    if (fetcher == null) return const [];
    try {
      final rows = await fetcher(circleId, challengeId);
      final todayKey = challengeDayKey(DateTime.now());
      final progress = [
        for (final row in rows)
          CircleChallengeProgress.fromServerRow(row, todayKey: todayKey),
      ]..sort((a, b) => b.completedDays.compareTo(a.completedDays));
      return progress;
    } catch (_) {
      return const [];
    }
  }
}
