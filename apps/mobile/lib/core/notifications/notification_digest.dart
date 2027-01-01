// Notification Digest Service
//
// Provides daily summary of upcoming reminders.

import 'package:flutter/material.dart';
import 'package:takwa/l10n/app_localizations.dart';
import 'package:takwa/core/notifications/notifications_service.dart';
import 'package:takwa/core/notifications/prayer_times_provider.dart';
import 'package:takwa_core/takwa_core.dart';

/// Service for generating daily notification digests.
///
/// Creates a consolidated summary of all reminders for the day.
class NotificationDigestService {
  /// Creates a new digest notification with summary of upcoming reminders.
  static Future<void> showDigest(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    DateTime? prayerTimes;
    try {
      prayerTimes = await context.read(prayerTimesProvider.future);
    } catch (e) {
      // Use cached data if available
      debugPrint('Failed to get prayer times for digest: $e');
    }

    if (prayerTimes == null) {
      // Show basic digest without prayer times
      await _showBasicDigest(context, l10n);
      return;
    }

    // Build digest content
    final buffer = StringBuffer();
    buffer.writeln(l10n.notificationDigestTitle);
    buffer.writeln('─' * 25);
    buffer.writeln('');

    // Prayer times for today
    buffer.writeln(l10n.notificationDigestPrayerTimes);
    buffer.writeln('');

    // List prayers
    final prayers = [
      if (prayerTimes.fajr != null) '  ${l10n.notificationDigestFajr}',
      if (prayerTimes.dhuhr != null) '  ${l10n.notificationDigestDhuhr}',
      if (prayerTimes.asr != null) '  ${l10n.notificationDigestAsr}',
      if (prayerTimes.maghrib != null) '  ${l10n.notificationDigestMaghrib}',
      if (prayerTimes.isha != null) '  ${l10n.notificationDigestIsha}',
    ];

    buffer.writeln(prayers.join('\n'));
    buffer.writeln('');

    // Special reminders for today
    final now = DateTime.now();
    final weekday = now.weekday;

    buffer.writeln(l10n.notificationDigestSpecialReminders);
    buffer.writeln('');

    // Friday reminders
    if (weekday == DateTime.friday) {
      buffer.writeln('  • ${l10n.notificationDigestFridayKahf}');
      buffer.writeln('  • ${l10n.notificationDigestFridaySalawat}');
    }

    // Fasting reminders
    if (weekday == DateTime.monday) {
      buffer.writeln('  • ${l10n.notificationDigestMondayFasting}');
    }
    if (weekday == DateTime.thursday) {
      buffer.writeln('  • ${l10n.notificationDigestThursdayFasting}');
    }

    // White days (13th, 14th, 15th)
    final day = now.day;
    if (day == 13 || day == 14 || day == 15) {
      buffer.writeln('  • ${l10n.notificationDigestWhiteDays}');
    }

    // Adhkar reminders
    buffer.writeln('');
    buffer.writeln(l10n.notificationDigestAdhkar);
    buffer.writeln('');

    final hour = now.hour;
    if (hour >= 5 && hour < 12) {
      buffer.writeln('  • ${l10n.notificationDigestMorningAdhkar}');
    } else {
      buffer.writeln('  • ${l10n.notificationDigestEveningAdhkar}');
    }

    // Send digest notification
    final message = buffer.toString();
    await NotificationsService.instance.showNotification(
      id: NotifIds.digest,
      title: l10n.notificationDigestTitle,
      body: message,
      category: NotificationCategory.reminders,
    );
  }

  static Future<void> _showBasicDigest(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final buffer = StringBuffer();
    buffer.writeln(l10n.notificationDigestTitle);
    buffer.writeln('─' * 25);
    buffer.writeln('');

    buffer.writeln(l10n.notificationDigestNoPrayerData);
    buffer.writeln('');

    buffer.writeln(l10n.notificationDigestSpecialReminders);
    buffer.writeln('');

    final now = DateTime.now();
    if (now.weekday == DateTime.friday) {
      buffer.writeln('  • ${l10n.notificationDigestFridayKahf}');
      buffer.writeln('  • ${l10n.notificationDigestFridaySalawat}');
    }

    buffer.writeln('');
    buffer.writeln(l10n.notificationDigestAdhkar);
    buffer.writeln('  • ${l10n.notificationDigestMorningAdhkar}');

    await NotificationsService.instance.showNotification(
      id: NotifIds.digest,
      title: l10n.notificationDigestTitle,
      body: buffer.toString(),
      category: NotificationCategory.reminders,
    );
  }
}
