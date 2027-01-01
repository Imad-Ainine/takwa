// Audio Focus Manager
//
// Manages audio focus to prevent sound interruptions during adhan playback.

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

/// Service for managing audio focus during adhan playback.
///
/// just_audio requests platform audio focus automatically when
/// playback starts (see `AudioLoadConfiguration`) and releases it on
/// pause/stop, and this version exposes no explicit focus-request
/// API on [AudioPlayer] — so this manager tracks focus state (and
/// the requested strategy) around the player's own lifecycle.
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
  ///
  /// just_audio acquires focus when playback starts, so this only
  /// verifies a player is attached and records the focus as held.
  static Future<bool> requestAudioFocus() async {
    if (_player == null) {
      debugPrint('No player available for audio focus');
      return false;
    }

    _hasAudioFocus = true;
    debugPrint('Audio focus acquired (managed by player playback)');
    return true;
  }

  /// Abandon audio focus after adhan completes.
  ///
  /// Playback stopping (pause/stop) is what releases focus in
  /// just_audio, so this just clears the tracked state.
  static Future<void> abandonAudioFocus() async {
    _hasAudioFocus = false;
    debugPrint('Audio focus abandoned');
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
