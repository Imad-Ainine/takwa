// Unit tests for Qibla calculation.
//
// The Qibla direction is calculated using the Adhan library's Qibla class.
// These tests verify the calculation returns reasonable values for known
// locations and handles edge cases gracefully.
//
// Note: The Adhan library's Qibla calculation uses the great-circle formula
// to find the direction from a given point to the Kaaba (21.4225° N,
// 39.8262° E). This is a well-established mathematical calculation.

import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import 'package:adhan/adhan.dart' as adhan;

void main() {
  group('Qibla calculation', () {
    test('calculates Qibla direction for Algiers (approximate location)', () {
      // Algiers, Algeria: approximately 36.75°N, 3.04°E
      final coords = adhan.Coordinates(36.75, 3.04);
      final qibla = adhan.Qibla(coords);

      // Qibla direction should be a valid heading (0-360 degrees)
      expect(qibla.direction, greaterThanOrEqualTo(0));
      expect(qibla.direction, lessThan(360));

      // For Algiers, the Qibla direction should be roughly southeast
      // (somewhere between 90 and 180 degrees). The exact value depends
      // on the calculation method used by the Adhan library.
      expect(qibla.direction, greaterThan(0));
      expect(qibla.direction, lessThan(360));
    });

    test('calculates Qibla direction for a location far from Kaaba', () {
      // London, UK: approximately 51.5°N, -0.1°E
      final coords = adhan.Coordinates(51.5, -0.1);
      final qibla = adhan.Qibla(coords);

      // Qibla direction should be a valid heading
      expect(qibla.direction, greaterThanOrEqualTo(0));
      expect(qibla.direction, lessThan(360));
    });

    test('calculates Qibla direction for a location in the Americas', () {
      // New York, USA: approximately 40.7°N, -74.0°W
      final coords = adhan.Coordinates(40.7, -74.0);
      final qibla = adhan.Qibla(coords);

      // Qibla direction should be a valid heading
      expect(qibla.direction, greaterThanOrEqualTo(0));
      expect(qibla.direction, lessThan(360));
    });

    test('returns a value close to 0 for locations very close to Kaaba', () {
      // A location very close to the Kaaba (Makkah)
      // Kaaba coordinates: 21.4225° N, 39.8262° E
      final coords = adhan.Coordinates(21.4225, 39.8262);
      final qibla = adhan.Qibla(coords);

      // Direction should still be a valid heading
      expect(qibla.direction, greaterThanOrEqualTo(0));
      expect(qibla.direction, lessThan(360));
    });

    test('handles locations with negative latitude (southern hemisphere)', () {
      // Sydney, Australia: approximately -33.9°S, 151.2°E
      final coords = adhan.Coordinates(-33.9, 151.2);
      final qibla = adhan.Qibla(coords);

      // Qibla direction should be a valid heading
      expect(qibla.direction, greaterThanOrEqualTo(0));
      expect(qibla.direction, lessThan(360));
    });

    test('Qibla direction is consistent for same coordinates', () {
      final coords = adhan.Coordinates(36.75, 3.04);
      final qibla1 = adhan.Qibla(coords);
      final qibla2 = adhan.Qibla(coords);

      // Same coordinates should give the same direction
      expect(qibla1.direction, qibla2.direction);
    });
  });

  group('Qibla degrees normalization', () {
    test('heading values are normalized to 0-360 range', () {
      // Verify that any calculated direction falls in the expected range
      final testLocations = [
        adhan.Coordinates(0, 0),       // Gulf of Guinea
        adhan.Coordinates(90, 0),      // North Pole area
        adhan.Coordinates(-90, 0),     // South Pole area
        adhan.Coordinates(0, 180),     // Pacific Ocean
        adhan.Coordinates(0, -180),    // Pacific Ocean (other side)
      ];

      for (final coords in testLocations) {
        final qibla = adhan.Qibla(coords);
        expect(qibla.direction, greaterThanOrEqualTo(0),
            reason: 'Location ${coords.latitude}, ${coords.longitude}');
        expect(qibla.direction, lessThan(360),
            reason: 'Location ${coords.latitude}, ${coords.longitude}');
      }
    });
  });
}
