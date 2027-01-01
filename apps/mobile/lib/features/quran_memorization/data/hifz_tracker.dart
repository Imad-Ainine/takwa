// Hifz Tracker Data Model
//
// Data structures for Quran memorization tracking.


/// Represents a Hifz (memorization) session.
class HifzSession {
  final String id;
  final DateTime date;
  final int startPage;
  final int endPage;
  final int durationMinutes;
  final bool completed;
  final String? notes;

  const HifzSession({
    required this.id,
    required this.date,
    required this.startPage,
    required this.endPage,
    required this.durationMinutes,
    this.completed = true,
    this.notes,
  });

  int get pagesMemorized => endPage - startPage;

  HifzSession copyWith({
    String? id,
    DateTime? date,
    int? startPage,
    int? endPage,
    int? durationMinutes,
    bool? completed,
    String? notes,
  }) {
    return HifzSession(
      id: id ?? this.id,
      date: date ?? this.date,
      startPage: startPage ?? this.startPage,
      endPage: endPage ?? this.endPage,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      completed: completed ?? this.completed,
      notes: notes ?? this.notes,
    );
  }
}

/// Represents a Hifz goal/target.
class HifzGoal {
  final String id;
  final String name;
  final int targetPages;
  final DateTime startDate;
  final DateTime? targetEndDate;
  final bool dailyTarget;
  final int? dailyTargetPages;

  const HifzGoal({
    required this.id,
    required this.name,
    required this.targetPages,
    required this.startDate,
    this.targetEndDate,
    this.dailyTarget = false,
    this.dailyTargetPages,
  });

  /// Calculate daily pages needed to reach goal by target date.
  int calculateDailyPagesNeeded() {
    if (!dailyTarget || targetEndDate == null) return 0;
    
    final now = DateTime.now();
    if (now.isAfter(targetEndDate)) return targetPages;

    final today = DateTime(now.year, now.month, now.day);
    final endDay = DateTime(
      targetEndDate!.year,
      targetEndDate.month,
      targetEndDate.day,
    );
    final daysRemaining = endDay.difference(today).inDays;
    if (daysRemaining <= 0) return targetPages;
    
    return (targetPages / daysRemaining).ceil();
  }

  HifzGoal copyWith({
    String? id,
    String? name,
    int? targetPages,
    DateTime? startDate,
    DateTime? targetEndDate,
    bool? dailyTarget,
    int? dailyTargetPages,
  }) {
    return HifzGoal(
      id: id ?? this.id,
      name: name ?? this.name,
      targetPages: targetPages ?? this.targetPages,
      startDate: startDate ?? this.startDate,
      targetEndDate: targetEndDate ?? this.targetEndDate,
      dailyTarget: dailyTarget ?? this.dailyTarget,
      dailyTargetPages: dailyTargetPages ?? this.dailyTargetPages,
    );
  }
}

/// Represents memorization progress for a section.
class MemorizationProgress {
  final int totalPages;
  final int memorizedPages;
  final DateTime? lastReviewed;
  final DateTime? completedDate;

  const MemorizationProgress({
    required this.totalPages,
    required this.memorizedPages,
    this.lastReviewed,
    this.completedDate,
  });

  double get completionPercentage =>
      totalPages > 0 ? (memorizedPages / totalPages) * 100 : 0;

  bool get isComplete => memorizedPages >= totalPages;

  MemorizationProgress copyWith({
    int? totalPages,
    int? memorizedPages,
    DateTime? lastReviewed,
    DateTime? completedDate,
  }) {
    return MemorizationProgress(
      totalPages: totalPages ?? this.totalPages,
      memorizedPages: memorizedPages ?? this.memorizedPages,
      lastReviewed: lastReviewed ?? this.lastReviewed,
      completedDate: completedDate ?? this.completedDate,
    );
  }
}

/// Represents a Quran section for memorization.
class MemorizationSection {
  final String id;
  final String name;
  final String surahName;
  final int startPage;
  final int endPage;
  final String type; // 'juz', 'hizb', 'rub', 'page', 'surah'
  final MemorizationProgress progress;

  const MemorizationSection({
    required this.id,
    required this.name,
    required this.surahName,
    required this.startPage,
    required this.endPage,
    required this.type,
    required this.progress,
  });

  int get pagesCount => endPage - startPage + 1;

  MemorizationSection copyWith({
    String? id,
    String? name,
    String? surahName,
    int? startPage,
    int? endPage,
    String? type,
    MemorizationProgress? progress,
  }) {
    return MemorizationSection(
      id: id ?? this.id,
      name: name ?? this.name,
      surahName: surahName ?? this.surahName,
      startPage: startPage ?? this.startPage,
      endPage: endPage ?? this.endPage,
      type: type ?? this.type,
      progress: progress ?? this.progress,
    );
  }
}

/// Statistics for Hifz tracking.
class HifzStats {
  final int totalPagesMemorized;
  final int totalSessions;
  final int totalHours;
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastSessionDate;
  final int weeklyAveragePages;
  final int monthlyAveragePages;

  const HifzStats({
    required this.totalPagesMemorized,
    required this.totalSessions,
    required this.totalHours,
    required this.currentStreak,
    required this.longestStreak,
    this.lastSessionDate,
    required this.weeklyAveragePages,
    required this.monthlyAveragePages,
  });

  HifzStats copyWith({
    int? totalPagesMemorized,
    int? totalSessions,
    int? totalHours,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastSessionDate,
    int? weeklyAveragePages,
    int? monthlyAveragePages,
  }) {
    return HifzStats(
      totalPagesMemorized: totalPagesMemorized ?? this.totalPagesMemorized,
      totalSessions: totalSessions ?? this.totalSessions,
      totalHours: totalHours ?? this.totalHours,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastSessionDate: lastSessionDate ?? this.lastSessionDate,
      weeklyAveragePages: weeklyAveragePages ?? this.weeklyAveragePages,
      monthlyAveragePages: monthlyAveragePages ?? this.monthlyAveragePages,
    );
  }
}

/// Word count for a verse or range.
class WordCount {
  final int totalWords;
  final int memorizationProgress;

  const WordCount({
    required this.totalWords,
    this.memorizationProgress = 0,
  });
}
