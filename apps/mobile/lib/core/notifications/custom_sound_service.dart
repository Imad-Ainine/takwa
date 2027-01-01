// Custom Sound Service
//
// Allows users to upload and manage custom adhan sounds.

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:takwa/features/settings/data/user_preferences.dart';
import 'package:takwa/features/settings/providers/user_preferences_provider.dart';
import 'package:takwa_core/takwa_core.dart';

/// Service for managing custom adhan sounds.
///
/// Users can upload their own adhan sound files and manage them
/// through this service.
class CustomSoundService {
  /// The directory where custom sounds are stored.
  static Directory? _customSoundsDir;

  /// Map of custom sound metadata.
  static final Map<String, CustomSound> _customSounds = {};

  /// Initialize the custom sound service.
  static Future<void> initialize() async {
    try {
      final dir = await _getCustomSoundsDirectory();
      _customSoundsDir = dir;
      await _loadCustomSounds();
      debugPrint('Custom Sound Service initialized');
    } catch (e) {
      debugPrint('Failed to initialize custom sound service: $e');
    }
  }

  /// Get the custom sounds directory.
  static Future<Directory> _getCustomSoundsDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    return Directory('${appDir.path}/custom_sounds');
  }

  /// Load custom sounds from storage.
  static Future<void> _loadCustomSounds() async {
    if (_customSoundsDir == null) return;

    try {
      final files = _customSoundsDir!.listSync();
      for (final file in files) {
        if (file is File && file.path.endsWith('.mp3')) {
          final soundId = file.name.replaceAll('.mp3', '');
          final metadataFile = File('${file.path}.meta.json');
          
          CustomSound metadata;
          if (metadataFile.existsSync()) {
            // Parse metadata from file
            // For now, create default metadata
            metadata = CustomSound(
              id: soundId,
              name: soundId,
              filePath: file.path,
              duration: 0,
              createdAt: DateTime.now(),
            );
          } else {
            metadata = CustomSound(
              id: soundId,
              name: soundId,
              filePath: file.path,
              duration: 0,
              createdAt: DateTime.now(),
            );
          }
          
          _customSounds[soundId] = metadata;
        }
      }
      debugPrint('Loaded ${_customSounds.length} custom sounds');
    } catch (e) {
      debugPrint('Error loading custom sounds: $e');
    }
  }

  /// Add a custom sound from bytes.
  static Future<String?> addCustomSound({
    required String name,
    required List<int> bytes,
    required String extension,
  }) async {
    try {
      await initialize();
      if (_customSoundsDir == null) return null;

      // Generate unique ID
      final id = const Uuid().v4();

      // Create file
      final file = File('${_customSoundsDir!.path}/$id.$extension');
      await file.writeAsBytes(bytes);

      // Create metadata
      final metadata = CustomSound(
        id: id,
        name: name,
        filePath: file.path,
        duration: 0, // Would analyze audio to get duration
        createdAt: DateTime.now(),
      );

      _customSounds[id] = metadata;

      // Save metadata
      // await _saveMetadata(id, metadata);

      debugPrint('Added custom sound: $name ($id)');
      return id;
    } catch (e) {
      debugPrint('Error adding custom sound: $e');
      return null;
    }
  }

  /// Add a custom sound from assets (for pre-loaded custom sounds).
  static Future<String?> addCustomSoundFromAssets({
    required String assetPath,
    required String name,
  }) async {
    try {
      // Load asset bytes
      final byteData = await rootBundle.load(assetPath);
      final bytes = byteData.buffer.asUint8List();
      
      return addCustomSound(
        name: name,
        bytes: bytes,
        extension: 'mp3',
      );
    } catch (e) {
      debugPrint('Error adding custom sound from assets: $e');
      return null;
    }
  }

  /// Get all custom sounds.
  static List<CustomSound> getCustomSounds() {
    return _customSounds.values.toList();
  }

  /// Get a custom sound by ID.
  static CustomSound? getCustomSound(String id) {
    return _customSounds[id];
  }

  /// Delete a custom sound.
  static Future<bool> deleteCustomSound(String id) async {
    try {
      final sound = _customSounds[id];
      if (sound == null) return false;

      // Delete file
      final file = File(sound.filePath);
      if (await file.exists()) {
        await file.delete();
      }

      // Delete metadata
      // final metadataFile = File('${sound.filePath}.meta.json');
      // if (await metadataFile.exists()) {
      //   await metadataFile.delete();
      // }

      _customSounds.remove(id);
      debugPrint('Deleted custom sound: $id');
      return true;
    } catch (e) {
      debugPrint('Error deleting custom sound: $e');
      return false;
    }
  }

  /// Set a custom sound for a specific prayer or event.
  static Future<void> setCustomSoundForEvent({
    required String eventId,
    required String soundId,
  }) async {
    try {
      final prefs = ref.read(userPreferencesProvider);
      // Store the mapping in preferences
      // This would use the preferences system
      debugPrint('Set custom sound $soundId for event $eventId');
    } catch (e) {
      debugPrint('Error setting custom sound for event: $e');
    }
  }

  /// Get the custom sound for an event.
  static String? getCustomSoundForEvent(String eventId) {
    // Would retrieve from preferences
    return null;
  }

  /// Check if a sound is currently playing.
  static bool isSoundPlaying(String soundId) {
    // Would check if this sound is currently playing
    return false;
  }
}

/// Metadata for a custom sound.
class CustomSound {
  final String id;
  final String name;
  final String filePath;
  final double duration;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? assetPath;

  const CustomSound({
    required this.id,
    required this.name,
    required this.filePath,
    this.duration = 0,
    required this.createdAt,
    this.updatedAt,
    this.assetPath,
  });

  /// Get the sound file as a URI for playback.
  Uri get soundUri => Uri.file(filePath);
}
