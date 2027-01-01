// Reminder Bundling Service
//
// Groups related reminders together to reduce notification spam.

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:takwa/core/notifications/notifications_service.dart';
import 'package:takwa_core/takwa_core.dart';

/// Service for bundling related reminders together.
///
/// When multiple reminders are scheduled close together in time,
/// they are bundled into a single notification to reduce spam.
class ReminderBundlingService {
  /// The duration within which reminders are considered "close together".
  static const Duration bundlingWindow = Duration(minutes: 5);

  /// Map of reminder groups by time window.
  static final Map<String, List<int>> _groups = {};

  /// Pending bundled notifications.
  static final Map<int, List<PendingReminder>> _pendingBundles = {};

  /// Snapshot of the active reminder groups.
  static Map<String, List<int>> get groups => Map.unmodifiable(_groups);

  /// Snapshot of the pending bundled notifications.
  static Map<int, List<PendingReminder>> get pendingBundles =>
      Map.unmodifiable(_pendingBundles);

  /// Generate a stable notification ID for a bundled reminder window.
  static int generateBundleId(String windowKey) =>
      _generateBundleId(windowKey);

  /// Add a reminder to be bundled.
  ///
  /// If other reminders are scheduled within [bundlingWindow],
  /// this reminder will be grouped with them.
  static void addReminder(
    int id,
    String title,
    String body,
    DateTime scheduledTime,
  ) {
    // Group by time window
    final windowKey = _getWindowKey(scheduledTime);

    _groups.putIfAbsent(windowKey, () => []).add(id);

    // Check if we should bundle this with existing reminders
    _checkAndBundle(windowKey, id, title, body, scheduledTime);
  }

  /// Force a reminder to be shown immediately (not bundled).
  static void showImmediate(int id, String title, String body) {
    // Remove from any pending bundle
    _pendingBundles.remove(id);
    _groups.values.forEach((group) => group.remove(id));

    NotificationsService.instance.showNotification(
      id: id,
      title: title,
      body: body,
      category: NotificationCategory.all,
    );
  }

  /// Get the window key for grouping.
  static String _getWindowKey(DateTime time) {
    // Round to nearest 5 minutes
    final minute = (time.minute ~/ 5) * 5;
    return '${time.year}-${time.month}-${time.day} ${time.hour}:${minute.toString().padLeft(2, '0')}';
  }

  /// Check if reminders should be bundled.
  static void _checkAndBundle(
    String windowKey,
    int newId,
    String title,
    String body,
    DateTime scheduledTime,
  ) {
    final group = _groups[windowKey];
    if (group == null || group.length <= 1) return;

    // Multiple reminders in this window - bundle them
    final bundleId = _generateBundleId(windowKey);
    final bundleTitle = group.length > 1 ? '$title +${group.length - 1} more' : title;

    // Store for later display
    _pendingBundles.putIfAbsent(bundleId, () => []);
    _pendingBundles[bundleId]!.add(
      PendingReminder(id: newId, title: title, body: body),
    );

    // Schedule the bundled notification
    NotificationsService.instance.showNotification(
      id: bundleId,
      title: bundleTitle,
      body: body,
      category: NotificationCategory.all,
    );

    debugPrint('Bundled ${group.length} reminders into notification $bundleId');
  }

  /// Generate a unique bundle ID.
  static int _generateBundleId(String windowKey) {
    // Simple hash
    var hash = 0;
    for (var c in windowKey.codeUnits) {
      hash = ((hash << 5) - hash) + c;
    }
    return hash.abs() % 100000 + 10000;
  }

  /// Get pending bundle for a reminder ID.
  static List<PendingReminder>? getPendingBundle(int reminderId) {
    for (final bundle in _pendingBundles.values) {
      if (bundle.any((r) => r.id == reminderId)) {
        return bundle;
      }
    }
    return null;
  }

  /// Clear all pending bundles.
  static void clearAll() {
    _groups.clear();
    _pendingBundles.clear();
    debugPrint('Cleared all reminder bundles');
  }
}

/// A pending reminder waiting to be bundled.
class PendingReminder {
  final int id;
  final String title;
  final String body;

  const PendingReminder({
    required this.id,
    required this.title,
    required this.body,
  });
}
