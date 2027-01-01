import 'package:takwa/l10n/app_localizations.dart';

/// A custom reminder's firing time: a time-of-day plus an optional
/// weekly recurrence.
///
/// The reminders table has a single `time` text column (no room for a
/// recurrence column without a Drift schema change), so the stored form
/// encodes both:
///
/// - daily: `"HH:mm"` (24h, zero-padded) — the only form that existed
///   before weekly recurrence, still what every legacy row holds;
/// - weekly: `"HH:mm|d"` where `d` is a Dart weekday (Mon=1 … Sun=7).
///
/// This is the one place that knows the encoding; the DAO, the sync
/// layer, and Supabase all treat `time` as opaque text that happens to
/// round-trip through here. [parse] never throws — malformed input
/// degrades to a daily midnight-ish value rather than crashing the
/// list UI or the scheduler.
class ReminderTime {
  final int hour;
  final int minute;

  /// Dart weekday (Mon=1 … Sun=7) for a weekly reminder, or null for
  /// an every-day reminder.
  final int? weekday;

  const ReminderTime({
    required this.hour,
    required this.minute,
    this.weekday,
  });

  factory ReminderTime.parse(String stored) {
    final parts = stored.split('|');
    final hm = parts.first.split(':');
    final hour = (int.tryParse(hm.first) ?? 0).clamp(0, 23);
    final minute =
        (hm.length > 1 ? int.tryParse(hm[1]) ?? 0 : 0).clamp(0, 59);

    int? weekday;
    if (parts.length > 1) {
      final w = int.tryParse(parts[1]) ?? 0;
      if (w >= DateTime.monday && w <= DateTime.sunday) {
        weekday = w;
      }
    }

    return ReminderTime(hour: hour, minute: minute, weekday: weekday);
  }

  /// The canonical stored form (see the class doc).
  String format() {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return weekday == null ? '$h:$m' : '$h:$m|$weekday';
  }

  @override
  bool operator ==(Object other) =>
      other is ReminderTime &&
      other.hour == hour &&
      other.minute == minute &&
      other.weekday == weekday;

  @override
  int get hashCode => Object.hash(hour, minute, weekday);
}

/// Localized full weekday name for a Dart weekday (Mon=1 … Sun=7);
/// out-of-range values fall back to Sunday, matching [ReminderTime]'s
/// defensive posture.
String reminderWeekdayName(AppLocalizations l10n, int weekday) =>
    switch (weekday) {
      DateTime.monday => l10n.weekdayFullMonday,
      DateTime.tuesday => l10n.weekdayFullTuesday,
      DateTime.wednesday => l10n.weekdayFullWednesday,
      DateTime.thursday => l10n.weekdayFullThursday,
      DateTime.friday => l10n.weekdayFullFriday,
      DateTime.saturday => l10n.weekdayFullSaturday,
      _ => l10n.weekdayFullSunday,
    };
