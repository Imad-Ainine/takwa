import 'package:flutter/material.dart';

/// A reward badge a child can earn in Kids Mode. Badges are awarded
/// by KidsRewardsService for finishing stories, scoring perfectly,
/// completing the Namaz lesson, or praying all five Salah in a day.
class KidsBadge {
  const KidsBadge({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.icon,
  });

  final String id;
  final String titleEn;
  final String titleAr;
  final IconData icon;

  String title(bool isArabic) => isArabic ? titleAr : titleEn;
}

const kKidsBadges = <KidsBadge>[
  KidsBadge(
    id: 'story-star',
    titleEn: 'Story Star',
    titleAr: 'نجم القصص',
    icon: Icons.menu_book_rounded,
  ),
  KidsBadge(
    id: 'story-hero',
    titleEn: 'Story Hero',
    titleAr: 'بطل القصص',
    icon: Icons.auto_stories_rounded,
  ),
  KidsBadge(
    id: 'quiz-whiz',
    titleEn: 'Quiz Whiz',
    titleAr: 'بطل المسابقات',
    icon: Icons.emoji_events_rounded,
  ),
  KidsBadge(
    id: 'super-player',
    titleEn: 'Super Player',
    titleAr: 'لاعب رائع',
    icon: Icons.sports_esports_rounded,
  ),
  KidsBadge(
    id: 'salah-star',
    titleEn: 'Salah Star',
    titleAr: 'نجم الصلاة',
    icon: Icons.mosque_rounded,
  ),
  KidsBadge(
    id: 'prayer-champion',
    titleEn: 'Prayer Champion',
    titleAr: 'بطل الصلاة',
    icon: Icons.check_circle_rounded,
  ),
];

KidsBadge? kidsBadgeById(String id) {
  for (final badge in kKidsBadges) {
    if (badge.id == id) return badge;
  }
  return null;
}
