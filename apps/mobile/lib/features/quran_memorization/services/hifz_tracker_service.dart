// Hifz Tracker Service
//
// Service for tracking Quran memorization progress.

import 'package:flutter/foundation.dart';
import 'package:takwa/features/quran_memorization/data/hifz_tracker.dart';

/// Service for managing Quran memorization (Hifz) tracking.
class HifzTrackerService {
  /// Map of memorization sections.
  static final Map<String, MemorizationSection> _sections = {};

  /// List of Hifz sessions.
  static final List<HifzSession> _sessions = [];

  /// List of Hifz goals.
  static final List<HifzGoal> _goals = [];

  /// Initialize the service.
  static void initialize() {
    _loadInitialData();
    debugPrint('Hifz Tracker Service initialized');
  }

  /// Load initial data (placeholder for database loading).
  static void _loadInitialData() {
    // Would load from database in production
    // Create default sections for demonstration
    _sections['surah-baqara'] = const MemorizationSection(
      id: 'surah-baqara',
      name: 'Surah Al-Baqarah',
      surahName: 'الْبَقَرَة',
      startPage: 1,
      endPage: 286,
      type: 'surah',
      progress: const MemorizationProgress(
        totalPages: 286,
        memorizedPages: 0,
      ),
    );

    _sections['juz-1'] = const MemorizationSection(
      id: 'juz-1',
      name: 'Juz 1 (Alif Lam Meem)',
      surahName: 'الْبَقَرَة',
      startPage: 1,
      endPage: 40,
      type: 'juz',
      progress: const MemorizationProgress(
        totalPages: 40,
        memorizedPages: 0,
      ),
    );

    _sections['juz-30'] = const MemorizationSection(
      id: 'juz-30',
      name: 'Juz 30 (Amma)',
      surahName: 'النَّابِ',
      startPage: 599,
      endPage: 604,
      type: 'juz',
      progress: const MemorizationProgress(
        totalPages: 6,
        memorizedPages: 0,
      ),
    );
  }

  /// Get all memorization sections.
  static List<MemorizationSection> getSections() {
    return _sections.values.toList();
  }

  /// Get a section by ID.
  static MemorizationSection? getSection(String id) {
    return _sections[id];
  }

  /// Add a new memorization section.
  static MemorizationSection addSection({
    required String name,
    required String surahName,
    required int startPage,
    required int endPage,
    required String type,
  }) {
    final id = '${name.toLowerCase().replaceAll(' ', '-')}-$startPage';
    final section = MemorizationSection(
      id: id,
      name: name,
      surahName: surahName,
      startPage: startPage,
      endPage: endPage,
      type: type,
      progress: MemorizationProgress(
        totalPages: endPage - startPage + 1,
        memorizedPages: 0,
      ),
    );
    _sections[id] = section;
    debugPrint('Added section: $name');
    return section;
  }

  /// Update memorization progress for a section.
  static void updateProgress(String sectionId, int memorizedPages) {
    final section = _sections[sectionId];
    if (section == null) return;

    var newProgress = section.progress.copyWith(
      memorizedPages: memorizedPages,
      lastReviewed: DateTime.now(),
    );

    if (memorizedPages >= section.progress.totalPages && !section.progress.isComplete) {
      newProgress = newProgress.copyWith(completedDate: DateTime.now());
    }

    _sections[sectionId] = section.copyWith(progress: newProgress);
    debugPrint('Updated progress for $sectionId: $memorizedPages pages');
  }

  /// Record a Hifz session.
  static void recordSession({
    required int startPage,
    required int endPage,
    required int durationMinutes,
    String? notes,
  }) {
    final session = HifzSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      startPage: startPage,
      endPage: endPage,
      durationMinutes: durationMinutes,
      notes: notes,
    );
    _sessions.add(session);
    debugPrint('Recorded session: ${session.pagesMemorized} pages in ${session.durationMinutes} min');

    // Update relevant sections
    for (final section in _sections.values) {
      if (endPage >= section.startPage && startPage <= section.endPage) {
        final overlapStart = startPage > section.startPage ? startPage : section.startPage;
        final overlapEnd = endPage < section.endPage ? endPage : section.endPage;
        final overlapPages = overlapEnd - overlapStart + 1;

        final currentMemorized = section.progress.memorizedPages;
        final newMemorized = (currentMemorized + overlapPages)
            .clamp(0, section.progress.totalPages);
        updateProgress(section.id, newMemorized);
      }
    }
  }

  /// Get all sessions.
  static List<HifzSession> getSessions() {
    return List.unmodifiable(_sessions);
  }

  /// Get sessions for a date range.
  static List<HifzSession> getSessionsForDateRange(DateTime start, DateTime end) {
    return _sessions.where((s) {
      return s.date.isAfter(start) && s.date.isBefore(end);
    }).toList();
  }

  /// Get today's sessions.
  static List<HifzSession> getTodaySessions() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _sessions.where((s) {
      final sessionDate = DateTime(s.date.year, s.date.month, s.date.day);
      return sessionDate.isAtSameMomentAs(today);
    }).toList();
  }

  /// Get this week's sessions.
  static List<HifzSession> getCurrentWeekSessions() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final start = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    final end = start.add(const Duration(days: 7));
    return getSessionsForDateRange(start, end);
  }

  /// Get this month's sessions.
  static List<HifzSession> getCurrentMonthSessions() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 1);
    return getSessionsForDateRange(start, end);
  }

  /// Add a Hifz goal.
  static HifzGoal addGoal({
    required String name,
    required int targetPages,
    required DateTime startDate,
    DateTime? targetEndDate,
    bool dailyTarget = false,
    int? dailyTargetPages,
  }) {
    final goal = HifzGoal(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      targetPages: targetPages,
      startDate: startDate,
      targetEndDate: targetEndDate,
      dailyTarget: dailyTarget,
      dailyTargetPages: dailyTargetPages,
    );
    _goals.add(goal);
    debugPrint('Added goal: $name');
    return goal;
  }

  /// Get all goals.
  static List<HifzGoal> getGoals() {
    return List.unmodifiable(_goals);
  }

  /// Get active goals.
  static List<HifzGoal> getActiveGoals() {
    final now = DateTime.now();
    return _goals.where((g) {
      return g.startDate.isBefore(now) &&
          (g.targetEndDate == null || g.targetEndDate!.isAfter(now));
    }).toList();
  }

  /// Update a goal.
  static void updateGoal(String goalId, HifzGoal updatedGoal) {
    final index = _goals.indexWhere((g) => g.id == goalId);
    if (index >= 0) {
      _goals[index] = updatedGoal;
      debugPrint('Updated goal: $goalId');
    }
  }

  /// Delete a goal.
  static void deleteGoal(String goalId) {
    _goals.removeWhere((g) => g.id == goalId);
    debugPrint('Deleted goal: $goalId');
  }

  /// Calculate statistics.
  static HifzStats calculateStats() {
    final sessions = _sessions;
    final totalPages = sessions.fold(0, (sum, s) => sum + s.pagesMemorized);
    final totalMinutes = sessions.fold(0, (sum, s) => sum + s.durationMinutes);
    final totalHours = (totalMinutes / 60).round();

    // Calculate streaks
    int currentStreak = 0;
    int longestStreak = 0;
    final sortedDates = _sessions.map((s) {
      return DateTime(s.date.year, s.date.month, s.date.day);
    }).toSet().toList()..sort();

    if (sortedDates.isNotEmpty) {
      int streak = 0;
      for (int i = sortedDates.length - 1; i >= 0; i--) {
        if (i == sortedDates.length - 1) {
          streak = 1;
        } else {
          final diff = sortedDates[i + 1].difference(sortedDates[i]).inDays;
          if (diff == 1) {
            streak++;
          } else {
            break;
          }
        }
        currentStreak = streak;
      }
      longestStreak = currentStreak;
    }

    // Calculate averages
    final weeklySessions = getCurrentWeekSessions();
    final weeklyPages = weeklySessions.fold(0, (sum, s) => sum + s.pagesMemorized);
    final weeklyAverage = weeklySessions.isNotEmpty
        ? (weeklyPages / weeklySessions.length).round()
        : 0;

    final monthlySessions = getCurrentMonthSessions();
    final monthlyPages = monthlySessions.fold(0, (sum, s) => sum + s.pagesMemorized);
    final monthlyAverage = monthlySessions.isNotEmpty
        ? (monthlyPages / monthlySessions.length).round()
        : 0;

    final today = DateTime.now();
    final lastSession = sessions.isEmpty ? null : sessions.last.date;

    return HifzStats(
      totalPagesMemorized: totalPages,
      totalSessions: sessions.length,
      totalHours: totalHours,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      lastSessionDate: lastSession,
      weeklyAveragePages: weeklyAverage,
      monthlyAveragePages: monthlyAverage,
    );
  }

  /// Clear all data (for testing).
  static void clearAll() {
    _sections.clear();
    _sessions.clear();
    _goals.clear();
    debugPrint('Cleared all Hifz data');
  }
}
