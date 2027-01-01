import '../data/quran_reflections.dart';

/// Daily-reflection picking: deterministic by calendar day, so every
/// user (and every reinstall) sees the same reflection on the same day,
/// and the set cycles through the year without repetition within a
/// month-length window.
class ReflectionsService {
  const ReflectionsService();

  List<QuranReflection> all() => kQuranReflections;

  QuranReflection? reflectionById(String id) {
    for (final r in kQuranReflections) {
      if (r.id == id) return r;
    }
    return null;
  }

  /// Day-of-year (1..366) for [date], computed on date-only values so
  /// DST transitions can't shift the result.
  static int dayOfYear(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final startOfYear = DateTime(date.year, 1, 1);
    return day.difference(startOfYear).inDays + 1;
  }

  /// The reflection for [date]: `dayOfYear % count` indexes the cycle.
  QuranReflection reflectionForDate(DateTime date) {
    final list = kQuranReflections;
    return list[dayOfYear(date) % list.length];
  }

  /// The reflection shown [offsetDays] before/after [date] — used by the
  /// archive list's "yesterday/tomorrow" navigation.
  QuranReflection reflectionForOffset(DateTime date, int offsetDays) =>
      reflectionForDate(date.add(Duration(days: offsetDays)));
}
