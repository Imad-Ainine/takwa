// Audio Focus Manager
//
// Manages audio focus to prevent sound interruptions during adhan playback.

import 'package:just_audio/just_audio.dart';
import 'package:flutter/material.dart';
import 'package:takwa/core/notifications/adhan_auto_trigger.dart';

/// Service for managing audio focus during adhan playback.
///
/// This service ensures that adhan sounds are not interrupted by
/// other apps by managing audio focus appropriately.
class AudioFocusManager {
  /// The audio player instance.
  static AudioPlayer? _player;

  /// Whether audio focus is currently held.
  static bool get hasAudioFocus => _hasAudioFocus;
  static bool _hasAudioFocus = false;

  /// The audio focus mode we're using.
  static AudioFocusMode _currentFocusMode = AudioFocusMode.normal;

  /// Initialize the audio focus manager with a player.
  static void initialize(AudioPlayer player) {
    _player = player;
    debugPrint('Audio Focus Manager initialized');
  }

  /// Request audio focus before playing adhan.
  static Future<bool> requestAudioFocus() async {
    if (_player == null) {
      debugPrint('No player available for audio focus');
      return false;
    }

    try {
      // Abandon old focus first
      await _abandonAudioFocus();

      // Request new focus
      final result = await _player!.requestFocus();
      
      if (result) {
        _hasAudioFocus = true;
        _currentFocusMode = AudioFocusMode.fullScreen;
        debugPrint('Audio focus acquired');
      } else {
        debugPrint('Failed to acquire audio focus');
      }
      
      return result;
    } catch (e) {
      debugPrint('Error requesting audio focus: $e');
      return false;
    }
  }

  /// Abandon audio focus after adhan completes.
  static Future<void> abandonAudioFocus() async {
    if (_player == null) return;

    try {
      await _player!.setActive(false);
      _hasAudioFocus = false;
      debugPrint('Audio focus abandoned');
    } catch (e) {
      debugPrint('Error abandoning audio focus: $e');
    }
  }

  /// Handle audio focus loss.
  static void _onAudioFocusLost() {
    debugPrint('Audio focus lost - pausing adhan');
    _hasAudioFocus = false;
    
    // Optionally pause the adhan
    // _player?.pause();
  }

  /// Handle audio focus gain.
  static void _onAudioFocusGain() {
    debugPrint('Audio focus regained - resuming adhan');
    _hasAudioFocus = true;
    
    // Optionally resume the adhan
    // _player?.play();
  }

  /// Set the audio focus strategy.
  static Future<void> setFocusStrategy(AudioFocusStrategy strategy) async {
    if (_player == null) return;

    try {
      await _player!.setAudioFocusStrategy(strategy);
      debugPrint('Audio focus strategy set to: $strategy');
    } catch (e) {
      debugPrint('Error setting audio focus strategy: $e');
    }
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
