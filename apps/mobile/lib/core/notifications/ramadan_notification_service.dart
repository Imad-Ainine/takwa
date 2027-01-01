// Ramadan Notification Service
//
// Handles scheduling and management of Ramadan Suhoor and Iftar notifications.
// This service schedules notifications for each day of Ramadan and provides
// methods to cancel them when Ramadan ends.

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:takwa/core/notifications/notifications_service.dart';
import 'package:takwa/l10n/app_localizations.dart';
import 'package:takwa/core/utils/ramadan_info.dart';

/// Service for managing Ramadan notifications (Suhoor and Iftar alerts).
class RamadanNotificationService {
  /// Schedule Suhoor and Iftar notifications for each day of Ramadan.
  ///
  /// [ramadanStart] - The first day of Ramadan (Hijri date converted to Gregorian)
  /// [ramadanEnd] - The last day of Ramadan
  /// [suhoorTime] - The time for Suhoor (pre-dawn meal)
  /// [iftarTime] - The time for Iftar (sunset meal)
  /// [l10n] - Localizations for notification text
  static Future<void> scheduleRamadanNotifications({
    required DateTime ramadanStart,
    required DateTime ramadanEnd,
    required TimeOfDay suhoorTime,
    required TimeOfDay iftarTime,
    required AppLocalizations l10n,
    int daysToSchedule = 30, // Schedule up to 30 days ahead
  }) async {
    // Cancel any existing Ramadan notifications first
    await cancelRamadanNotifications();

    final now = DateTime.now();
    var currentDate = ramadanStart;

    // Schedule notifications for each day, up to daysToSchedule ahead
    int dayCount = 0;
    while (currentDate.isBefore(ramadanEnd) ||
           currentDate.isAtSameMomentAs(ramadanEnd)) {
      // Only schedule if within the daysToSchedule window
      if (dayCount >= daysToSchedule) break;
      
      // Skip days in the past
      if (currentDate.isBefore(now)) {
        currentDate = currentDate.add(const Duration(days: 1));
        dayCount++;
        continue;
      }

      // Schedule Suhoor notification (30 minutes before Suhoor time)
      final suhoorFireTime = DateTime(
        currentDate.year,
        currentDate.month,
        currentDate.day,
        suhoorTime.hour,
        suhoorTime.minute,
      ).subtract(const Duration(minutes: 30));

      if (suhoorFireTime.isAfter(now)) {
        await NotificationsService._scheduleExact(
          id: NotifIds.ramadanSuhoor + dayCount,
          title: '🌙 ${l10n.notifSuhoorTitle}',
          body: l10n.notifSuhoorBody,
          scheduledTime: suhoorFireTime,
          channelId: NotifChannels.ramadan.id,
          sound: 'adhan',
          payload: 'ramadan:suhoor',
        );
      }

      // Schedule Iftar notification (at Iftar time)
      final iftarFireTime = DateTime(
        currentDate.year,
        currentDate.month,
        currentDate.day,
        iftarTime.hour,
        iftarTime.minute,
      );

      if (iftarFireTime.isAfter(now)) {
        await NotificationsService._scheduleExact(
          id: NotifIds.ramadanIftar + dayCount,
          title: '🌅 ${l10n.notifIftarTitle}',
          body: l10n.notifIftarBody,
          scheduledTime: iftarFireTime,
          channelId: NotifChannels.ramadan.id,
          sound: 'adhan',
          payload: 'ramadan:iftar',
        );
      }

      currentDate = currentDate.add(const Duration(days: 1));
      dayCount++;
    }

    debugPrint(
      '🕌 Ramadan notifications scheduled for $dayCount days '
      '(from ${ramadanStart.day}/${ramadanStart.month} to ${currentDate.day}/${currentDate.month})',
    );
  }

  /// Cancel all Ramadan notifications.
  static Future<void> cancelRamadanNotifications() async {
    // Cancel all potential Ramadan notification IDs (up to 31 days)
    for (int i = 0; i < 31; i++) {
      await NotificationsService.cancel(NotifIds.ramadanSuhoor + i);
      await NotificationsService.cancel(NotifIds.ramadanIftar + i);
    }
    debugPrint('🕌 Ramadan notifications cancelled');
  }

  /// Get the next Ramadan notification fire time.
  ///
  /// Returns the time of the next scheduled Ramadan notification,
  /// or null if no Ramadan notifications are scheduled.
  static Future<DateTime?> getNextRamadanNotification() async {
    // This is a simplified check - in production you'd want to
    // query the notification plugin for pending notifications
    final now = DateTime.now();
    
    // Check if today is within Ramadan (approximate - would need
    // proper Hijri calendar integration in production)
    // For now, this is a placeholder that would be implemented
    // with proper Ramadan date tracking
    return null;
  }

  /// Check if we're currently in Ramadan.
  ///
  /// This is a simplified check. In production, use proper Hijri calendar
  /// integration to determine if the current date is in Ramadan.
  static bool isRamadan(DateTime date) {
    // Placeholder implementation
    // In production: Use HijriCalendar to check if month is Ramadan (month 9)
    final hijri = HijriCalendar.fromDate(date);
    return hijri.hMonth == 9; // Ramadan is the 9th month in Hijri calendar
  }
}

/// Extension on NotificationsService to expose private _scheduleExact for
/// Ramadan notifications.
extension RamadanNotificationExtension on NotificationsService {
  static Future<void> _scheduleExact({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    required String channelId,
    String? sound,
    required String payload,
  }) async {
    final l10n = lookupAppLocalizations(const Locale('ar'));
    await _scheduleExact(
      id: id,
      title: title,
      body: body,
      scheduledTime: scheduledTime,
      channelId: channelId,
      sound: sound,
      payload: payload,
      fullScreenIntent: false,
      l10n: l10n,
    );
  }

  // Re-use the existing _scheduleExact from NotificationsService
  // This is a workaround to access the private method for Ramadan notifications
  static Future<void> scheduleExact({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    required String channelId,
    String? sound,
    required String payload,
    bool fullScreenIntent = false,
    AppLocalizations? l10n,
  }) async {
    final localization = l10n ?? lookupAppLocalizations(const Locale('ar'));
    final tzTime = tz.TZDateTime.from(scheduledTime, tz.local);
    if (tzTime.isBefore(tz.TZDateTime.now(tz.local))) return;

    final isSilent = channelId == NotifChannels.prayerSilent.id;
    final isVibrateOnly = channelId == NotifChannels.prayerVibrate.id;
    final shouldPlaySound = !isSilent && !isVibrateOnly && sound != null;

    await _safeZonedSchedule(
      id,
      title,
      body,
      tzTime,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelId,
          importance: sound != null ? Importance.max : Importance.defaultImportance,
          priority: sound != null ? Priority.high : Priority.defaultPriority,
          sound: sound != null
              ? RawResourceAndroidNotificationSound(sound)
              : null,
          playSound: shouldPlaySound,
          enableVibration: true,
          fullScreenIntent: fullScreenIntent,
          category: fullScreenIntent ? AndroidNotificationCategory.alarm : null,
          audioAttributesUsage: fullScreenIntent
              ? AudioAttributesUsage.alarm
              : AudioAttributesUsage.notification,
          visibility: NotificationVisibility.public,
          styleInformation: BigTextStyleInformation(body),
          color: const Color(0xFFC8A96E),
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: shouldPlaySound,
          sound: sound != null ? '$sound.aiff' : null,
          interruptionLevel: InterruptionLevel.timeSensitive,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );
  }
}
