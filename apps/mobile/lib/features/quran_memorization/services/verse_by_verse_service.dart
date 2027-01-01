// Verse-by-Verse Memorization Service
//
// Service for step-by-step verse memorization aid.

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// Service for helping users memorize Quran verse by verse.
class VerseByVerseService {
  /// The current memorization state.
  static MemorizationState? _currentState;

  /// List of memorization sessions.
  static final List<VerseMemorizationSession> _sessions = [];

  /// Available memorization levels.
  static const List<MemorizationLevel> levels = [
    MemorizationLevel(
      id: 'beginner',
      name: 'Beginner',
      description: 'Start with short surahs (Juz 30)',
      recommendedSurahs: ['Juz 30'],
      maxVersesPerDay: 3,
    ),
    MemorizationLevel(
      id: 'intermediate',
      name: 'Intermediate',
      description: 'Practice medium surahs',
      recommendedSurahs: ['Juz 30', 'Juz 29', 'Juz 28'],
      maxVersesPerDay: 5,
    ),
    MemorizationLevel(
      id: 'advanced',
      name: 'Advanced',
      description: 'Challenge with longer surahs',
      recommendedSurahs: ['All'],
      maxVersesPerDay: 10,
    ),
  ];

  /// Initialize the service.
  static void initialize() {
    debugPrint('Verse-by-Verse Service initialized');
  }

  /// Start memorization of a specific verse/range.
  static Future<void> startMemorization({
    required String surahName,
    required int surahNumber,
    required int startVerse,
    required int endVerse,
    required String qariName,
    String? notes,
  }) async {
    _currentState = MemorizationState(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      surahName: surahName,
      surahNumber: surahNumber,
      currentVerse: startVerse,
      endVerse: endVerse,
      qariName: qariName,
      status: MemorizationStatus.inProgress,
      startedAt: DateTime.now(),
      notes: notes,
    );

    await _playVerse(startVerse);
    debugPrint('Started memorization: $surahName:$startVerse-$endVerse');
  }

  /// Play the current verse audio.
  static Future<void> _playVerse(int verseNumber) async {
    if (_currentState == null) return;

    try {
      final player = AudioPlayer();
      final assetPath = _getVerseAudioPath(
        _currentState!.qariName,
        _currentState!.surahName,
        verseNumber,
      );

      await player.setAsset(assetPath);
      await player.setVolume(1.0);
      await player.play();

      // Stop after the verse plays
      final duration = await player.getDuration();
      if (duration != null) {
        await player.seek(Duration.zero);
        await player.play();
        // In production, would track playback position
      }

      debugPrint('Playing verse: $_currentState!.surahName:${_currentState!.currentVerse}');
    } catch (e) {
      debugPrint('Error playing verse: $e');
    }
  }

  /// Get the audio path for a verse.
  static String _getVerseAudioPath(
    String qariName,
    String surahName,
    int verseNumber,
  ) {
    return 'assets/audio/quran/${qariName.toLowerCase().replaceAll('_', '-')}/${surahName}/$verseNumber.mp3';
  }

  /// Mark the current verse as memorized and move to next.
  static Future<void> markVerseMemorized() async {
    if (_currentState == null) return;

    final currentVerse = _currentState!.currentVerse;
    final endVerse = _currentState!.endVerse;

    // Update session
    if (_currentState!.sessions == null) {
      _currentState!.sessions = [];
    }
    _currentState!.sessions!.add(VerseMemorizationSessionItem(
      verse: currentVerse,
      memorizedAt: DateTime.now(),
    ));

    // Move to next verse
    if (currentVerse < endVerse) {
      _currentState!.currentVerse = currentVerse + 1;
      await _playVerse(_currentState!.currentVerse);
    } else {
      // Finished memorization
      _currentState!.status = MemorizationStatus.completed;
      _currentState!.completedAt = DateTime.now();
      debugPrint('Memorization completed: $_currentState!.surahName');
    }

    debugPrint('Marked verse $currentVerse as memorized');
  }

  /// Mark the current verse as needs review.
  static Future<void> markVerseNeedsReview() async {
    if (_currentState == null) return;

    if (_currentState!.reviewList == null) {
      _currentState!.reviewList = [];
    }
    _currentState!.reviewList!.add(_currentState!.currentVerse);

    debugPrint('Marked verse ${_currentState!.currentVerse} for review');
  }

  /// Get the current memorization state.
  static MemorizationState? getCurrentState() {
    return _currentState;
  }

  /// Check if memorization is in progress.
  static bool get isMemorizing => _currentState != null &&
      _currentState!.status == MemorizationStatus.inProgress;

  /// Skip to a specific verse.
  static Future<void> skipToVerse(int verseNumber) async {
    if (_currentState == null) return;
    if (verseNumber < _currentState!.currentVerse ||
        verseNumber > _currentState!.endVerse) {
      return;
    }

    _currentState!.currentVerse = verseNumber;
    await _playVerse(verseNumber);
    debugPrint('Skipped to verse $verseNumber');
  }

  /// Stop memorization.
  static void stopMemorization() {
    if (_currentState != null) {
      _currentState!.status = MemorizationStatus.paused;
      debugPrint('Memorization paused');
    }
  }

  /// Resume memorization.
  static Future<void> resumeMemorization() async {
    if (_currentState == null) return;

    _currentState!.status = MemorizationStatus.inProgress;
    await _playVerse(_currentState!.currentVerse);
    debugPrint('Memorization resumed');
  }

  /// Save memorization session to database.
  static void saveSession() {
    if (_currentState == null) return;

    final session = VerseMemorizationSession(
      id: _currentState!.id,
      surahName: _currentState!.surahName,
      surahNumber: _currentState!.surahNumber,
      startVerse: _currentState!.sessions?.first?.verse ?? _currentState!.currentVerse,
      endVerse: _currentState!.currentVerse,
      status: _currentState!.status,
      startedAt: _currentState!.startedAt,
      completedAt: _currentState!.completedAt,
      sessions: _currentState!.sessions!,
      notes: _currentState!.notes,
    );

    _sessions.add(session);
    debugPrint('Saved memorization session: $session');
  }

  /// Get memorization history.
  static List<VerseMemorizationSession> getHistory() {
    return List.unmodifiable(_sessions);
  }

  /// Get sessions for a surah.
  static List<VerseMemorizationSession> getSessionsForSurah(int surahNumber) {
    return _sessions.where((s) => s.surahNumber == surahNumber).toList();
  }

  /// Set current Qari for memorization.
  static Future<void> setQari(String qariName) async {
    if (_currentState != null) {
      _currentState!.qariName = qariName;
      if (_currentState!.status == MemorizationStatus.inProgress) {
        await _playVerse(_currentState!.currentVerse);
      }
    }
    debugPrint('Set Qari to: $qariName');
  }

  /// Reset current memorization.
  static void resetMemorization() {
    _currentState = null;
    debugPrint('Reset memorization');
  }

  /// Get recommended surahs for current level.
  static List<String> getRecommendedSurahs(String levelId) {
    final matching = levels.where((l) => l.id == levelId);
    final level = matching.isEmpty ? null : matching.first;
    if (level == null) return [];

    if (level.recommendedSurahs.contains('All')) {
      return _getAllSurahs();
    }
    return level.recommendedSurahs;
  }

  /// Get all surahs for memorization.
  static List<String> _getAllSurahs() {
    return [
      'Al-Fatiha',
      'Al-Baqarah',
      'Al-Imran',
      'An-Nisa',
      'Al-Ma\'idah',
      'Al-An\'am',
      'Al-A\'raf',
      'Al-Anfal',
      'At-Tawbah',
      'Yunus',
      'Hud',
      'Salat',
      'Al-Ahzab',
      'Al-Saff',
      'Al-Jumu\'ah',
      'Al-Munafiqun',
      'Al-Taghabun',
      'Al-Talaq',
      'Al-Tahrim',
      'Al-Mulk',
      'Al-Qalam',
      'Al-Haqqah',
      'Al-Ma\'arij',
      'Nuh',
      'Al-Jinn',
      'Al-Muzzammil',
      'Al-Muddaththir',
      'Al-Qiyamah',
      'Al-Insan',
      'Al-Mursalat',
      'An-Naba',
      'An-Nazi\'at',
      'Abasa',
      'Al-Takwir',
      'Al-Infitar',
      'Al-Mutaffifin',
      'Al-Inshiqaq',
      'Al-Buruj',
      'At-Tariq',
      'Al-A\'la',
      'Al-Ghashiyah',
      'Al-Fajr',
      'Al-Balad',
      'Az-Zalzalah',
      'Al-Bayyinah',
      'Al-Qadr',
      'Al-Infitar',
      'Al-Musaddas',
      'Al-Mulk',
      'Al-Qalam',
      'Al-Haqqah',
      'Al-Ma\'arij',
      'Nuh',
      'Al-Jinn',
      'Al-Muzzammil',
      'Al-Muddaththir',
      'Al-Qiyamah',
      'Al-Insan',
      'Al-Mursalat',
      'An-Naba',
      'An-Nazi\'at',
      'Abasa',
      'Al-Takwir',
      'Al-Infitar',
      'Al-Mutaffifin',
      'Al-Inshiqaq',
      'Al-Buruj',
      'At-Tariq',
      'Al-A\'la',
      'Al-Ghashiyah',
      'Al-Fajr',
      'Al-Balad',
      'Az-Zalzalah',
      'Al-Bayyinah',
      'Al-Qadr',
    ];
  }
}

/// State of verse memorization.
class MemorizationState {
  final String id;
  final String surahName;
  final int surahNumber;
  int currentVerse;
  final int endVerse;
  String qariName;
  MemorizationStatus status;
  DateTime startedAt;
  DateTime? completedAt;
  List<VerseMemorizationSessionItem>? sessions;
  List<int>? reviewList;
  String? notes;

  MemorizationState({
    required this.id,
    required this.surahName,
    required this.surahNumber,
    required this.currentVerse,
    required this.endVerse,
    required this.qariName,
    required this.status,
    required this.startedAt,
    this.completedAt,
    this.sessions,
    this.reviewList,
    this.notes,
  });

  MemorizationState copyWith({
    String? id,
    String? surahName,
    int? surahNumber,
    int? currentVerse,
    int? endVerse,
    String? qariName,
    MemorizationStatus? status,
    DateTime? startedAt,
    DateTime? completedAt,
    List<VerseMemorizationSessionItem>? sessions,
    List<int>? reviewList,
    String? notes,
  }) {
    return MemorizationState(
      id: id ?? this.id,
      surahName: surahName ?? this.surahName,
      surahNumber: surahNumber ?? this.surahNumber,
      currentVerse: currentVerse ?? this.currentVerse,
      endVerse: endVerse ?? this.endVerse,
      qariName: qariName ?? this.qariName,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      sessions: sessions ?? this.sessions,
      reviewList: reviewList ?? this.reviewList,
      notes: notes ?? this.notes,
    );
  }
}

/// Status of memorization.
enum MemorizationStatus {
  notStarted,
  inProgress,
  paused,
  completed,
  needsReview,
}

/// A memorization session item.
class VerseMemorizationSessionItem {
  final int verse;
  final DateTime memorizedAt;

  const VerseMemorizationSessionItem({
    required this.verse,
    required this.memorizedAt,
  });
}

/// A complete memorization session.
class VerseMemorizationSession {
  final String id;
  final String surahName;
  final int surahNumber;
  final int startVerse;
  final int endVerse;
  final MemorizationStatus status;
  final DateTime startedAt;
  final DateTime? completedAt;
  final List<VerseMemorizationSessionItem> sessions;
  final String? notes;

  const VerseMemorizationSession({
    required this.id,
    required this.surahName,
    required this.surahNumber,
    required this.startVerse,
    required this.endVerse,
    required this.status,
    required this.startedAt,
    this.completedAt,
    required this.sessions,
    this.notes,
  });
}

/// A memorization level.
class MemorizationLevel {
  final String id;
  final String name;
  final String description;
  final List<String> recommendedSurahs;
  final int maxVersesPerDay;

  const MemorizationLevel({
    required this.id,
    required this.name,
    required this.description,
    required this.recommendedSurahs,
    required this.maxVersesPerDay,
  });
}
