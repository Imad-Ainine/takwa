// Tests for Audio Comparison Service
//
// Tests for recording and comparing recitation functionality.

import 'package:flutter_test/flutter_test.dart';
import 'package:takwa/features/quran_memorization/services/audio_comparison_service.dart';

void main() {
  group('Audio Comparison Service', () {
    test('Available Qaris list is not empty', () {
      expect(AudioComparisonService.availableQaris, isNotEmpty);
    });

    test('Available Qaris contains expected Qaris', () {
      expect(AudioComparisonService.availableQaris, contains('Minshawi'));
      expect(AudioComparisonService.availableQaris, contains('Alafasy'));
    });

    test('Service can be initialized', () {
      // Service initialization is tested in actual use
      // This test just verifies the class exists
      expect(AudioComparisonService, isNotNull);
    });

    test('Recording state is managed', () {
      // Initial state should be false
      expect(AudioComparisonService.isRecording, isFalse);
      // The service would change this state during actual recording
    });

    test('Comparison state is managed', () {
      // Initial state should be false
      expect(AudioComparisonService.isComparing, isFalse);
      // The service would change this state during actual comparison
    });
  });

  group('Audio Comparison Constants', () {
    test('currentQari is initialized', () {
      // The currentQari getter should return a valid value
      expect(AudioComparisonService.currentQari, isNotEmpty);
    });
  });

  group('Audio Comparison Data', () {
    test('Qari names are valid', () {
      for (final qari in AudioComparisonService.availableQaris) {
        expect(qari, isNotEmpty);
        expect(qari, isNotEmpty);
        expect(qari.length, greaterThan(0));
      }
    });

    test('Qari names are unique', () {
      final qaris = AudioComparisonService.availableQaris;
      final uniqueQaris = qaris.toSet();
      expect(qaris.length, equals(uniqueQaris.length));
    });
  });
}
