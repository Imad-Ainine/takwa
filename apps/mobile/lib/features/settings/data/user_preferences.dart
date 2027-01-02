import 'dart:convert';
import 'package:flutter/material.dart';

class UserPreferences {
  final String madhab;
  final String calcMethod;
  final String language;

  final bool prayerReminder;
  final bool preAdhanNotif;
  final bool iqamaNotif;

  final bool wakeUpBeforeFajr;
  final TimeOfDay wakeUpTime;

  final bool morningAdhkarReminder;
  final bool eveningAdhkarReminder;

  final bool adhkarNotifEnabled;
  final TimeOfDay morningAdhkarTime;
  final TimeOfDay eveningAdhkarTime;
  final TimeOfDay sleepAdhkarTime;
  final bool sleepAdhkarReminder;

  /// After Fajr / after Asr rather than at a fixed clock time. `Fajr` and
  /// `Asr` drift through the year, so these two reminders are scheduled from
  /// the calculated prayer times themselves — see
  /// `AdhkarNotificationService.rescheduleAll`.
  final bool afterFajrAdhkar;
  final bool afterAsrAdhkar;
  final int adhkarAfterPrayerMinutes;

  final bool muhasabaReminder;
  final TimeOfDay muhasabaTime;

  final bool dailyDuasOn;
  final TimeOfDay duaReminderTime;
  final bool specialRemindersOn;
  final bool fastingRemindersOn;

  // Friday reminder times
  final TimeOfDay fridayKahfReminderTime;
  final TimeOfDay fridaySalawatReminderTime;

  final bool ramadanMode;
  final String themeMode; // "system", "light", "dark"
  final String adhanSound;

  /// Per-prayer adhan sound overrides (prayer key -> asset filename).
  /// Prayers absent here use [adhanSound]. Persisted as a JSON string
  /// under 'adhan_sounds_by_prayer' (the settings store is
  /// stringly-typed).
  final Map<String, String> prayerAdhanSounds;

  // ── Overlay / in-screen settings ──
  final bool overlayEnabled;
  // `adhanSoundEnabled` was removed here too (see the note below on
  // `adhanInSilentEnabled`/`notifsInSilentEnabled`): the background isolate
  // used to gate its adhan sound notification on this separate flag
  // instead of `adhanMode`, so a user setting `adhanMode` to silent/vibrate
  // could still get a sound notification from it — a real bug, not just a
  // naming overlap (fixed by making the background isolate check
  // `adhanMode == 'sound'` directly). Once that consumer was gone, this
  // field had no reachable UI control and nothing left reading it. See
  // docs/specs/settings-notifications-improvements.md R1.
  final bool adhanScreenEnabled;
  final int popupIntervalMins;
  final double adhanVolumeLevel;

  /// 'sound' | 'vibrate' | 'silent'
  final String adhanMode;

  final bool silentModeEnabled;
  final int silentDurationMins;
  final String silentModeAlertStyle;
  final bool silentVibrationEnabled;
  final String silentAdhanPrayers;
  final String silentNotifPrayers;

  final bool autoSilentAfterAdhan;

  // ── Smart Notification Features ──
  final bool digestEnabled;
  final TimeOfDay digestTime;
  final bool smartSilencingEnabled;
  final bool contextualRemindersEnabled;
  final bool reminderBundlingEnabled;
  final int bundleWindowMinutes;

  // `adhanInSilentEnabled`/`notifsInSilentEnabled` (blanket "allow during
  // silent mode" bools) were removed here — they had no reachable UI
  // control and nothing read them; `silentAdhanPrayers`/
  // `silentNotifPrayers` (the per-prayer allow-lists below) are the only
  // storage for that decision now. See
  // docs/specs/settings-notifications-improvements.md R3/R5.
  final bool flipToSilenceEnabled;
  final bool wakeScreenEnabled;
  final bool vibrateWithAdhan;
  final bool adhanAlarmEnabled;
  final bool ongoingNotifEnabled;

  // ── Calculation adjustments ──
  final String highLatitudeRule;
  final int fajrOffset;
  final int sunriseOffset;
  final int dhuhrOffset;
  final int asrOffset;
  final int maghribOffset;
  final int ishaOffset;

  const UserPreferences({
    this.madhab = 'shafi',
    this.calcMethod = 'MWL',
    this.language = 'ar',
    this.prayerReminder = true,
    this.preAdhanNotif = true,
    this.iqamaNotif = true,
    this.wakeUpBeforeFajr = false,
    this.wakeUpTime = const TimeOfDay(hour: 4, minute: 30),
    this.morningAdhkarReminder = true,
    this.eveningAdhkarReminder = true,
    this.adhkarNotifEnabled = true,
    this.morningAdhkarTime = const TimeOfDay(hour: 6, minute: 30),
    this.eveningAdhkarTime = const TimeOfDay(hour: 17, minute: 0),
    this.sleepAdhkarTime = const TimeOfDay(hour: 22, minute: 0),
    this.sleepAdhkarReminder = true,
    this.afterFajrAdhkar = true,
    this.afterAsrAdhkar = true,
    this.adhkarAfterPrayerMinutes = 15,
    this.muhasabaReminder = true,
    this.muhasabaTime = const TimeOfDay(hour: 21, minute: 0),
    this.dailyDuasOn = true,
    this.duaReminderTime = const TimeOfDay(hour: 12, minute: 0),
    this.specialRemindersOn = true,
    this.fastingRemindersOn = true,
    this.fridayKahfReminderTime =
        const TimeOfDay(hour: 9, minute: 0),
    this.fridaySalawatReminderTime =
        const TimeOfDay(hour: 13, minute: 0),
    this.ramadanMode = false,
    this.themeMode = 'system',
    this.adhanSound = 'Adhan-Makkah.mp3',
    this.prayerAdhanSounds = const {},
    this.overlayEnabled = true,
    this.adhanScreenEnabled = true,
    this.popupIntervalMins = 24,
    this.adhanMode = 'sound',
    this.adhanVolumeLevel = 1.0,
    this.silentModeEnabled = false,
    this.silentDurationMins = 20,
    this.silentModeAlertStyle = 'vibrate',
    this.silentVibrationEnabled = true,
    this.silentAdhanPrayers = 'fajr,dhuhr,asr,maghrib,isha,jumuah',
    this.silentNotifPrayers = 'fajr,sunrise,dhuhr,asr,maghrib,isha,jumuah',
    this.autoSilentAfterAdhan = false,
    this.flipToSilenceEnabled = true,
    this.wakeScreenEnabled = true,
    this.vibrateWithAdhan = true,
    this.adhanAlarmEnabled = true,
    this.ongoingNotifEnabled = true,
    this.highLatitudeRule = 'middle_of_the_night',
    this.fajrOffset = 0,
    this.sunriseOffset = 0,
    this.dhuhrOffset = 0,
    this.asrOffset = 0,
    this.maghribOffset = 0,
    this.ishaOffset = 0,
    // Smart notification features defaults
    this.digestEnabled = false,
    this.digestTime = const TimeOfDay(hour: 8, minute: 0),
    this.smartSilencingEnabled = false,
    this.contextualRemindersEnabled = false,
    this.reminderBundlingEnabled = true,
    this.bundleWindowMinutes = 10,
  });

  /// The adhan sound to play for [prayer] — a prayer name in any case or
  /// language the overlay passes ('Fajr', 'فجر', ...) — falling back to
  /// the global [adhanSound] when no per-prayer override is set.
  String soundForPrayer(String? prayer) {
    final key = _prayerSoundKey(prayer);
    if (key != null) {
      final override = prayerAdhanSounds[key];
      if (override != null && override.isNotEmpty) return override;
    }
    return adhanSound;
  }

  /// Normalizes a prayer label to its storage key, or null when it does
  /// not name one of the five daily prayers. Jumu'ah reuses Dhuhr's slot.
  static String? _prayerSoundKey(String? prayer) {
    if (prayer == null) return null;
    final p = prayer.toLowerCase();
    if (p.contains('fajr') || p.contains('فجر')) return 'fajr';
    if (p.contains('dhuhr') ||
        p.contains('ظهر') ||
        p.contains('jumu') ||
        p.contains('جمعة')) {
      return 'dhuhr';
    }
    if (p.contains('asr') || p.contains('عصر')) return 'asr';
    if (p.contains('maghrib') || p.contains('مغرب')) return 'maghrib';
    if (p.contains('isha') || p.contains('عشاء')) return 'isha';
    return null;
  }

  /// Returns a copy with the per-prayer override for [key] set to [sound]
  /// (removed when [sound] is null/empty — i.e. "use the default").
  UserPreferences withPrayerSound(String key, String? sound) {
    final next = Map<String, String>.from(prayerAdhanSounds);
    if (sound == null || sound.isEmpty) {
      next.remove(key);
    } else {
      next[key] = sound;
    }
    return copyWith(prayerAdhanSounds: next);
  }

  UserPreferences copyWith({
    String? madhab,
    String? calcMethod,
    String? language,
    bool? prayerReminder,
    bool? preAdhanNotif,
    bool? iqamaNotif,
    bool? wakeUpBeforeFajr,
    TimeOfDay? wakeUpTime,
    bool? morningAdhkarReminder,
    bool? eveningAdhkarReminder,
    bool? adhkarNotifEnabled,
    TimeOfDay? morningAdhkarTime,
    TimeOfDay? eveningAdhkarTime,
    TimeOfDay? sleepAdhkarTime,
    bool? sleepAdhkarReminder,
    bool? afterFajrAdhkar,
    bool? afterAsrAdhkar,
    int? adhkarAfterPrayerMinutes,
    bool? muhasabaReminder,
    TimeOfDay? muhasabaTime,
    bool? dailyDuasOn,
    TimeOfDay? duaReminderTime,
    bool? specialRemindersOn,
    bool? fastingRemindersOn,
    TimeOfDay? fridayKahfReminderTime,
    TimeOfDay? fridaySalawatReminderTime,
    bool? ramadanMode,
    String? themeMode,
    String? adhanSound,
    Map<String, String>? prayerAdhanSounds,
    bool? overlayEnabled,
    bool? adhanScreenEnabled,
    int? popupIntervalMins,
    String? adhanMode,
    double? adhanVolumeLevel,
    bool? silentModeEnabled,
    int? silentDurationMins,
    String? silentModeAlertStyle,
    bool? silentVibrationEnabled,
    String? silentAdhanPrayers,
    String? silentNotifPrayers,
    bool? autoSilentAfterAdhan,
    bool? flipToSilenceEnabled,
    bool? wakeScreenEnabled,
    bool? vibrateWithAdhan,
    bool? adhanAlarmEnabled,
    bool? ongoingNotifEnabled,
    String? highLatitudeRule,
    int? fajrOffset,
    int? sunriseOffset,
    int? dhuhrOffset,
    int? asrOffset,
    int? maghribOffset,
    int? ishaOffset,
    // Smart notification features
    bool? digestEnabled,
    TimeOfDay? digestTime,
    bool? smartSilencingEnabled,
    bool? contextualRemindersEnabled,
    bool? reminderBundlingEnabled,
    int? bundleWindowMinutes,
  }) {
    return UserPreferences(
      madhab: madhab ?? this.madhab,
      calcMethod: calcMethod ?? this.calcMethod,
      language: language ?? this.language,
      prayerReminder: prayerReminder ?? this.prayerReminder,
      preAdhanNotif: preAdhanNotif ?? this.preAdhanNotif,
      iqamaNotif: iqamaNotif ?? this.iqamaNotif,
      wakeUpBeforeFajr: wakeUpBeforeFajr ?? this.wakeUpBeforeFajr,
      wakeUpTime: wakeUpTime ?? this.wakeUpTime,
      morningAdhkarReminder:
          morningAdhkarReminder ?? this.morningAdhkarReminder,
      eveningAdhkarReminder:
          eveningAdhkarReminder ?? this.eveningAdhkarReminder,
      adhkarNotifEnabled: adhkarNotifEnabled ?? this.adhkarNotifEnabled,
      morningAdhkarTime: morningAdhkarTime ?? this.morningAdhkarTime,
      eveningAdhkarTime: eveningAdhkarTime ?? this.eveningAdhkarTime,
      sleepAdhkarTime: sleepAdhkarTime ?? this.sleepAdhkarTime,
      sleepAdhkarReminder: sleepAdhkarReminder ?? this.sleepAdhkarReminder,
      afterFajrAdhkar: afterFajrAdhkar ?? this.afterFajrAdhkar,
      afterAsrAdhkar: afterAsrAdhkar ?? this.afterAsrAdhkar,
      adhkarAfterPrayerMinutes:
          adhkarAfterPrayerMinutes ?? this.adhkarAfterPrayerMinutes,
      muhasabaReminder: muhasabaReminder ?? this.muhasabaReminder,
      muhasabaTime: muhasabaTime ?? this.muhasabaTime,
      dailyDuasOn: dailyDuasOn ?? this.dailyDuasOn,
      duaReminderTime: duaReminderTime ?? this.duaReminderTime,
      specialRemindersOn: specialRemindersOn ?? this.specialRemindersOn,
      fastingRemindersOn: fastingRemindersOn ?? this.fastingRemindersOn,
      // Friday reminder times
      fridayKahfReminderTime:
          fridayKahfReminderTime ?? this.fridayKahfReminderTime,
      fridaySalawatReminderTime:
          fridaySalawatReminderTime ?? this.fridaySalawatReminderTime,
      ramadanMode: ramadanMode ?? this.ramadanMode,
      themeMode: themeMode ?? this.themeMode,
      adhanSound: adhanSound ?? this.adhanSound,
      prayerAdhanSounds: prayerAdhanSounds ?? this.prayerAdhanSounds,
      overlayEnabled: overlayEnabled ?? this.overlayEnabled,
      adhanScreenEnabled: adhanScreenEnabled ?? this.adhanScreenEnabled,
      popupIntervalMins: popupIntervalMins ?? this.popupIntervalMins,
      adhanMode: adhanMode ?? this.adhanMode,
      adhanVolumeLevel: adhanVolumeLevel ?? this.adhanVolumeLevel,
      silentModeEnabled: silentModeEnabled ?? this.silentModeEnabled,
      silentDurationMins: silentDurationMins ?? this.silentDurationMins,
      silentModeAlertStyle: silentModeAlertStyle ?? this.silentModeAlertStyle,
      silentVibrationEnabled:
          silentVibrationEnabled ?? this.silentVibrationEnabled,
      silentAdhanPrayers: silentAdhanPrayers ?? this.silentAdhanPrayers,
      silentNotifPrayers: silentNotifPrayers ?? this.silentNotifPrayers,
      autoSilentAfterAdhan: autoSilentAfterAdhan ?? this.autoSilentAfterAdhan,
      flipToSilenceEnabled: flipToSilenceEnabled ?? this.flipToSilenceEnabled,
      wakeScreenEnabled: wakeScreenEnabled ?? this.wakeScreenEnabled,
      vibrateWithAdhan: vibrateWithAdhan ?? this.vibrateWithAdhan,
      adhanAlarmEnabled: adhanAlarmEnabled ?? this.adhanAlarmEnabled,
      ongoingNotifEnabled: ongoingNotifEnabled ?? this.ongoingNotifEnabled,
      highLatitudeRule: highLatitudeRule ?? this.highLatitudeRule,
      fajrOffset: fajrOffset ?? this.fajrOffset,
      sunriseOffset: sunriseOffset ?? this.sunriseOffset,
      dhuhrOffset: dhuhrOffset ?? this.dhuhrOffset,
      asrOffset: asrOffset ?? this.asrOffset,
      maghribOffset: maghribOffset ?? this.maghribOffset,
      ishaOffset: ishaOffset ?? this.ishaOffset,
      // Smart notification features
      digestEnabled: digestEnabled ?? this.digestEnabled,
      digestTime: digestTime ?? this.digestTime,
      smartSilencingEnabled: smartSilencingEnabled ?? this.smartSilencingEnabled,
      contextualRemindersEnabled:
          contextualRemindersEnabled ?? this.contextualRemindersEnabled,
      reminderBundlingEnabled:
          reminderBundlingEnabled ?? this.reminderBundlingEnabled,
      bundleWindowMinutes: bundleWindowMinutes ?? this.bundleWindowMinutes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'madhab': madhab,
      'calc_method': calcMethod,
      'language': language,
      'prayer_reminder': prayerReminder,
      'pre_adhan_notif': preAdhanNotif,
      'iqama_notif': iqamaNotif,
      'wake_up_before_fajr': wakeUpBeforeFajr,
      'wake_up_time':
          '${wakeUpTime.hour.toString().padLeft(2, '0')}:${wakeUpTime.minute.toString().padLeft(2, '0')}',
      'morning_adhkar_reminder': morningAdhkarReminder,
      'evening_adhkar_reminder': eveningAdhkarReminder,
      'adhkar_notif_enabled': adhkarNotifEnabled,
      'morning_adhkar_time':
          '${morningAdhkarTime.hour.toString().padLeft(2, '0')}:${morningAdhkarTime.minute.toString().padLeft(2, '0')}',
      'evening_adhkar_time':
          '${eveningAdhkarTime.hour.toString().padLeft(2, '0')}:${eveningAdhkarTime.minute.toString().padLeft(2, '0')}',
      'sleep_adhkar_time':
          '${sleepAdhkarTime.hour.toString().padLeft(2, '0')}:${sleepAdhkarTime.minute.toString().padLeft(2, '0')}',
      'sleep_adhkar_reminder': sleepAdhkarReminder,
      'after_fajr_adhkar': afterFajrAdhkar,
      'after_asr_adhkar': afterAsrAdhkar,
      'adhkar_after_prayer_minutes': adhkarAfterPrayerMinutes,
      'muhasaba_reminder': muhasabaReminder,
      'evening_reminder_time':
          '${muhasabaTime.hour.toString().padLeft(2, '0')}:${muhasabaTime.minute.toString().padLeft(2, '0')}',
      'daily_duas_on': dailyDuasOn,
      'dua_reminder_time':
          '${duaReminderTime.hour.toString().padLeft(2, '0')}:${duaReminderTime.minute.toString().padLeft(2, '0')}',
      'special_reminders_on': specialRemindersOn,
      'fasting_reminders_on': fastingRemindersOn,
      // Friday reminder times
      'friday_kahf_reminder_time':
          '${fridayKahfReminderTime.hour.toString().padLeft(2, '0')}:${fridayKahfReminderTime.minute.toString().padLeft(2, '0')}',
      'friday_salawat_reminder_time':
          '${fridaySalawatReminderTime.hour.toString().padLeft(2, '0')}:${fridaySalawatReminderTime.minute.toString().padLeft(2, '0')}',
      'ramadan_mode': ramadanMode,
      'theme_mode': themeMode,
      'adhan_sound': adhanSound,
      'adhan_sounds_by_prayer': jsonEncode(prayerAdhanSounds),
      'overlay_popups_enabled': overlayEnabled,
      'adhan_screen_enabled': adhanScreenEnabled,
      'popup_interval_minutes': popupIntervalMins,
      'adhan_mode': adhanMode,
      'adhan_volume_level': adhanVolumeLevel,
      'silent_mode_enabled': silentModeEnabled,
      'silent_duration_mins': silentDurationMins,
      'silent_mode_alert_style': silentModeAlertStyle,
      'silent_vibration_enabled': silentVibrationEnabled,
      'silent_adhan_prayers': silentAdhanPrayers,
      'silent_notif_prayers': silentNotifPrayers,
      'auto_silent_after_adhan': autoSilentAfterAdhan,
      'flip_to_silence_enabled': flipToSilenceEnabled,
      'wake_screen_enabled': wakeScreenEnabled,
      'vibrate_with_adhan': vibrateWithAdhan,
      'adhan_alarm_enabled': adhanAlarmEnabled,
      'ongoing_notif_enabled': ongoingNotifEnabled,
      'high_latitude_rule': highLatitudeRule,
      'fajr_offset': fajrOffset,
      'sunrise_offset': sunriseOffset,
      'dhuhr_offset': dhuhrOffset,
      'asr_offset': asrOffset,
      'maghrib_offset': maghribOffset,
      'isha_offset': ishaOffset,
      // Smart notification features
      'digest_enabled': digestEnabled,
      'digest_time': '${digestTime.hour.toString().padLeft(2, '0')}:${digestTime.minute.toString().padLeft(2, '0')}',
      'smart_silencing_enabled': smartSilencingEnabled,
      'contextual_reminders_enabled': contextualRemindersEnabled,
      'reminder_bundling_enabled': reminderBundlingEnabled,
      'bundle_window_minutes': bundleWindowMinutes,
    };
  }

  /// Parses the persisted per-prayer adhan sounds. The settings store is
  /// stringly-typed, so the value normally arrives as a JSON string; a
  /// raw map is also accepted (e.g. straight from [toMap] in tests).
  static Map<String, String> _parsePrayerSounds(dynamic raw) {
    final decoded = raw is String ? _decodeJsonOrNull(raw) : raw;
    if (decoded is! Map) return const {};
    return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
  }

  static dynamic _decodeJsonOrNull(String raw) {
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  factory UserPreferences.fromMap(Map<String, dynamic> map) {
    bool parseBool(dynamic val, {bool defaultVal = false}) {
      if (val == null) return defaultVal;
      if (val is bool) return val;
      if (val is String) {
        return val.toLowerCase() == 'true' || val == '1';
      }
      if (val is int) return val == 1;
      return defaultVal;
    }

    TimeOfDay parseTime(dynamic val, {required TimeOfDay defaultVal}) {
      if (val == null || val is! String || !val.contains(':')) {
        return defaultVal;
      }
      final parts = val.split(':');
      if (parts.length >= 2) {
        final hour = int.tryParse(parts[0]);
        final minute = int.tryParse(parts[1]);
        if (hour != null && minute != null) {
          return TimeOfDay(hour: hour, minute: minute);
        }
      }
      return defaultVal;
    }

    int parseInt(dynamic val, {int defaultVal = 0}) {
      if (val == null) return defaultVal;
      if (val is int) return val;
      return int.tryParse(val.toString()) ?? defaultVal;
    }

    double parseDouble(dynamic val, {double defaultVal = 0.0}) {
      if (val == null) return defaultVal;
      if (val is double) return val;
      if (val is int) return val.toDouble();
      return double.tryParse(val.toString()) ?? defaultVal;
    }

    return UserPreferences(
      madhab: map['madhab'] as String? ?? 'shafi',
      calcMethod: (map['calc_method'] ?? map['calcMethod']) as String? ?? 'MWL',
      language: map['language'] as String? ?? 'ar',
      prayerReminder: parseBool(
        map['prayer_reminder'] ?? map['prayerReminder'],
        defaultVal: true,
      ),
      preAdhanNotif: parseBool(
        map['pre_adhan_notif'] ?? map['preAdhanNotif'],
        defaultVal: true,
      ),
      iqamaNotif: parseBool(
        map['iqama_notif'] ?? map['iqamaNotif'],
        defaultVal: true,
      ),
      wakeUpBeforeFajr: parseBool(
        map['wake_up_before_fajr'] ?? map['wakeUpBeforeFajr'],
      ),
      wakeUpTime: parseTime(
        map['wake_up_time'] ?? map['wakeUpTime'],
        defaultVal: const TimeOfDay(hour: 4, minute: 30),
      ),
      morningAdhkarReminder: parseBool(
        map['morning_adhkar_reminder'] ?? map['morningAdhkarReminder'],
        defaultVal: true,
      ),
      eveningAdhkarReminder: parseBool(
        map['evening_adhkar_reminder'] ?? map['eveningAdhkarReminder'],
        defaultVal: true,
      ),
      adhkarNotifEnabled: parseBool(
        map['adhkar_notif_enabled'] ?? map['adhkarNotifEnabled'],
        defaultVal: true,
      ),
      morningAdhkarTime: parseTime(
        map['morning_adhkar_time'] ?? map['morningAdhkarTime'],
        defaultVal: const TimeOfDay(hour: 6, minute: 30),
      ),
      eveningAdhkarTime: parseTime(
        map['evening_adhkar_time'] ?? map['eveningAdhkarTime'],
        defaultVal: const TimeOfDay(hour: 17, minute: 0),
      ),
      sleepAdhkarTime: parseTime(
        map['sleep_adhkar_time'] ?? map['sleepAdhkarTime'],
        defaultVal: const TimeOfDay(hour: 22, minute: 0),
      ),
      sleepAdhkarReminder: parseBool(
        map['sleep_adhkar_reminder'] ?? map['sleepAdhkarReminder'],
        defaultVal: true,
      ),
      afterFajrAdhkar: parseBool(
        map['after_fajr_adhkar'] ?? map['afterFajrAdhkar'],
        defaultVal: true,
      ),
      afterAsrAdhkar: parseBool(
        map['after_asr_adhkar'] ?? map['afterAsrAdhkar'],
        defaultVal: true,
      ),
      adhkarAfterPrayerMinutes: parseInt(
        map['adhkar_after_prayer_minutes'] ?? map['adhkarAfterPrayerMinutes'],
        defaultVal: 15,
      ),
      muhasabaReminder: parseBool(
        map['muhasaba_reminder'] ?? map['muhasabaReminder'],
        defaultVal: true,
      ),
      muhasabaTime: parseTime(
        map['evening_reminder_time'] ?? map['muhasabaTime'],
        defaultVal: const TimeOfDay(hour: 21, minute: 0),
      ),
      dailyDuasOn: parseBool(
        map['daily_duas_on'] ?? map['dailyDuasOn'],
        defaultVal: true,
      ),
      duaReminderTime: parseTime(
        map['dua_reminder_time'] ?? map['duaReminderTime'],
        defaultVal: const TimeOfDay(hour: 12, minute: 0),
      ),
      specialRemindersOn: parseBool(
        map['special_reminders_on'] ?? map['specialRemindersOn'],
        defaultVal: true,
      ),
      fastingRemindersOn: parseBool(
        map['fasting_reminders_on'] ?? map['fastingRemindersOn'],
        defaultVal: true,
      ),
      // Friday reminder times
      fridayKahfReminderTime: parseTime(
        map['friday_kahf_reminder_time'] ?? map['fridayKahfReminderTime'],
        defaultVal: const TimeOfDay(hour: 9, minute: 0),
      ),
      fridaySalawatReminderTime: parseTime(
        map['friday_salawat_reminder_time'] ?? map['fridaySalawatReminderTime'],
        defaultVal: const TimeOfDay(hour: 13, minute: 0),
      ),
      ramadanMode: parseBool(map['ramadan_mode'] ?? map['ramadanMode']),
      themeMode: map['theme_mode'] ?? map['themeMode'] ?? 'system',
      adhanSound: map['adhan_sound'] ?? map['adhanSound'] ?? 'Adhan-Makkah.mp3',
      prayerAdhanSounds: _parsePrayerSounds(
        map['adhan_sounds_by_prayer'] ?? map['adhanSoundsByPrayer'],
      ),
      overlayEnabled: parseBool(
        map['overlay_popups_enabled'] ?? map['overlayEnabled'],
        defaultVal: true,
      ),
      adhanScreenEnabled: parseBool(
        map['adhan_screen_enabled'] ?? map['adhanScreenEnabled'],
        defaultVal: true,
      ),
      popupIntervalMins: parseInt(
        map['popup_interval_minutes'] ?? map['popupIntervalMins'],
        defaultVal: 24,
      ),
      adhanMode: map['adhan_mode'] ?? map['adhanMode'] ?? 'sound',
      adhanVolumeLevel: parseDouble(
        map['adhan_volume_level'] ?? map['adhanVolume'],
        defaultVal: 1.0,
      ),
      silentModeEnabled: parseBool(
        map['silent_mode_enabled'] ?? map['silentModeEnabled'],
      ),
      silentDurationMins: parseInt(
        map['silent_duration_mins'] ?? map['silentDurationMins'],
        defaultVal: 20,
      ),
      silentModeAlertStyle:
          map['silent_mode_alert_style'] ??
          map['silentModeAlertStyle'] ??
          'vibrate',
      silentVibrationEnabled: parseBool(
        map['silent_vibration_enabled'] ?? map['silentVibrationEnabled'],
        defaultVal: true,
      ),
      silentAdhanPrayers:
          map['silent_adhan_prayers'] ??
          map['silentAdhanPrayers'] ??
          'fajr,dhuhr,asr,maghrib,isha,jumuah',
      silentNotifPrayers:
          map['silent_notif_prayers'] ??
          map['silentNotifPrayers'] ??
          'fajr,sunrise,dhuhr,asr,maghrib,isha,jumuah',
      autoSilentAfterAdhan: parseBool(
        map['auto_silent_after_adhan'] ?? map['autoSilentAfterAdhan'],
      ),
      flipToSilenceEnabled: parseBool(
        map['flip_to_silence_enabled'] ?? map['flipToSilenceEnabled'],
        defaultVal: true,
      ),
      wakeScreenEnabled: parseBool(
        map['wake_screen_enabled'] ?? map['wakeScreenEnabled'],
        defaultVal: true,
      ),
      vibrateWithAdhan: parseBool(
        map['vibrate_with_adhan'] ?? map['vibrateWithAdhan'],
        defaultVal: true,
      ),
      adhanAlarmEnabled: parseBool(
        map['adhan_alarm_enabled'] ?? map['adhanAlarmEnabled'],
        defaultVal: true,
      ),
      ongoingNotifEnabled: parseBool(
        map['ongoing_notif_enabled'] ?? map['ongoingNotifEnabled'],
        defaultVal: true,
      ),
      highLatitudeRule:
          map['high_latitude_rule'] ??
          map['highLatitudeRule'] ??
          'middle_of_the_night',
      fajrOffset: parseInt(
        map['fajr_offset'] ?? map['fajrOffset'],
        defaultVal: 0,
      ),
      sunriseOffset: parseInt(
        map['sunrise_offset'] ?? map['sunriseOffset'],
        defaultVal: 0,
      ),
      dhuhrOffset: parseInt(
        map['dhuhr_offset'] ?? map['dhuhrOffset'],
        defaultVal: 0,
      ),
      asrOffset: parseInt(map['asr_offset'] ?? map['asrOffset'], defaultVal: 0),
      maghribOffset: parseInt(
        map['maghrib_offset'] ?? map['maghribOffset'],
        defaultVal: 0,
      ),
      ishaOffset: parseInt(
        map['isha_offset'] ?? map['ishaOffset'],
        defaultVal: 0,
      ),
      // Smart notification features
      digestEnabled: parseBool(
        map['digest_enabled'] ?? map['digestEnabled'],
        defaultVal: false,
      ),
      digestTime: parseTime(
        map['digest_time'] ?? map['digestTime'],
        defaultVal: const TimeOfDay(hour: 8, minute: 0),
      ),
      smartSilencingEnabled: parseBool(
        map['smart_silencing_enabled'] ?? map['smartSilencingEnabled'],
        defaultVal: false,
      ),
      contextualRemindersEnabled: parseBool(
        map['contextual_reminders_enabled'] ?? map['contextualRemindersEnabled'],
        defaultVal: false,
      ),
      reminderBundlingEnabled: parseBool(
        map['reminder_bundling_enabled'] ?? map['reminderBundlingEnabled'],
        defaultVal: true,
      ),
      bundleWindowMinutes: parseInt(
        map['bundle_window_minutes'] ?? map['bundleWindowMinutes'],
        defaultVal: 10,
      ),
    );
  }
}
