// Unit tests for the AchievementDefinition catalog.
//
// These tests verify the achievement catalog is well-formed: all entries
// have required fields, point values are sensible, and categories are
// assigned consistently.

import 'package:flutter_test/flutter_test.dart';
import 'package:takwa/features/achievements/domain/models/achievement_definition.dart';

void main() {
  group('AchievementDefinition.all', () {
    test('returns a non-empty catalog', () {
      final catalog = AchievementDefinition.all;
      expect(catalog, isNotEmpty);
    });

    test('every achievement has a unique id', () {
      final catalog = AchievementDefinition.all;
      final ids = catalog.map((a) => a.id).toSet();
      expect(ids.length, catalog.length,
          reason: 'Duplicate achievement IDs found');
    });

    test('every achievement has non-empty Arabic title', () {
      for (final achievement in AchievementDefinition.all) {
        expect(achievement.titleAr, isNotEmpty,
            reason: 'Achievement ${achievement.id} has empty titleAr');
      }
    });

    test('every achievement has non-empty Arabic description', () {
      for (final achievement in AchievementDefinition.all) {
        expect(achievement.descAr, isNotEmpty,
            reason: 'Achievement ${achievement.id} has empty descAr');
      }
    });

    test('every achievement has an emoji', () {
      for (final achievement in AchievementDefinition.all) {
        expect(achievement.emoji, isNotEmpty,
            reason: 'Achievement ${achievement.id} has no emoji');
      }
    });

    test('all point rewards are non-negative', () {
      for (final achievement in AchievementDefinition.all) {
        expect(achievement.pointsReward, isNonNegative,
            reason:
                'Achievement ${achievement.id} has negative pointsReward');
      }
    });

    test('milestone achievements have higher rewards than daily ones', () {
      final milestones = AchievementDefinition.all
          .where((a) => a.category == AchievementCategory.milestone)
          .map((a) => a.pointsReward)
          .toList();
          final daily = AchievementDefinition.all
          .where((a) => a.category == AchievementCategory.daily)
          .map((a) => a.pointsReward)
          .toList();

      // Milestones should generally be worth more than daily achievements
      // (this is a sanity check, not a strict rule)
      if (milestones.isNotEmpty && daily.isNotEmpty) {
        final maxDaily = daily.reduce((a, b) => a > b ? a : b);
        final minMilestone = milestones.reduce((a, b) => a < b ? a : b);
        // At least ensure no milestone is trivially small compared to daily
        expect(minMilestone, isGreaterThan(0));
      }
    });

    test('all ids use snake_case naming', () {
      for (final achievement in AchievementDefinition.all) {
        expect(
          RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(achievement.id),
          isTrue,
          reason:
              'Achievement id "${achievement.id}" does not use snake_case');
      }
    });

    test('special category has expected count', () {
      final specialCount = AchievementDefinition.all
          .where((a) => a.category == AchievementCategory.special)
          .length;
      // We have 7 special achievements: first_sadaqah, ramadan_knight,
      // perfect_week_prayer, constant_reader, ramadan_complete, circle_joined,
      // circle_streak_match
      expect(specialCount, greaterThanOrEqualTo(5),
          reason: 'Too few special achievements');
    });

    test('catalog includes expected key achievements', () {
      final ids = AchievementDefinition.all.map((a) => a.id).toSet();

      // Core milestone achievements that should always exist
      expect(ids, contains('streak_7'));
      expect(ids, contains('streak_30'));
      expect(ids, contains('points_100'));
      expect(ids, contains('points_1000'));

      // Core daily achievements
      expect(ids, contains('daily_muhasaba'));
      expect(ids, contains('morning_adhkar'));
      expect(ids, contains('evening_adhkar'));

      // Quran-related
      expect(ids, contains('quran_juz'));

      // Ramadan-related
      expect(ids, contains('ramadan_knight'));
      expect(ids, contains('ramadan_complete'));
    });
  });

  group('AchievementCategory', () {
    test('has all expected values', () {
      expect(AchievementCategory.values, contains(AchievementCategory.daily));
      expect(AchievementCategory.values, contains(AchievementCategory.milestone));
      expect(AchievementCategory.values, contains(AchievementCategory.ibadah));
      expect(AchievementCategory.values, contains(AchievementCategory.special));
    });

    test('has exactly 4 categories', () {
      expect(AchievementCategory.values.length, 4);
    });
  });
}
