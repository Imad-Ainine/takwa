import 'package:flutter_test/flutter_test.dart';
import 'package:takwa/features/settings/data/user_preferences.dart';

void main() {
  group('UserPreferences.soundForPrayer', () {
    test('falls back to the global sound when no override exists', () {
      final prefs = UserPreferences();
      expect(prefs.soundForPrayer('fajr'), 'Adhan-Makkah.mp3');
      expect(prefs.soundForPrayer(null), 'Adhan-Makkah.mp3');
      expect(prefs.soundForPrayer('sunrise'), 'Adhan-Makkah.mp3');
    });

    test('returns the per-prayer override when set', () {
      final prefs = UserPreferences(
        prayerAdhanSounds: const {'fajr': 'Minshawi.mp3'},
      );
      expect(prefs.soundForPrayer('Fajr'), 'Minshawi.mp3');
      expect(prefs.soundForPrayer('فجر'), 'Minshawi.mp3');
      expect(prefs.soundForPrayer('isha'), 'Adhan-Makkah.mp3');
    });

    test('jumuah reuses the dhuhr override', () {
      final prefs = UserPreferences(
        prayerAdhanSounds: const {'dhuhr': 'Hafez.mp3'},
      );
      expect(prefs.soundForPrayer('Jumuah'), 'Hafez.mp3');
      expect(prefs.soundForPrayer('جمعة'), 'Hafez.mp3');
    });
  });

  group('UserPreferences.withPrayerSound', () {
    test('sets and clears overrides without mutating the original', () {
      final base = UserPreferences();
      final withFajr = base.withPrayerSound('fajr', 'Saber.mp3');
      expect(withFajr.prayerAdhanSounds, {'fajr': 'Saber.mp3'});
      expect(base.prayerAdhanSounds, isEmpty);

      final cleared = withFajr.withPrayerSound('fajr', null);
      expect(cleared.prayerAdhanSounds, isEmpty);
    });
  });

  group('UserPreferences prayer sounds persistence', () {
    test('round-trips through toMap/fromMap', () {
      final prefs = UserPreferences(
        prayerAdhanSounds: const {'maghrib': 'Al-Hussaini.mp3'},
      );
      final restored = UserPreferences.fromMap(prefs.toMap());
      expect(restored.prayerAdhanSounds, {'maghrib': 'Al-Hussaini.mp3'});
    });

    test('fromMap parses the JSON string the settings store writes', () {
      final restored = UserPreferences.fromMap(const {
        'adhan_sounds_by_prayer': '{"fajr":"Minshawi.mp3"}',
      });
      expect(restored.soundForPrayer('fajr'), 'Minshawi.mp3');
    });

    test('fromMap tolerates missing or garbage values', () {
      expect(UserPreferences.fromMap(const {}).prayerAdhanSounds, isEmpty);
      expect(
        UserPreferences.fromMap(const {
          'adhan_sounds_by_prayer': 'not json',
        }).prayerAdhanSounds,
        isEmpty,
      );
    });
  });
}
