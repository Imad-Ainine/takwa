// Audio Comparison Service
//
// Service for recording recitation and comparing with Qari audio.

import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:takwa_core/takwa_core.dart';

/// Service for recording Quran recitation and comparing with Qari audio.
class AudioComparisonService {
  /// Whether recording is in progress.
  static bool _isRecording = false;

  /// The recording controller.
  static AudioRecorder? _recorder;

  /// Whether audio comparison is in progress.
  static bool _isComparing = false;

  /// The Qari audio player.
  static AudioPlayer? _qariPlayer;

  /// The user's recording player.
  static AudioPlayer? _recordingPlayer;

  /// The current Qari being compared.
  static String _currentQari = 'Minshawi';

  /// Available Qaris.
  static const List<String> availableQaris = [
    'Minshawi',
    'Alafasy',
    'AbdurRahmanAs-Sudais',
    'Ghamdi',
    'Al-Husary',
    'Al-Aj_my',
    'Hani_Rifai',
    'Mishary_Rashid',
  ];

  /// Initialize the service.
  static Future<void> initialize() async {
    try {
      await AudioRecorder.getSensor();
      _recorder = AudioRecorder();
      debugPrint('Audio Comparison Service initialized');
    } catch (e) {
      debugPrint('Failed to initialize audio recording: $e');
    }
  }

  /// Start recording recitation.
  static Future<String?> startRecording() async {
    if (_isRecording) return null;

    try {
      final hasPermission = await _recorder!.hasPermission();
      if (!hasPermission) {
        debugPrint('Recording permission denied');
        return null;
      }

      final directory = await getTemporaryDirectory();
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.m4a';
      final filePath = '${directory.path}/$fileName';

      await _recorder!.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: filePath,
      );

      _isRecording = true;
      debugPrint('Started recording to: $filePath');
      return filePath;
    } catch (e) {
      debugPrint('Error starting recording: $e');
      return null;
    }
  }

  /// Stop recording and return the file path.
  static Future<String?> stopRecording() async {
    if (!_isRecording) return null;

    try {
      final path = await _recorder!.stop();
      _isRecording = false;
      debugPrint('Stopped recording: $path');
      return path;
    } catch (e) {
      debugPrint('Error stopping recording: $e');
      _isRecording = false;
      return null;
    }
  }

  /// Cancel recording.
  static Future<void> cancelRecording() async {
    try {
      await _recorder!.cancel();
      _isRecording = false;
      debugPrint('Cancelled recording');
    } catch (e) {
      debugPrint('Error cancelling recording: $e');
      _isRecording = false;
    }
  }

  /// Check if recording is in progress.
  static bool get isRecording => _isRecording;

  /// Play Qari audio for comparison.
  static Future<void> playQariAudio({
    required String qariName,
    required String surahName,
    required int startAyah,
    required int endAyah,
  }) async {
    if (_isComparing) return;

    try {
      _currentQari = qariName;
      _qariPlayer ??= AudioPlayer();

      // Determine audio source based on qari
      final assetPath = _getQariAssetPath(qariName, surahName, startAyah, endAyah);

      await _qariPlayer!.setAsset(assetPath);
      await _qariPlayer!.setVolume(1.0);
      await _qariPlayer!.play();

      _isComparing = true;
      debugPrint('Playing Qari audio: $qariName, $surahName:$startAyah-$endAyah');
    } catch (e) {
      debugPrint('Error playing Qari audio: $e');
    }
  }

  /// Get the asset path for Qari audio.
  static String _getQariAssetPath(
    String qariName,
    String surahName,
    int startAyah,
    int endAyah,
  ) {
    // In production, this would return the actual path to Qari audio files
    // For now, return a placeholder
    return 'assets/audio/quran/${qariName.toLowerCase().replaceAll('_', '-')}/${surahName}/${startAyah}-${endAyah}.mp3';
  }

  /// Stop Qari audio.
  static Future<void> stopQariAudio() async {
    try {
      await _qariPlayer?.stop();
      _isComparing = false;
      debugPrint('Stopped Qari audio');
    } catch (e) {
      debugPrint('Error stopping Qari audio: $e');
      _isComparing = false;
    }
  }

  /// Play user's recording for comparison.
  static Future<void> playRecording(String filePath) async {
    try {
      _recordingPlayer ??= AudioPlayer();

      await _recordingPlayer!.setFilePath(filePath);
      await _recordingPlayer!.setVolume(1.0);
      await _recordingPlayer!.play();

      debugPrint('Playing recording: $filePath');
    } catch (e) {
      debugPrint('Error playing recording: $e');
    }
  }

  /// Stop playing recording.
  static Future<void> stopRecordingPlayback() async {
    try {
      await _recordingPlayer?.stop();
      debugPrint('Stopped recording playback');
    } catch (e) {
      debugPrint('Error stopping recording playback: $e');
    }
  }

  /// Get the current Qari.
  static String get currentQari => _currentQari;

  /// Check if comparison is in progress.
  static bool get isComparing => _isComparing;

  /// Dispose resources.
  static Future<void> dispose() async {
    await _recorder?.dispose();
    await _qariPlayer?.dispose();
    await _recordingPlayer?.dispose();
    _recorder = null;
    _qariPlayer = null;
    _recordingPlayer = null;
    debugPrint('Audio Comparison Service disposed');
  }
}
