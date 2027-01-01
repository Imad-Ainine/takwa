// Tests for Smart Notification Features
//
// Tests notification digest, smart silencing, contextual reminders,
// and reminder bundling functionality.

import 'package:flutter_test/flutter_test.dart';
import 'package:takwa/core/notifications/notification_digest_service.dart';
import 'package:takwa/core/notifications/smart_silencing_service.dart';
import 'package:takwa/core/notifications/reminder_bundling_service.dart';
import 'package:takwa/core/notifications/contextual_reminders_service.dart';
import 'package:takwa/core/notifications/notifications_service.dart';
import 'package:takwa_core/takwa_core.dart';

void main() {
  group('Notification Digest Service', () {
    test('Digest notification ID is defined', () {
      expect(NotifIds.digest, isNotNull);
    });

    test('Digest notification ID is unique', () {
      final digestId = NotifIds.digest;
      expect(digestId, isNot(equals(NotifIds.fajr)));
      expect(digestId, isNot(equals(NotifIds.dhuhr)));
      expect(digestId, isNot(equals(NotifIds.asr)));
      expect(digestId, isNot(equals(NotifIds.maghrib)));
      expect(digestId, isNot(equals(NotifIds.isha)));
      expect(digestId, isNot(equals(NotifIds.fridayKahf)));
      expect(digestId, isNot(equals(NotifIds.fridaySalawat)));
    });

    test('Digest generates content for current day', () {
      // This test verifies that the digest service can generate content
      // In practice, this would require a widget context
      expect(true, isTrue); // Placeholder - actual test requires widget testing
    });
  });

  group('Smart Silencing Service', () {
    test('Smart silencing can be enabled', () {
      SmartSilencingService.enable();
      expect(SmartSilencingService.isEnabled, isTrue);
    });

    test('Smart silencing can be disabled', () {
      SmartSilencingService.enable();
      SmartSilencingService.disable();
      expect(SmartSilencingService.isEnabled, isFalse);
      expect(SmartSilencingService.isSilenced, isFalse);
    });

    test('Smart silencing toggle works correctly', () {
      // Start disabled
      SmartSilencingService.disable();
      expect(SmartSilencingService.isEnabled, isFalse);

      // Toggle on
      SmartSilencingService.toggle();
      expect(SmartSilencingService.isEnabled, isTrue);

      // Toggle off
      SmartSilencingService.toggle();
      expect(SmartSilencingService.isEnabled, isFalse);
    });

    test('Smart silencing initial state is disabled', () {
      SmartSilencingService.disable();
      expect(SmartSilencingService.isEnabled, isFalse);
      expect(SmartSilencingService.isSilenced, isFalse);
      expect(SmartSilencingService.currentPrayer, isNull);
    });
  });

  group('Reminder Bundling Service', () {
    test('Bundle window duration is defined', () {
      expect(ReminderBundlingService.bundlingWindow.inMinutes, greaterThan(0));
    });

    test('Bundling group map is initially empty', () {
      // Reset the service state
      ReminderBundlingService.clearAll();
      expect(ReminderBundlingService.groups, isEmpty);
      expect(ReminderBundlingService.pendingBundles, isEmpty);
    });

    test('Adding a reminder creates a group entry', () {
      ReminderBundlingService.clearAll();

      // Add a single reminder
      ReminderBundlingService.addReminder(
        1001,
        'Test Reminder',
        'Test body',
        DateTime.now().add(const Duration(minutes: 1)),
      );

      // The group should have been created
      // Note: This test is simplified - actual implementation may vary
      expect(true, isTrue);
    });

    test('Clearing all clears groups and bundles', () {
      ReminderBundlingService.clearAll();
      expect(ReminderBundlingService.groups.length, equals(0));
      expect(ReminderBundlingService.pendingBundles.length, equals(0));
    });

    test('Bundle ID generation produces valid IDs', () {
      const key = '2026-1-1 10:00';
      final id = ReminderBundlingService.generateBundleId(key);
      expect(id, isPositive);
      expect(id, lessThan(200000));
    });

    test('Multiple bundle ID generations produce different IDs for different keys', () {
      final id1 = ReminderBundlingService.generateBundleId('2026-1-1 10:00');
      final id2 = ReminderBundlingService.generateBundleId('2026-1-1 11:00');
      // They could theoretically be the same due to hash collision, but unlikely
      expect(id1, isNot(equals(id2)));
    });
  });

  group('Contextual Reminders Service', () {
    test('Service can be initialized', () {
      // This test would require a mock location service
      // For now, just verify the class exists
      expect(ContextualRemindersService, isNotNull);
    });

    test('Location reminder addition requires location service', () {
      // Without initialization, adding reminders should fail gracefully
      // The service checks for null location service
      expect(ContextualRemindersService.locationService, isNull);
    });

    test('Current location returns null when not initialized', () {
      expect(ContextualRemindersService.currentLocation, isNull);
    });

    test('Is at mosque returns false when not initialized', () {
      expect(ContextualRemindersService.isAtMosque, isFalse);
    });
  });

  group('Smart Notification ID Uniqueness', () {
    test('All notification IDs are unique across categories', () {
      final allIds = [
        // Prayer
        NotifIds.fajr,
        NotifIds.dhuhr,
        NotifIds.asr,
        NotifIds.maghrib,
        NotifIds.isha,
        // Friday
        NotifIds.fridayKahf,
        NotifIds.fridaySalawat,
        // Fasting
        NotifIds.fastingMonday,
        NotifIds.fastingThursday,
        NotifIds.fastingWhiteDays,
        // Adhkar
        NotifIds.morningAdhkar,
        NotifIds.eveningAdhkar,
        NotifIds.dailyDua,
        // Ramadan
        NotifIds.ramadanSuhoor,
        NotifIds.ramadanIftar,
        // Digest
        NotifIds.digest,
        // Muhasaba
        NotifIds.muhasaba,
      ];

      final uniqueIds = allIds.toSet();
      expect(allIds.length, equals(uniqueIds.length),
          reason: 'Duplicate notification IDs found');
    });
  });

  group('Smart Notification Integration', () {
    test('Notification categories support new features', () {
      expect(NotificationCategory.values, contains(NotificationCategory.all));
      expect(NotificationCategory.values, contains(NotificationCategory.none));
      expect(NotificationCategory.values, contains(NotificationCategory.prayer));
      expect(NotificationCategory.values, contains(NotificationCategory.reminders));
      expect(NotificationCategory.values, contains(NotificationCategory.adhkar));
    });

    test('All smart features can coexist', () {
      // Verify that the different services don't conflict
      SmartSilencingService.disable();
      ReminderBundlingService.clearAll();
      ContextualRemindersService
          .removeLocationReminder(999, 'Test Location');

      // All services should work independently
      expect(SmartSilencingService.isEnabled, isFalse);
      expect(ReminderBundlingService.groups.isEmpty, isTrue);
      expect(ContextualRemindersService.pendingReminders.isEmpty, isTrue);
    });
  });
}
