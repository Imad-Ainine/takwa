// Scheduled Silence Service
//
// Auto-silence the phone during prayer times and other scheduled periods.

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sound_mode/sound_mode.dart';
import 'package:sound_mode/utils/ringer_mode_statuses.dart';

/// Service for automatically silencing the phone during scheduled periods.
///
/// This service can automatically switch the phone to silent or vibrate mode
/// during prayer times, and restore the previous mode afterwards.
class ScheduledSilenceService {
  /// Whether the service is enabled.
  static bool _enabled = false;

  /// Whether to use vibrate mode instead of silent during prayers.
  static bool _useVibrate = false;

  /// How long to stay silent after prayer starts (in minutes).
  static int _silentDurationMinutes = 20;

  /// Timer for checking prayer times.
  static Timer? _checkTimer;

  /// The current sound mode before prayer (to restore later).
  static RingerModeStatus? _previousMode;

  /// Whether the service is enabled.
  static bool get enabled => _enabled;

  /// Whether vibrate mode is used during prayers.
  static bool get useVibrate => _useVibrate;

  /// How long to stay silent after prayer starts (in minutes).
  static int get silentDurationMinutes => _silentDurationMinutes;

  /// Whether we're currently in a scheduled silence period.
  static bool get isSilenced => _isSilenced;
  static bool _isSilenced = false;

  /// The prayer currently being silenced for.
  static String? get currentPrayer => _currentPrayer;
  static String? _currentPrayer;

  /// Initialize the scheduled silence service.
  static void initialize() {
    debugPrint('Scheduled Silence Service initialized');
    _loadSettings();
  }

  /// Load settings from shared preferences.
  static void _loadSettings() {
    // Settings would be loaded from preferences
    // For now, use defaults
    _enabled = false;
    _useVibrate = false;
    _silentDurationMinutes = 20;
  }

  /// Enable or disable the scheduled silence service.
  static Future<void> setEnabled(bool enabled) async {
    _enabled = enabled;
    
    if (enabled) {
      _checkTimer?.cancel();
      _checkTimer = Timer.periodic(const Duration(minutes: 1), (_) {
        unawaited(_checkPrayerTime());
      });
      unawaited(_checkPrayerTime()); // Initial check
      debugPrint('Scheduled silence enabled');
    } else {
      _checkTimer?.cancel();
      _checkTimer = null;
      _restorePreviousMode();
      debugPrint('Scheduled silence disabled');
    }
  }

  /// Set whether to use vibrate mode during prayers.
  static Future<void> setUseVibrate(bool useVibrate) async {
    _useVibrate = useVibrate;
    debugPrint('Scheduled silence vibrate mode: $useVibrate');
  }

  /// Set how long to stay silent after prayer starts.
  static Future<void> setSilentDuration(int minutes) async {
    _silentDurationMinutes = minutes;
    debugPrint('Scheduled silence duration: $minutes minutes');
  }

  /// Check if we're within a prayer time window.
  static Future<void> _checkPrayerTime() async {
    if (!_enabled) return;

    final now = DateTime.now();

    // Get prayer times (this would come from a provider)
    final prayerTimes = await _getPrayerTimes();
    if (prayerTimes == null) return;

    // Check each prayer
    await _checkPrayerWindow('Fajr', prayerTimes.fajr, now);
    await _checkPrayerWindow('Dhuhr', prayerTimes.dhuhr, now);
    await _checkPrayerWindow('Asr', prayerTimes.asr, now);
    await _checkPrayerWindow('Maghrib', prayerTimes.maghrib, now);
    await _checkPrayerWindow('Isha', prayerTimes.isha, now);
  }

  /// Check a specific prayer time window.
  static Future<void> _checkPrayerWindow(
    String prayerName,
    DateTime? prayerTime,
    DateTime now,
  ) async {
    if (prayerTime == null) return;

    // Window: 5 minutes before to silentDuration after
    final windowStart = prayerTime.subtract(const Duration(minutes: 5));
    final windowEnd = prayerTime.add(
      Duration(minutes: _silentDurationMinutes),
    );

    if (now.isAfter(windowStart) && now.isBefore(windowEnd)) {
      // Within prayer window
      if (!_isSilenced) {
        await _enterSilenceMode(prayerName);
      }
    } else if (_isSilenced && _currentPrayer == prayerName) {
      // Outside prayer window
      await _exitSilenceMode();
    }
  }

  /// Enter silence mode for a prayer.
  static Future<void> _enterSilenceMode(String prayerName) async {
    try {
      _previousMode = await SoundMode.ringerModeStatus;
      _isSilenced = true;
      _currentPrayer = prayerName;

      final targetMode = _useVibrate
          ? RingerModeStatus.vibrate
          : RingerModeStatus.silent;

      await SoundMode.setSoundMode(targetMode);
      debugPrint('Entered silence mode for $prayerName prayer');
    } catch (e) {
      debugPrint('Failed to enter silence mode: $e');
    }
  }

  /// Exit silence mode and restore previous mode.
  static Future<void> _exitSilenceMode() async {
    if (!_isSilenced) return;

    try {
      _isSilenced = false;
      final prayer = _currentPrayer;
      _currentPrayer = null;

      await _restorePreviousMode();
      debugPrint('Exited silence mode for $prayer prayer');
    } catch (e) {
      debugPrint('Failed to exit silence mode: $e');
    }
  }

  /// Restore the previous sound mode.
  static Future<void> _restorePreviousMode() async {
    if (_previousMode == null) return;

    try {
      await SoundMode.setSoundMode(_previousMode!);
      _previousMode = null;
      debugPrint('Restored previous sound mode');
    } catch (e) {
      debugPrint('Failed to restore previous mode: $e');
    }
  }

  /// Get prayer times (placeholder - would use actual provider).
  static Future<PrayerTimes?> _getPrayerTimes() async {
    // This would actually get prayer times from the provider
    // For now, return null as placeholder
    return null;
  }

  /// Manually trigger silence for a prayer.
  static Future<void> silenceForPrayer(String prayerName) async {
    await _enterSilenceMode(prayerName);
  }

  /// Manually exit silence mode.
  static Future<void> exitSilenceMode() async {
    await _exitSilenceMode();
  }
}

/// Prayer times data structure (placeholder).
class PrayerTimes {
  final DateTime? fajr;
  final DateTime? dhuhr;
  final DateTime? asr;
  final DateTime? maghrib;
  final DateTime? isha;

  PrayerTimes({
    this.fajr,
    this.dhuhr,
    this.asr,
    this.maghrib,
    this.isha,
  });
}
