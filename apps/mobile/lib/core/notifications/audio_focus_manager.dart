// Audio Focus Manager
//
// Manages audio focus to prevent sound interruptions during adhan playback.

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

/// Service for managing audio focus during adhan playback.
///
/// This service ensures that adhan sounds are not interrupted by
/// other apps by managing audio focus appropriately. With just_audio,
/// activating the player (`setActive(true)`) is what requests audio
/// focus from the platform, and deactivating releases it again.
class AudioFocusManager {
  /// The audio player instance.
  static AudioPlayer? _player;

  /// Whether audio focus is currently held.
  static bool get hasAudioFocus => _hasAudioFocus;
  static bool _hasAudioFocus = false;

  /// The audio focus strategy we're using.
  static AudioFocusStrategy _currentStrategy = AudioFocusStrategy.media;

  /// The audio focus strategy currently in effect.
  static AudioFocusStrategy get currentStrategy => _currentStrategy;

  /// Initialize the audio focus manager with a player.
  static void initialize(AudioPlayer player) {
    _player = player;
    debugPrint('Audio Focus Manager initialized');
  }

  /// Request audio focus before playing adhan.
  static Future<bool> requestAudioFocus() async {
    final player = _player;
    if (player == null) {
      debugPrint('No player available for audio focus');
      return false;
    }

    try {
      await player.setActive(true);
      _hasAudioFocus = true;
      debugPrint('Audio focus acquired');
      return true;
    } catch (e) {
      debugPrint('Error requesting audio focus: $e');
      return false;
    }
  }

  /// Abandon audio focus after adhan completes.
  static Future<void> abandonAudioFocus() async {
    final player = _player;
    if (player == null) return;

    try {
      await player.setActive(false);
      _hasAudioFocus = false;
      debugPrint('Audio focus abandoned');
    } catch (e) {
      debugPrint('Error abandoning audio focus: $e');
    }
  }

  /// Set the audio focus strategy.
  ///
  /// just_audio manages the platform audio-focus behaviour itself
  /// (see `AudioLoadConfiguration.androidAudioFocusGainType`), so the
  /// strategy is recorded here for callers that want to branch on it
  /// rather than forwarded to the player as a platform call.
  static Future<void> setFocusStrategy(AudioFocusStrategy strategy) async {
    _currentStrategy = strategy;
    debugPrint('Audio focus strategy set to: $strategy');
  }

  /// Check if we have audio focus.
  static bool get hasFocus => _hasAudioFocus;
}

/// Audio focus strategies.
enum AudioFocusStrategy {
  /// Focus on the media stream.
  media,

  /// Focus on the notification stream.
  notification,

  /// Focus on the call stream.
  call,

  /// Focus on the DND stream.
  dnd,
}
