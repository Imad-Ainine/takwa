// Sound Queue Service
//
// Manages different sounds for different events (prayers, reminders, etc.)

import 'package:flutter/foundation.dart';

/// Service for managing a queue of sounds for different events.
///
/// This service allows different sounds to be played for different
/// events (prayers, reminders, achievements, etc.).
class SoundQueueService {
  /// Map of event types to their sound configurations.
  static final Map<String, SoundConfig> _eventSounds = {};

  /// The current queue of sounds to play.
  static final List<SoundQueueItem> _queue = [];

  /// Whether the queue service is enabled.
  static bool _enabled = true;

  /// Whether the queue service is enabled.
  static bool get enabled => _enabled;

  /// Configured sounds per event (unmodifiable snapshot).
  static Map<String, SoundConfig> get eventSounds =>
      Map.unmodifiable(_eventSounds);

  /// Initialize the sound queue service.
  static void initialize() {
    _loadDefaultSounds();
    debugPrint('Sound Queue Service initialized');
  }

  /// Load default sounds for common events.
  static void _loadDefaultSounds() {
    // Prayer sounds
    _eventSounds['fajr'] = const SoundConfig(
      id: 'fajr',
      name: 'Fajr Prayer',
      soundAsset: 'assets/sounds/Adhan-Makkah.mp3',
      volume: 1.0,
      priority: SoundPriority.high,
    );

    _eventSounds['dhuhr'] = const SoundConfig(
      id: 'dhuhr',
      name: 'Dhuhr Prayer',
      soundAsset: 'assets/sounds/Adhan-Madinah.mp3',
      volume: 1.0,
      priority: SoundPriority.high,
    );

    _eventSounds['asr'] = const SoundConfig(
      id: 'asr',
      name: 'Asr Prayer',
      soundAsset: 'assets/sounds/Adhan-Alaqsa.mp3',
      volume: 1.0,
      priority: SoundPriority.high,
    );

    _eventSounds['maghrib'] = const SoundConfig(
      id: 'maghrib',
      name: 'Maghrib Prayer',
      soundAsset: 'assets/sounds/Adhan-Egypt.mp3',
      volume: 1.0,
      priority: SoundPriority.high,
    );

    _eventSounds['isha'] = const SoundConfig(
      id: 'isha',
      name: 'Isha Prayer',
      soundAsset: 'assets/sounds/Adhan-Makkah.mp3',
      volume: 1.0,
      priority: SoundPriority.high,
    );

    // Reminder sounds
    _eventSounds['reminder'] = const SoundConfig(
      id: 'reminder',
      name: 'Reminder',
      soundAsset: 'assets/sounds/notification.mp3',
      volume: 0.8,
      priority: SoundPriority.normal,
    );

    _eventSounds['adhkar'] = const SoundConfig(
      id: 'adhkar',
      name: 'Adhkar Reminder',
      soundAsset: 'assets/sounds/notification.mp3',
      volume: 0.8,
      priority: SoundPriority.normal,
    );

    _eventSounds['dua'] = const SoundConfig(
      id: 'dua',
      name: 'Dua Reminder',
      soundAsset: 'assets/sounds/notification.mp3',
      volume: 0.8,
      priority: SoundPriority.normal,
    );

    // Achievement sounds
    _eventSounds['achievement'] = const SoundConfig(
      id: 'achievement',
      name: 'Achievement',
      soundAsset: 'assets/sounds/achievement.mp3',
      volume: 0.9,
      priority: SoundPriority.high,
    );

    // Special event sounds
    _eventSounds['ramadan'] = const SoundConfig(
      id: 'ramadan',
      name: 'Ramadan',
      soundAsset: 'assets/sounds/ramadan.mp3',
      volume: 1.0,
      priority: SoundPriority.high,
    );

    _eventSounds['friday'] = const SoundConfig(
      id: 'friday',
      name: 'Friday',
      soundAsset: 'assets/sounds/friday.mp3',
      volume: 1.0,
      priority: SoundPriority.high,
    );

    _eventSounds['wake_up'] = const SoundConfig(
      id: 'wake_up',
      name: 'Wake Up Alarm',
      soundAsset: 'assets/sounds/alarm.mp3',
      volume: 1.0,
      priority: SoundPriority.critical,
    );

    debugPrint('Loaded ${_eventSounds.length} default event sounds');
  }

  /// Set a custom sound for an event.
  static Future<void> setEventSound({
    required String eventId,
    required String soundAsset,
    double? volume,
    SoundPriority? priority,
  }) async {
    final existingConfig = _eventSounds[eventId];
    
    _eventSounds[eventId] = SoundConfig(
      id: eventId,
      name: existingConfig?.name ?? eventId,
      soundAsset: soundAsset,
      volume: volume ?? existingConfig?.volume ?? 1.0,
      priority: priority ?? existingConfig?.priority ?? SoundPriority.normal,
    );

    debugPrint('Set sound for event $eventId: $soundAsset');
  }

  /// Get the sound configuration for an event.
  static SoundConfig? getEventSound(String eventId) {
    return _eventSounds[eventId];
  }

  /// Play a sound for an event.
  static Future<void> playEventSound(String eventId) async {
    final config = _eventSounds[eventId];
    if (config == null) {
      debugPrint('No sound configured for event: $eventId');
      return;
    }

    try {
      // Play the sound using the appropriate player
      // This would integrate with the audio player
      debugPrint('Playing sound for event: $eventId (${config.soundAsset})');
      
      // await AudioPlayer.playAsset(config.soundAsset);
    } catch (e) {
      debugPrint('Error playing event sound: $e');
    }
  }

  /// Queue a sound to play after the current one.
  static Future<void> queueSound(String eventId) async {
    final config = _eventSounds[eventId];
    if (config == null) return;

    _queue.add(SoundQueueItem(
      eventId: eventId,
      config: config,
      addedAt: DateTime.now(),
    ));

    debugPrint('Queued sound for event: $eventId');
  }

  /// Play the next sound in the queue.
  static Future<void> playNextInQueue() async {
    if (_queue.isEmpty) return;

    final item = _queue.removeAt(0);
    await playEventSound(item.eventId);
  }

  /// Clear the queue.
  static void clearQueue() {
    _queue.clear();
    debugPrint('Cleared sound queue');
  }

  /// Get the current queue.
  static List<SoundQueueItem> get queue => List.unmodifiable(_queue);

  /// Check if the queue is empty.
  static bool get isQueueEmpty => _queue.isEmpty;

  /// Enable or disable the sound queue.
  static Future<void> setEnabled(bool enabled) async {
    _enabled = enabled;
    debugPrint('Sound queue ${enabled ? 'enabled' : 'disabled'}');
  }

  /// Check if a sound is currently playing for an event.
  static bool isSoundPlaying(String eventId) {
    // Would check if this event's sound is currently playing
    return false;
  }
}

/// Configuration for an event sound.
class SoundConfig {
  final String id;
  final String name;
  final String soundAsset;
  final double volume;
  final SoundPriority priority;

  const SoundConfig({
    required this.id,
    required this.name,
    required this.soundAsset,
    this.volume = 1.0,
    this.priority = SoundPriority.normal,
  });
}

/// Priority levels for sounds.
enum SoundPriority {
  /// Low priority sounds.
  low,

  /// Normal priority sounds.
  normal,

  /// High priority sounds.
  high,

  /// Critical priority sounds (e.g., prayer alerts).
  critical,
}

/// An item in the sound queue.
class SoundQueueItem {
  final String eventId;
  final SoundConfig config;
  final DateTime addedAt;

  const SoundQueueItem({
    required this.eventId,
    required this.config,
    required this.addedAt,
  });
}
