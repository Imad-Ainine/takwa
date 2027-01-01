import 'package:flutter/material.dart';

import 'package:takwa/l10n/app_localizations.dart';

enum ChallengeCategory { prayer, quran, fasting, adhkar }

String challengeCategoryLabel(ChallengeCategory category, AppLocalizations l10n) {
  return switch (category) {
    ChallengeCategory.prayer => l10n.challengeCatPrayer,
    ChallengeCategory.quran => l10n.challengeCatQuran,
    ChallengeCategory.fasting => l10n.challengeCatFasting,
    ChallengeCategory.adhkar => l10n.challengeCatAdhkar,
  };
}

/// One entry in the group-challenge catalog (bundled content).
class ChallengeCatalogItem {
  const ChallengeCatalogItem({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleAr,
    required this.descriptionEn,
    required this.descriptionAr,
    required this.durationDays,
    required this.icon,
  });

  final String id;
  final ChallengeCategory category;
  final String titleEn;
  final String titleAr;
  final String descriptionEn;
  final String descriptionAr;

  /// Number of daily check-ins needed to complete the challenge.
  final int durationDays;
  final IconData icon;

  String title(bool isArabic) => isArabic ? titleAr : titleEn;
  String description(bool isArabic) =>
      isArabic ? descriptionAr : descriptionEn;
}

/// The user's participation in one challenge: when they joined and on
/// which days (yyyy-MM-dd) they checked in.
///
/// Stored locally first (ChallengesService outbox). When [circleId]
/// is set, the challenge was joined *for that circle* and progress
/// also syncs to `circle_challenge_participations`, where every
/// circle member can see it (see [CircleChallengeProgress]).
class ChallengeParticipation {
  const ChallengeParticipation({
    required this.challengeId,
    required this.durationDays,
    required this.joinedAt,
    required this.checkInDays,
    this.circleId,
  });

  final String challengeId;
  final int durationDays;
  final String joinedAt;
  final List<String> checkInDays;

  /// The circle this participation is shared with, or null for a
  /// personal participation that never leaves the device.
  final String? circleId;

  int get completedDays => checkInDays.toSet().length;

  bool get isCompleted => completedDays >= durationDays;

  double get progress =>
      durationDays == 0 ? 0 : (completedDays / durationDays).clamp(0, 1);

  bool checkedInOn(String dayKey) => checkInDays.contains(dayKey);

  ChallengeParticipation withCheckIn(String dayKey) {
    if (checkInDays.contains(dayKey)) return this;
    return ChallengeParticipation(
      challengeId: challengeId,
      durationDays: durationDays,
      joinedAt: joinedAt,
      checkInDays: [...checkInDays, dayKey],
      circleId: circleId,
    );
  }

  Map<String, dynamic> toJson() => {
    'challengeId': challengeId,
    'durationDays': durationDays,
    'joinedAt': joinedAt,
    'checkInDays': checkInDays,
    'circleId': circleId,
  };

  factory ChallengeParticipation.fromJson(Map<String, dynamic> json) =>
      ChallengeParticipation(
        challengeId: json['challengeId'] as String? ?? '',
        durationDays: (json['durationDays'] as num?)?.toInt() ?? 0,
        joinedAt: json['joinedAt'] as String? ?? '',
        checkInDays: [
          for (final d in (json['checkInDays'] as List? ?? const []))
            if (d is String) d,
        ],
        circleId: json['circleId'] as String?,
      );

  /// Maps a `circle_challenge_participations` server row (snake_case).
  factory ChallengeParticipation.fromServerRow(Map<String, dynamic> row) =>
      ChallengeParticipation(
        challengeId: row['challenge_id'] as String? ?? '',
        durationDays: (row['duration_days'] as num?)?.toInt() ?? 0,
        joinedAt: row['joined_at'] as String? ?? '',
        checkInDays: [
          for (final d in (row['check_in_days'] as List? ?? const []))
            if (d is String) d,
        ],
        circleId: row['circle_id'] as String?,
      );
}

/// One circle member's progress in a shared challenge, as read from
/// `circle_challenge_participations` — the "who's keeping up" roster
/// shown on the challenge detail screen.
class CircleChallengeProgress {
  const CircleChallengeProgress({
    required this.userId,
    required this.displayName,
    required this.challengeId,
    required this.completedDays,
    required this.durationDays,
    required this.checkedInToday,
  });

  final String userId;
  final String displayName;
  final String challengeId;
  final int completedDays;
  final int durationDays;
  final bool checkedInToday;

  double get progress =>
      durationDays == 0 ? 0 : (completedDays / durationDays).clamp(0, 1);

  /// Maps a server row; [todayKey] is today's yyyy-MM-dd so
  /// "checked in today" is computed against the caller's clock.
  factory CircleChallengeProgress.fromServerRow(
    Map<String, dynamic> row, {
    required String todayKey,
  }) {
    final days = [
      for (final d in (row['check_in_days'] as List? ?? const []))
        if (d is String) d,
    ];
    return CircleChallengeProgress(
      userId: row['user_id'] as String? ?? '',
      displayName: row['display_name'] as String? ?? '',
      challengeId: row['challenge_id'] as String? ?? '',
      completedDays: days.toSet().length,
      durationDays: (row['duration_days'] as num?)?.toInt() ?? 0,
      checkedInToday: days.contains(todayKey),
    );
  }
}

/// yyyy-MM-dd key for a date — the check-in day format used by the
/// local store.
String challengeDayKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
