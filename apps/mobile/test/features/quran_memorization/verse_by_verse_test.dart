// Tests for Verse-by-Verse Memorization Service
//
// Tests for step-by-step memorization functionality.

import 'package:flutter_test/flutter_test.dart';
import 'package:takwa/features/quran_memorization/data/hifz_tracker.dart';
import 'package:takwa/features/quran_memorization/services/verse_by_verse_service.dart';

void main() {
  group('Verse Memorization State', () {
    test('MemorizationState has all required properties', () {
      final state = MemorizationState(
        id: 'state-1',
        surahName: 'Al-Fatiha',
        surahNumber: 1,
        currentVerse: 1,
        endVerse: 7,
        qariName: 'Minshawi',
        status: MemorizationStatus.inProgress,
        startedAt: DateTime.now(),
      );

      expect(state.id, equals('state-1'));
      expect(state.surahName, equals('Al-Fatiha'));
      expect(state.surahNumber, equals(1));
      expect(state.currentVerse, equals(1));
      expect(state.endVerse, equals(7));
      expect(state.qariName, equals('Minshawi'));
      expect(state.status, equals(MemorizationStatus.inProgress));
    });

    test('MemorizationState copyWith works', () {
      final state = MemorizationState(
        id: 'state-1',
        surahName: 'Al-Fatiha',
        surahNumber: 1,
        currentVerse: 1,
        endVerse: 7,
        qariName: 'Minshawi',
        status: MemorizationStatus.inProgress,
        startedAt: DateTime.now(),
      );

      final updated = state.copyWith(
        currentVerse: 2,
        status: MemorizationStatus.completed,
      );

      expect(updated.currentVerse, equals(2));
      expect(updated.status, equals(MemorizationStatus.completed));
      expect(updated.surahName, equals(state.surahName));
    });
  });

  group('Memorization Session', () {
    test('VerseMemorizationSessionItem has correct properties', () {
      final item = VerseMemorizationSessionItem(
        verse: 3,
        memorizedAt: DateTime.now(),
      );

      expect(item.verse, equals(3));
      expect(item.memorizedAt, isNotNull);
    });

    test('VerseMemorizationSession has all properties', () {
      final session = VerseMemorizationSession(
        id: 'session-1',
        surahName: 'Al-Fatiha',
        surahNumber: 1,
        startVerse: 1,
        endVerse: 7,
        status: MemorizationStatus.completed,
        startedAt: DateTime.now(),
        completedAt: DateTime.now(),
        sessions: [
          VerseMemorizationSessionItem(verse: 1, memorizedAt: DateTime.now()),
          VerseMemorizationSessionItem(verse: 2, memorizedAt: DateTime.now()),
        ],
        notes: 'Test notes',
      );

      expect(session.id, equals('session-1'));
      expect(session.surahName, equals('Al-Fatiha'));
      expect(session.surahNumber, equals(1));
      expect(session.startVerse, equals(1));
      expect(session.endVerse, equals(7));
      expect(session.status, equals(MemorizationStatus.completed));
      expect(session.sessions, hasLength(2));
      expect(session.notes, equals('Test notes'));
    });
  });

  group('Memorization Levels', () {
    test('Levels are defined', () {
      expect(VerseByVerseService.levels, isNotEmpty);
      expect(VerseByVerseService.levels.length, greaterThan(0));
    });

    test('Each level has required properties', () {
      for (final level in VerseByVerseService.levels) {
        expect(level.id, isNotEmpty);
        expect(level.name, isNotEmpty);
        expect(level.description, isNotEmpty);
        expect(level.recommendedSurahs, isNotEmpty);
        expect(level.maxVersesPerDay, greaterThan(0));
      }
    });

    test('Beginner level has fewer max verses', () {
      final beginner = VerseByVerseService.levels.first;
      final advanced = VerseByVerseService.levels.last;

      expect(beginner.maxVersesPerDay, lessThanOrEqualTo(advanced.maxVersesPerDay));
    });
  });

  group('Memorization Status', () {
    test('All status values exist', () {
      expect(MemorizationStatus.values, contains(MemorizationStatus.notStarted));
      expect(MemorizationStatus.values, contains(MemorizationStatus.inProgress));
      expect(MemorizationStatus.values, contains(MemorizationStatus.paused));
      expect(MemorizationStatus.values, contains(MemorizationStatus.completed));
      expect(MemorizationStatus.values, contains(MemorizationStatus.needsReview));
    });

    test('Status values are distinct', () {
      final statuses = MemorizationStatus.values;
      final uniqueStatuses = statuses.toSet();
      expect(statuses.length, equals(uniqueStatuses.length));
    });
  });

  group('Memorization Data', () {
    test('MemorizationProgress calculates percentage', () {
      final progress = MemorizationProgress(
        totalPages: 100,
        memorizedPages: 75,
      );
      expect(progress.completionPercentage, equals(75.0));
    });

    test('MemorizationProgress isComplete works', () {
      final incomplete = MemorizationProgress(
        totalPages: 100,
        memorizedPages: 50,
      );
      expect(incomplete.isComplete, isFalse);

      final complete = MemorizationProgress(
        totalPages: 100,
        memorizedPages: 100,
        completedDate: DateTime.now(),
      );
      expect(complete.isComplete, isTrue);
    });

    test('MemorizationSection calculates pagesCount', () {
      final section = MemorizationSection(
        id: 'section-1',
        name: 'Test',
        surahName: 'Test',
        startPage: 1,
        endPage: 10,
        type: 'surah',
        progress: MemorizationProgress(
          totalPages: 10,
          memorizedPages: 5,
        ),
      );
      expect(section.pagesCount, equals(10));
    });

    test('HifzStats has all properties', () {
      final stats = HifzStats(
        totalPagesMemorized: 500,
        totalSessions: 100,
        totalHours: 50,
        currentStreak: 30,
        longestStreak: 60,
        lastSessionDate: DateTime.now(),
        weeklyAveragePages: 10,
        monthlyAveragePages: 30,
      );

      expect(stats.totalPagesMemorized, equals(500));
      expect(stats.totalSessions, equals(100));
      expect(stats.totalHours, equals(50));
      expect(stats.currentStreak, equals(30));
      expect(stats.longestStreak, equals(60));
      expect(stats.weeklyAveragePages, equals(10));
      expect(stats.monthlyAveragePages, equals(30));
    });
  });
}
