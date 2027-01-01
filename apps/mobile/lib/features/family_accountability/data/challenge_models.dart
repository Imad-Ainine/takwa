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
/// which days (yyyy-MM-dd) they checked in. Stored locally first
/// (ChallengesService) with a JSON shape ready for a future
/// `challenge_participants` sync table.
class ChallengeParticipation {
  const ChallengeParticipation({
    required this.challengeId,
    required this.durationDays,
    required this.joinedAt,
    required this.checkInDays,
  });

  final String challengeId;
  final int durationDays;
  final String joinedAt;
  final List<String> checkInDays;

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
    );
  }

  Map<String, dynamic> toJson() => {
    'challengeId': challengeId,
    'durationDays': durationDays,
    'joinedAt': joinedAt,
    'checkInDays': checkInDays,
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
      );
}

/// yyyy-MM-dd key for a date — the check-in day format used by the
/// local store.
String challengeDayKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
