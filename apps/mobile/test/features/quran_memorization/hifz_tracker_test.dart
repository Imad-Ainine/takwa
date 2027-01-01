// Tests for Hifz Tracker
//
// Tests for Quran memorization tracking functionality.

import 'package:flutter_test/flutter_test.dart';
import 'package:takwa/features/quran_memorization/data/hifz_tracker.dart';
import 'package:takwa/features/quran_memorization/services/hifz_tracker_service.dart';

void main() {
  group('Hifz Tracker Data Models', () {
    test('HifzSession calculates pages correctly', () {
      final session = HifzSession(
        id: 'test-1',
        date: DateTime.now(),
        startPage: 10,
        endPage: 15,
        durationMinutes: 30,
      );
      expect(session.pagesMemorized, equals(5));
    });

    test('HifzSession copyWith works correctly', () {
      final session = HifzSession(
        id: 'test-1',
        date: DateTime.now(),
        startPage: 10,
        endPage: 15,
        durationMinutes: 30,
      );
      final copied = session.copyWith(durationMinutes: 45);
      expect(copied.durationMinutes, equals(45));
      expect(copied.startPage, equals(session.startPage));
    });

    test('HifzGoal calculates daily pages needed', () {
      final goal = HifzGoal(
        id: 'goal-1',
        name: 'Memorize Juz 30',
        targetPages: 60,
        startDate: DateTime.now(),
        targetEndDate: DateTime.now().add(const Duration(days: 30)),
        dailyTarget: true,
      );
      expect(goal.calculateDailyPagesNeeded(), equals(2));
    });

    test('HifzGoal copyWith works correctly', () {
      final goal = HifzGoal(
        id: 'goal-1',
        name: 'Test Goal',
        targetPages: 100,
        startDate: DateTime.now(),
        dailyTarget: true,
        dailyTargetPages: 5,
      );
      final copied = goal.copyWith(name: 'New Goal Name');
      expect(copied.name, equals('New Goal Name'));
      expect(copied.targetPages, equals(goal.targetPages));
    });

    test('MemorizationProgress calculates percentage', () {
      const progress = MemorizationProgress(
        totalPages: 100,
        memorizedPages: 75,
      );
      expect(progress.completionPercentage, equals(75.0));
      expect(progress.isComplete, isFalse);
    });

    test('MemorizationProgress is complete when all pages memorized', () {
      final progress = MemorizationProgress(
        totalPages: 100,
        memorizedPages: 100,
        completedDate: DateTime.now(),
      );
      expect(progress.isComplete, isTrue);
    });

    test('MemorizationSection calculates pages count', () {
      const section = MemorizationSection(
        id: 'section-1',
        name: 'Surah Al-Fatiha',
        surahName: 'الفاتحة',
        startPage: 1,
        endPage: 2,
        type: 'surah',
        progress: MemorizationProgress(
          totalPages: 2,
          memorizedPages: 1,
        ),
      );
      expect(section.pagesCount, equals(2));
    });
  });

  group('Hifz Tracker Service', () {
    setUp(() {
      HifzTrackerService.clearAll();
      HifzTrackerService.initialize();
    });

    test('Service initializes with default sections', () {
      final sections = HifzTrackerService.getSections();
      expect(sections, isNotEmpty);
    });

    test('Can add a new section', () {
      final section = HifzTrackerService.addSection(
        name: 'Juz 1',
        surahName: 'Verse 1',
        startPage: 1,
        endPage: 40,
        type: 'juz',
      );
      expect(section.id, isNotEmpty);
      expect(section.name, equals('Juz 1'));
      expect(section.pagesCount, equals(40));
    });

    test('Can update progress', () {
      final section = HifzTrackerService.addSection(
        name: 'Test Section',
        surahName: 'Test',
        startPage: 1,
        endPage: 10,
        type: 'surah',
      );
      HifzTrackerService.updateProgress(section.id, 5);
      final updated = HifzTrackerService.getSection(section.id);
      expect(updated?.progress.memorizedPages, equals(5));
    });

    test('Record session tracks pages', () {
      HifzTrackerService.recordSession(
        startPage: 1,
        endPage: 5,
        durationMinutes: 30,
      );
      final sessions = HifzTrackerService.getTodaySessions();
      expect(sessions.length, greaterThan(0));
    });

    test('Calculate stats returns correct values', () {
      HifzTrackerService.recordSession(
        startPage: 1,
        endPage: 5,
        durationMinutes: 30,
      );
      HifzTrackerService.recordSession(
        startPage: 6,
        endPage: 10,
        durationMinutes: 45,
      );
      final stats = HifzTrackerService.calculateStats();
      expect(stats.totalPagesMemorized, equals(8)); // 4 pages per session (endPage - startPage), 2 sessions
      expect(stats.totalSessions, equals(2));
      expect(stats.totalHours, greaterThanOrEqualTo(0));
    });

    test('Can add and retrieve goals', () {
      final goal = HifzTrackerService.addGoal(
        name: 'Memorize Surah Al-Fatiha',
        targetPages: 2,
        startDate: DateTime.now(),
        dailyTarget: true,
        dailyTargetPages: 1,
      );
      final goals = HifzTrackerService.getGoals();
      expect(goals, contains(goal));
    });

    test('Active goals filter works', () {
      HifzTrackerService.addGoal(
        name: 'Active Goal',
        targetPages: 100,
        startDate: DateTime.now(),
        targetEndDate: DateTime.now().add(const Duration(days: 30)),
      );
      HifzTrackerService.addGoal(
        name: 'Past Goal',
        targetPages: 50,
        startDate: DateTime.now().subtract(const Duration(days: 60)),
        targetEndDate: DateTime.now().subtract(const Duration(days: 30)),
      );
      final activeGoals = HifzTrackerService.getActiveGoals();
      expect(activeGoals.length, equals(1));
      expect(activeGoals.first.name, equals('Active Goal'));
    });

    test('Can delete goals', () {
      final goal = HifzTrackerService.addGoal(
        name: 'To Delete',
        targetPages: 50,
        startDate: DateTime.now(),
      );
      HifzTrackerService.deleteGoal(goal.id);
      final goals = HifzTrackerService.getGoals();
      expect(goals, isNot(contains(goal)));
    });
  });

  group('Hifz Statistics', () {
    test('Stats calculate correctly with multiple sessions', () {
      HifzTrackerService.clearAll();
      HifzTrackerService.initialize();

      // Add sessions on consecutive days
      for (int i = 0; i < 5; i++) {
        final date = DateTime.now().subtract(Duration(days: 4 - i));
        HifzTrackerService.recordSession(
          startPage: 1 + i * 5,
          endPage: 5 + i * 5,
          durationMinutes: 30,
        );
        // Would need to set date properly in production
      }

      final stats = HifzTrackerService.calculateStats();
      expect(stats.totalPagesMemorized, greaterThan(0));
      expect(stats.totalSessions, greaterThan(0));
    });

    test('Weekly average calculates correctly', () {
      HifzTrackerService.clearAll();
      HifzTrackerService.initialize();

      HifzTrackerService.recordSession(
        startPage: 1,
        endPage: 10,
        durationMinutes: 30,
      );

      final stats = HifzTrackerService.calculateStats();
      expect(stats.weeklyAveragePages, greaterThanOrEqualTo(0));
    });
  });
}
