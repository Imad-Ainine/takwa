// Contextual Reminders Service
//
// Location-based reminder triggers.

import 'package:flutter/material.dart';

/// A named geographic location that reminders can be attached to.
class Location {
  final String name;
  final double latitude;
  final double longitude;

  const Location({
    required this.name,
    required this.latitude,
    required this.longitude,
  });
}

/// Minimal location-tracking surface used by [ContextualRemindersService].
///
/// Implementations wrap the platform location source (geolocator) and
/// notify when the device arrives at or leaves a tracked location.
abstract class LocationService {
  /// The location the device is currently at, if known.
  Location? get currentLocation;

  /// Whether the device is currently at a mosque location.
  bool get isAtMosque;

  /// Start watching [location], invoking [onArrive]/[onLeave] on transitions.
  void addLocationTrigger(
    Location location, {
    void Function(Location location)? onArrive,
    void Function(Location location)? onLeave,
  });

  /// Stop watching the location with the given name.
  void removeLocationTrigger(String locationName);
}

/// Service for location-based reminder triggers.
///
/// Triggers reminders when the user arrives at or leaves specific locations.
class ContextualRemindersService {
  /// The location service instance.
  static LocationService? _locationService;

  /// The location service, if initialized.
  static LocationService? get locationService => _locationService;

  /// Set of pending location-based reminders.
  static final Set<int> _pendingReminders = {};

  /// Snapshot of pending location-based reminder IDs.
  static Set<int> get pendingReminders => Set.unmodifiable(_pendingReminders);

  /// Initialize the contextual reminders service.
  static void initialize(LocationService locationService) {
    _locationService = locationService;
    debugPrint('Contextual reminders service initialized');
  }

  /// Add a location-based reminder.
  ///
  /// [reminderId] - The notification ID to trigger
  /// [location] - The location to monitor
  /// [triggerOnArrive] - Whether to trigger when arriving at the location
  /// [triggerOnLeave] - Whether to trigger when leaving the location
  static void addLocationReminder(
    int reminderId,
    Location location,
    bool triggerOnArrive,
    bool triggerOnLeave,
  ) {
    if (_locationService == null) {
      debugPrint('Cannot add location reminder: location service not initialized');
      return;
    }

    _pendingReminders.add(reminderId);
    _locationService!.addLocationTrigger(
      location,
      onArrive: triggerOnArrive ? (_) => _triggerReminder(reminderId) : null,
      onLeave: triggerOnLeave ? (_) => _triggerReminder(reminderId) : null,
    );

    debugPrint('Added location reminder $reminderId at ${location.name}');
  }

  /// Remove a location-based reminder.
  static void removeLocationReminder(int reminderId, String locationName) {
    _pendingReminders.remove(reminderId);
    _locationService?.removeLocationTrigger(locationName);
    debugPrint('Removed location reminder $reminderId');
  }

  /// Trigger a reminder notification.
  static void _triggerReminder(int reminderId) {
    if (_pendingReminders.contains(reminderId)) {
      // The actual notification would be shown here
      // For now, just log it
      debugPrint('Location trigger: reminder $reminderId triggered');
    }
  }

  /// Check if we're at a mosque location.
  static bool get isAtMosque => _locationService?.isAtMosque ?? false;

  /// Get the current location.
  static Location? get currentLocation => _locationService?.currentLocation;
}
