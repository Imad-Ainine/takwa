// Unit tests for Taqwa level calculations.
//
// The Taqwa level is a spiritual progress indicator based on total points
// earned. These tests verify the level calculation logic works correctly.

import 'package:flutter_test/flutter_test.dart';
import 'package:takwa/core/utils/taqwa_level_display.dart';

void main() {
  group('taqwaLevelFor', () {
    test('returns beginner level for zero points', () {
      expect(taqwaLevelFor(0), TaqwaLevel.beginner);
    });

    test('returns beginner level for low points', () {
      expect(taqwaLevelFor(1), TaqwaLevel.beginner);
      expect(taqwaLevelFor(99), TaqwaLevel.beginner);
    });

    test('returns novice level at 100 points', () {
      expect(taqwaLevelFor(100), TaqwaLevel.novice);
    });

    test('returns novice level for points in novice range', () {
      expect(taqwaLevelFor(100), TaqwaLevel.novice);
      expect(taqwaLevelFor(499), TaqwaLevel.novice);
    });

    test('returns dedicated level at 500 points', () {
      expect(taqwaLevelFor(500), TaqwaLevel.dedicated);
    });

    test('returns dedicated level for points in dedicated range', () {
      expect(taqwaLevelFor(500), TaqwaLevel.dedicated);
      expect(taqwaLevelFor(999), TaqwaLevel.dedicated);
    });

    test('returns committed level at 1000 points', () {
      expect(taqwaLevelFor(1000), TaqwaLevel.committed);
    });

    test('returns committed level for points in committed range', () {
      expect(taqwaLevelFor(1000), TaqwaLevel.committed);
      expect(tawqaLevelFor(4999), TaqwaLevel.committed);
    });

    test('returns steadfast level at 5000 points', () {
      expect(taqwaLevelFor(5000), TaqwaLevel.steadfast);
    });

    test('returns steadfast level for points in steadfast range', () {
      expect(taqwaLevelFor(5000), TaqwaLevel.steadfast);
      expect(taqwaLevelFor(9999), TaqwaLevel.steadfast);
    });

    test('returns illuminated level at 10000 points', () {
      expect(taqwaLevelFor(10000), TaqwaLevel.illuminated);
    });

    test('returns illuminated level for very high points', () {
      expect(taqwaLevelFor(10000), TaqwaLevel.illuminated);
      expect(taqwaLevelFor(99999), TaqwaLevel.illuminated);
    });

    test('returns illuminated level for maximum realistic points', () {
      // Even at very high point totals, the highest level is illuminated
      expect(taqwaLevelFor(100000), TaqwaLevel.illuminated);
    });

    test('boundaries are inclusive on the lower end', () {
      // Exactly at each threshold should give that level
      expect(taqwaLevelFor(0), TaqwaLevel.beginner);
      expect(taqwaLevelFor(100), TaqwaLevel.novice);
      expect(taqwaLevelFor(500), TaqwaLevel.dedicated);
      expect(taqwaLevelFor(1000), TaqwaLevel.committed);
      expect(taqwaLevelFor(5000), TaqwaLevel.steadfast);
      expect(taqwaLevelFor(10000), TaqwaLevel.illuminated);
    });

    test('points one below threshold stays at previous level', () {
      expect(taqwaLevelFor(99), TaqwaLevel.beginner);
      expect(taqwaLevelFor(499), TaqwaLevel.novice);
      expect(taqwaLevelFor(999), TaqwaLevel.dedicated);
      expect(taqwaLevelFor(4999), TaqwaLevel.committed);
      expect(taqwaLevelFor(9999), TaqwaLevel.steadfast);
    });
  });

  group('TaqwaLevel enum', () {
    test('has all expected levels', () {
      expect(TaqwaLevel.values, contains(TaqwaLevel.beginner));
      expect(TaqwaLevel.values, contains(TaqwaLevel.novice));
      expect(TaqwaLevel.values, contains(TaqwaLevel.dedicated));
      expect(TaqwaLevel.values, contains(TaqwaLevel.committed));
      expect(TaqwaLevel.values, contains(TaqwaLevel.steadfast));
      expect(TaqwaLevel.values, contains(TaqwaLevel.illuminated));
    });

    test('has exactly 6 levels', () {
      expect(TaqwaLevel.values.length, 6);
    });

    test('levels are in ascending order of spiritual progress', () {
      final levels = TaqwaLevel.values;
      expect(levels[0], TaqwaLevel.beginner);
      expect(levels[1], TaqwaLevel.novice);
      expect(levels[2], TaqwaLevel.dedicated);
      expect(levels[3], TaqwaLevel.committed);
      expect(levels[4], TaqwaLevel.steadfast);
      expect(levels[5], TaqwaLevel.illuminated);
    });
  });

  group('level thresholds', () {
    test('milestones match Islamic spiritual development stages', () {
      // These thresholds represent spiritual milestones:
      // - Beginner (0-99): Just starting the journey
      // - Novice (100-499): Building consistent habits
      // - Dedicated (500-999): Committed to regular practice
      // - Committed (1000-4999): Deeply committed to Taqwa
      // - Steadfast (5000-9999): Consistent over long periods
      // - Illuminated (10000+): High level of spiritual awareness

      expect(TaqwaLevel.beginner.index, 0);
      expect(TaqwaLevel.novice.index, 1);
      expect(TaqwaLevel.dedicated.index, 2);
      expect(TaqwaLevel.committed.index, 3);
      expect(TaqwaLevel.steadfast.index, 4);
      expect(TaqwaLevel.illuminated.index, 5);
    });
  });
}
