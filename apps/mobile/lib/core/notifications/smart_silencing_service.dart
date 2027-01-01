// Smart Silencing Service
//
// Auto-silences notifications during prayer times.

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:takwa/core/notifications/prayer_times_provider.dart';
import 'package:takwa_core/takwa_core.dart';

/// Service for auto-silencing notifications during prayer times.
class SmartSilencingService {
  /// Whether smart silencing is currently active.
  static bool get isSilenced => _isSilenced;
  static bool _isSilenced = false;

  /// Whether smart silencing is enabled.
  static bool get isEnabled => _enabled;

  /// The current prayer being waited for.
  static PrayerType? get currentPrayer => _currentPrayer;
  static PrayerType? _currentPrayer;

  /// Timer for checking prayer times.
  static Timer? _checkTimer;

  /// Whether smart silencing is enabled.
  static bool _enabled = false;

  /// Enable smart silencing.
  static void enable() {
    _enabled = true;
    debugPrint('Smart silencing enabled');
  }

  /// Disable smart silencing.
  static void disable() {
    _enabled = false;
    _isSilenced = false;
    _currentPrayer = null;
    debugPrint('Smart silencing disabled');
  }

  /// Toggle smart silencing.
  static void toggle() {
    if (_enabled) {
      disable();
    } else {
      enable();
    }
  }

  /// Start monitoring prayer times for auto-silencing.
  static void startMonitoring(BuildContext context) {
    if (!_enabled) return;

    _checkTimer?.cancel();
    _checkTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      _checkPrayerTime(context);
    });

    // Initial check
    _checkPrayerTime(context);
    debugPrint('Smart silencing monitoring started');
  }

  /// Stop monitoring prayer times.
  static void stopMonitoring() {
    _checkTimer?.cancel();
    _checkTimer = null;
    debugPrint('Smart silencing monitoring stopped');
  }

  /// Check if we're within a prayer time window.
  static void _checkPrayerTime(BuildContext context) {
    if (!_enabled) return;

    final now = DateTime.now();

    // Access prayer times through the provider
    // Note: This requires a Riverpod ProviderScope ancestor
    final prayerTimes = context.read(prayerTimesProvider);
    if (prayerTimes == null) return;

    _checkPrayer(context, PrayerType.fajr, prayerTimes.fajr, now);
    _checkPrayer(context, PrayerType.dhuhr, prayerTimes.dhuhr, now);
    _checkPrayer(context, PrayerType.asr, prayerTimes.asr, now);
    _checkPrayer(context, PrayerType.maghrib, prayerTimes.maghrib, now);
    _checkPrayer(context, PrayerType.isha, prayerTimes.isha, now);
  }

  static void _checkPrayer(
    BuildContext context,
    PrayerType prayer,
    DateTime? prayerTime,
    DateTime now,
  ) {
    if (prayerTime == null) return;

    // Window: 10 minutes before to 5 minutes after
    final windowStart = prayerTime.subtract(const Duration(minutes: 10));
    final windowEnd = prayerTime.add(const Duration(minutes: 5));

    if (now.isAfter(windowStart) && now.isBefore(windowEnd)) {
      if (!_isSilenced) {
        _isSilenced = true;
        _currentPrayer = prayer;
        debugPrint('Smart silencing activated for ${prayer.name}');
        _showSilencingNotification(context, prayer);
      }
    } else if (_isSilenced && _currentPrayer == prayer) {
      _isSilenced = false;
      _currentPrayer = null;
      debugPrint('Smart silencing deactivated for ${prayer.name}');
      _showSilencingEndedNotification(context);
    }
  }

  static void _showSilencingNotification(BuildContext context, PrayerType prayer) {
    debugPrint('Notifications silenced during ${prayer.name} prayer');
  }

  static void _showSilencingEndedNotification(BuildContext context) {
    debugPrint('Notifications re-enabled after prayer');
  }
}
