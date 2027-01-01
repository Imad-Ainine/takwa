import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Everything a child has earned in Kids Mode, persisted locally
/// under `kids_rewards_v1` (shared family device model — unlike the
/// account-scoped systems, rewards belong to this tablet/phone).
class KidsRewardsState {
  const KidsRewardsState({
    required this.stars,
    required this.badges,
    required this.finishedStories,
    required this.namazCompleted,
  });

  final int stars;
  final Set<String> badges;
  final Set<String> finishedStories;
  final bool namazCompleted;

  KidsRewardsState copyWith({
    int? stars,
    Set<String>? badges,
    Set<String>? finishedStories,
    bool? namazCompleted,
  }) => KidsRewardsState(
    stars: stars ?? this.stars,
    badges: badges ?? this.badges,
    finishedStories: finishedStories ?? this.finishedStories,
    namazCompleted: namazCompleted ?? this.namazCompleted,
  );
}

/// What an awarding call granted, so screens can celebrate exactly
/// what was newly earned.
typedef RewardGrant = ({int starsGranted, List<String> newBadges});

class KidsRewardsService {
  KidsRewardsService(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'kids_rewards_v1';
  static const storyStars = 5;
  static const namazStars = 3;
  static const prayerChampionStars = 2;

  static Future<KidsRewardsService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return KidsRewardsService(prefs);
  }

  KidsRewardsState load() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) {
      return const KidsRewardsState(
        stars: 0,
        badges: {},
        finishedStories: {},
        namazCompleted: false,
      );
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return const KidsRewardsState(
          stars: 0,
          badges: {},
          finishedStories: {},
          namazCompleted: false,
        );
      }
      Set<String> asSet(Object? v) => {
        if (v is List)
          for (final e in v)
            if (e is String) e,
      };
      return KidsRewardsState(
        stars: (decoded['stars'] as num?)?.toInt() ?? 0,
        badges: asSet(decoded['badges']),
        finishedStories: asSet(decoded['finishedStories']),
        namazCompleted: decoded['namazCompleted'] as bool? ?? false,
      );
    } catch (_) {
      return const KidsRewardsState(
        stars: 0,
        badges: {},
        finishedStories: {},
        namazCompleted: false,
      );
    }
  }

  Future<void> _save(KidsRewardsState state) async {
    await _prefs.setString(
      _key,
      jsonEncode({
        'stars': state.stars,
        'badges': state.badges.toList(),
        'finishedStories': state.finishedStories.toList(),
        'namazCompleted': state.namazCompleted,
      }),
    );
  }

  /// Finishing a story for the first time grants [storyStars] plus
  /// the Story Star badge (and Story Hero once 3 stories are done).
  Future<RewardGrant> markStoryFinished(String storyId) async {
    final state = load();
    if (state.finishedStories.contains(storyId)) {
      return (starsGranted: 0, newBadges: const <String>[]);
    }
    final finished = {...state.finishedStories, storyId};
    final badges = {...state.badges};
    final newBadges = <String>[];
    void award(String badgeId) {
      if (badges.add(badgeId)) newBadges.add(badgeId);
    }

    award('story-star');
    if (finished.length >= 3) award('story-hero');
    await _save(
      state.copyWith(
        stars: state.stars + storyStars,
        badges: badges,
        finishedStories: finished,
      ),
    );
    return (starsGranted: storyStars, newBadges: newBadges);
  }

  /// A finished quiz round grants 1 star per correct answer, the
  /// Super Player badge, and Quiz Whiz for a perfect round.
  Future<RewardGrant> recordGameResult({
    required int correct,
    required int total,
  }) async {
    final state = load();
    final badges = {...state.badges};
    final newBadges = <String>[];
    if (badges.add('super-player')) newBadges.add('super-player');
    if (total > 0 && correct == total && badges.add('quiz-whiz')) {
      newBadges.add('quiz-whiz');
    }
    await _save(
      state.copyWith(stars: state.stars + correct, badges: badges),
    );
    return (starsGranted: correct, newBadges: newBadges);
  }

  /// Completing the Namaz lesson grants [namazStars] once, plus the
  /// Salah Star badge.
  Future<RewardGrant> recordNamazComplete() async {
    final state = load();
    if (state.namazCompleted) {
      return (starsGranted: 0, newBadges: const <String>[]);
    }
    final badges = {...state.badges};
    final newBadges = <String>[];
    if (badges.add('salah-star')) newBadges.add('salah-star');
    await _save(
      state.copyWith(
        stars: state.stars + namazStars,
        badges: badges,
        namazCompleted: true,
      ),
    );
    return (starsGranted: namazStars, newBadges: newBadges);
  }

  /// Praying all five Salah in one day (any family member) earns the
  /// Prayer Champion badge, with [prayerChampionStars] the first time.
  Future<RewardGrant> recordFamilyPrayerComplete() async {
    final state = load();
    final badges = {...state.badges};
    if (!badges.add('prayer-champion')) {
      return (starsGranted: 0, newBadges: const <String>[]);
    }
    await _save(
      state.copyWith(
        stars: state.stars + prayerChampionStars,
        badges: badges,
      ),
    );
    return (
      starsGranted: prayerChampionStars,
      newBadges: ['prayer-champion'],
    );
  }
}
