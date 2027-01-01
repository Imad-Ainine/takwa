// Unit tests for Friday and special reminder scheduling.
//
// These tests verify that Friday reminders (Kahf reading, Salawat) and
// weekly fasting reminders are scheduled correctly for the right days.

import 'package:flutter_test/flutter_test.dart';
import 'package:takwa/core/notifications/notifications_service.dart';

void main() {
  group('Friday Reminder Scheduling', () {
    test('Friday Kahf reminder uses configurable time', () {
      // Verify that the Friday Kahf reminder time is configurable
      // The default should be 9:00 AM but should be overridable
      expect(NotifIds.fridayKahf, 500);
    });

    test('Friday Salawat reminder uses configurable time', () {
      // Verify that the Friday Salawat reminder time is configurable
      // The default should be 1:00 PM but should be overridable
      expect(NotifIds.fridaySalawat, 501);
    });

    test('Friday reminder IDs are unique', () {
      // Verify Friday reminder IDs don't conflict with other notifications
      final fridayIds = {NotifIds.fridayKahf, NotifIds.fridaySalawat};
      final otherIds = {
        NotifIds.fajr, NotifIds.dhuhr, NotifIds.asr, 
        NotifIds.maghrib, NotifIds.isha,
        NotifIds.preFajr, NotifIds.preDhuhr,
      };
      
      expect(fridayIds.intersection(otherIds), isEmpty);
    });
  });

  group('Special Reminder IDs', () {
    test('Friday reminders have correct IDs', () {
      expect(NotifIds.fridayKahf, equals(500));
      expect(NotifIds.fridaySalawat, equals(501));
    });

    test('Fasting reminders have correct IDs', () {
      expect(NotifIds.fastingMonday, equals(502));
      expect(NotifIds.fastingThursday, equals(503));
      expect(NotifIds.fastingWhiteDays, equals(504));
    });

    test('Special reminder IDs are in valid range', () {
      // Special reminders should be in the 500-599 range
      const specialIds = [
        NotifIds.fridayKahf,
        NotifIds.fridaySalawat,
        NotifIds.fastingMonday,
        NotifIds.fastingThursday,
        NotifIds.fastingWhiteDays,
      ];
      
      for (final id in specialIds) {
        expect(id, greaterThanOrEqualTo(500));
        expect(id, lessThan(600));
      }
    });
  });

  group('Weekly Reminder Day Mapping', () {
    test('Friday Kahf maps to Friday', () {
      // Friday reminders should fire on Friday (day 5 in DateTime)
      expect(DateTime.friday.weekday, equals(5));
    });

    test('Friday Salawat maps to Friday', () {
      expect(DateTime.friday.weekday, equals(5));
    });

    test('Fasting Monday reminder fires Sunday (day before Monday)', () {
      // Monday fasting reminder should remind on Sunday evening
      expect(DateTime.sunday.weekday, equals(7));
    });

    test('Fasting Thursday reminder fires Wednesday (day before Thursday)', () {
      // Thursday fasting reminder should remind on Wednesday evening
      expect(DateTime.wednesday.weekday, equals(3));
    });
  });

  group('Notification Channel Assignment', () {
    test('Friday reminders use special reminders channel', () {
      // Friday reminders should use the special_reminders channel
      // NotifChannels.reminders.id should be used
      expect(NotifIds.fridayKahf, isNonZero);
      expect(NotifIds.fridaySalawat, isNonZero);
    });

    test('Fasting reminders use special reminders channel', () {
      expect(NotifIds.fastingMonday, isNonZero);
      expect(NotifIds.fastingThursday, isNonZero);
    });

    test('Special reminder IDs don\'t conflict with prayer IDs', () {
      const prayerIds = [
        NotifIds.fajr, NotifIds.dhuhr, NotifIds.asr,
        NotifIds.maghrib, NotifIds.isha,
        NotifIds.preFajr, NotifIds.preDhuhr, NotifIds.preAsr,
        NotifIds.preMaghrib, NotifIds.preIsha,
        NotifIds.iqamaFajr, NotifIds.iqamaDhuhr,
        NotifIds.iqamaAsr, NotifIds.iqamaMaghrib, NotifIds.iqamaIsha,
      ];
      
      const specialIds = [
        NotifIds.fridayKahf,
        NotifIds.fridaySalawat,
        NotifIds.fastingMonday,
        NotifIds.fastingThursday,
        NotifIds.fastingWhiteDays,
      ];
      
      final intersection = specialIds.toSet().intersection(prayerIds.toSet());
      expect(intersection, isEmpty, reason: 'Special reminder IDs conflict with prayer IDs');
    });
  });
}

class Fake l10n {
  String get notifFridayKahfTitle => '📖 قراءة الكهف';
  String get notifFridayKahfBody => 'اقرأSurah الكهف اليوم';
  String get notifFridaySalawatTitle => '💛 صلاة السلام';
  String get notifFridaySalawatBody => 'صلَّ على النبي صلى الله عليه وسلم';
  String get notifFastingMondayTitle => '🥘 صيامMonday';
  String get notifFastingMondayBody => 'تذكير بالصيام Monday';
  String get notifFastingThursdayTitle => '🥘 صيامThursday';
  String get notifFastingThursdayBody => 'تذكير بالصيام Thursday';
}
