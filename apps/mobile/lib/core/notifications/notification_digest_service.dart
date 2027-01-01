// Notification Digest Service
//
// Provides daily summary of upcoming reminders.

import 'package:flutter/material.dart';
import 'package:takwa/l10n/app_localizations.dart';
import 'package:takwa/core/notifications/notifications_service.dart';
import 'package:takwa/core/notifications/prayer_times_provider.dart';
import 'package:takwa_core/takwa_core.dart';

/// Service for generating daily notification digests.
class NotificationDigestService {
  /// Creates a digest notification with summary of upcoming reminders.
  static Future<void> showDigest(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;

    DateTime? prayerTimes;
    try {
      prayerTimes = await context.read(prayerTimesProvider.future);
    } catch (e) {
      debugPrint('Failed to get prayer times for digest: $e');
    }

    final buffer = StringBuffer();
    buffer.writeln(l10n.notificationDigestTitle);
    buffer.writeln('-' * 20);
    buffer.writeln('');

    // Prayer times
    if (prayerTimes != null) {
      buffer.writeln(l10n.notificationDigestPrayerTimes);
      buffer.writeln('');
      if (prayerTimes.fajr != null)
        buffer.writeln('  • ${l10n.notificationDigestFajr}');
      if (prayerTimes.dhuhr != null)
        buffer.writeln('  • ${l10n.notificationDigestDhuhr}');
      if (prayerTimes.asr != null)
        buffer.writeln('  • ${l10n.notificationDigestAsr}');
      if (prayerTimes.maghrib != null)
        buffer.writeln('  • ${l10n.notificationDigestMaghrib}');
      if (prayerTimes.isha != null)
        buffer.writeln('  • ${l10n.notificationDigestIsha}');
      buffer.writeln('');
    } else {
      buffer.writeln(l10n.notificationDigestNoPrayerData);
      buffer.writeln('');
    }

    // Special reminders
    buffer.writeln(l10n.notificationDigestSpecialReminders);
    buffer.writeln('');

    final now = DateTime.now();
    final weekday = now.weekday;

    if (weekday == DateTime.friday) {
      buffer.writeln('  • ${l10n.notificationDigestFridayKahf}');
      buffer.writeln('  • ${l10n.notificationDigestFridaySalawat}');
    }

    if (weekday == DateTime.monday) {
      buffer.writeln('  • ${l10n.notificationDigestMondayFasting}');
    }

    if (weekday == DateTime.thursday) {
      buffer.writeln('  • ${l10n.notificationDigestThursdayFasting}');
    }

    if (now.day == 13 || now.day == 14 || now.day == 15) {
      buffer.writeln('  • ${l10n.notificationDigestWhiteDays}');
    }

    buffer.writeln('');
    buffer.writeln(l10n.notificationDigestAdhkar);
    buffer.writeln('');

    final hour = now.hour;
    if (hour >= 5 && hour < 12) {
      buffer.writeln('  • ${l10n.notificationDigestMorningAdhkar}');
    } else {
      buffer.writeln('  • ${l10n.notificationDigestEveningAdhkar}');
    }

    await NotificationsService.instance.showNotification(
      id: NotifIds.digest,
      title: l10n.notificationDigestTitle,
      body: buffer.toString(),
      category: NotificationCategory.reminders,
    );
  }
}
