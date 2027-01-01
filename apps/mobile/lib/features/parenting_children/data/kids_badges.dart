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
  final String icon;

  String title(bool isArabic) => isArabic ? titleAr : titleEn;
}

const kKidsBadges = <KidsBadge>[
  KidsBadge(
    id: 'story-star',
    titleEn: 'Story Star',
    titleAr: 'نجم القصص',
    icon: 'quran-shelf',
  ),
  KidsBadge(
    id: 'story-hero',
    titleEn: 'Story Hero',
    titleAr: 'بطل القصص',
    icon: 'mushaf',
  ),
  KidsBadge(
    id: 'quiz-whiz',
    titleEn: 'Quiz Whiz',
    titleAr: 'بطل المسابقات',
    icon: 'prayer-streak',
  ),
  KidsBadge(
    id: 'super-player',
    titleEn: 'Super Player',
    titleAr: 'لاعب رائع',
    icon: 'learning-together',
  ),
  KidsBadge(
    id: 'salah-star',
    titleEn: 'Salah Star',
    titleAr: 'نجم الصلاة',
    icon: 'mosque',
  ),
  KidsBadge(
    id: 'prayer-champion',
    titleEn: 'Prayer Champion',
    titleAr: 'بطل الصلاة',
    icon: 'lesson-complete',
  ),
];

KidsBadge? kidsBadgeById(String id) {
  for (final badge in kKidsBadges) {
    if (badge.id == id) return badge;
  }
  return null;
}
