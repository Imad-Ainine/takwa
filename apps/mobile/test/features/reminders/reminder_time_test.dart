// Coverage for the stored-time encoding of custom reminders: legacy
// daily rows are plain "HH:mm", weekly rows append "|weekday". The
// scheduler, the list UI, and sync all pass the raw text around, so
// this parse/format round-trip is the whole contract — and parse must
// never throw on malformed stored data.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:takwa/features/reminders/domain/reminder_time.dart';
import 'package:takwa/l10n/app_localizations.dart';

void main() {
  group('ReminderTime.parse', () {
    test('legacy daily "HH:mm" has no weekday', () {
      final t = ReminderTime.parse('08:30');
      expect(t.hour, 8);
      expect(t.minute, 30);
      expect(t.weekday, isNull);
    });

    test('weekly "HH:mm|d" parses the weekday', () {
      final t = ReminderTime.parse('18:05|5');
      expect(t.hour, 18);
      expect(t.minute, 5);
      expect(t.weekday, DateTime.friday);
    });

    test('invalid weekday suffix falls back to daily', () {
      for (final stored in ['08:30|0', '08:30|8', '08:30|x', '08:30|']) {
        final t = ReminderTime.parse(stored);
        expect(t.weekday, isNull, reason: stored);
        expect(t.hour, 8, reason: stored);
        expect(t.minute, 30, reason: stored);
      }
    });

    test('malformed input never throws and clamps into range', () {
      for (final stored in ['', '8', 'aa:bb', '25:99', '::']) {
        final t = ReminderTime.parse(stored);
        expect(t.hour, inInclusiveRange(0, 23), reason: '"$stored"');
        expect(t.minute, inInclusiveRange(0, 59), reason: '"$stored"');
      }
      expect(ReminderTime.parse('25:99').hour, 23);
      expect(ReminderTime.parse('25:99').minute, 59);
    });
  });

  group('ReminderTime.format', () {
    test('daily formats as zero-padded HH:mm', () {
      expect(
        const ReminderTime(hour: 8, minute: 5).format(),
        '08:05',
      );
    });

    test('weekly appends the weekday suffix', () {
      expect(
        const ReminderTime(hour: 8, minute: 5, weekday: 5).format(),
        '08:05|5',
      );
    });

    test('parse(format(x)) round-trips', () {
      for (final original in const [
        ReminderTime(hour: 0, minute: 0),
        ReminderTime(hour: 23, minute: 59),
        ReminderTime(hour: 12, minute: 30, weekday: DateTime.monday),
        ReminderTime(hour: 12, minute: 30, weekday: DateTime.sunday),
      ]) {
        expect(ReminderTime.parse(original.format()), original);
      }
    });
  });

  group('reminderWeekdayName', () {
    test('maps every Dart weekday to its localized name', () {
      final en = lookupAppLocalizations(const Locale('en'));
      expect(reminderWeekdayName(en, DateTime.monday), 'Monday');
      expect(reminderWeekdayName(en, DateTime.friday), 'Friday');
      expect(reminderWeekdayName(en, DateTime.sunday), 'Sunday');
      // Out of range falls back to Sunday rather than throwing.
      expect(reminderWeekdayName(en, 99), 'Sunday');
    });
  });
}
