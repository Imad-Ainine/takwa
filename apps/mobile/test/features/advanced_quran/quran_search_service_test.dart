import 'package:flutter_test/flutter_test.dart';
import 'package:takwa/features/advanced_quran/data/verse_models.dart';
import 'package:takwa/features/advanced_quran/services/quran_search_service.dart';

const _fakeCorpus = <VerseText>[
  VerseText(
    ref: VerseRef(surah: 2, ayah: 255),
    text: 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ',
    page: 42,
    uqNumber: 262,
  ),
  VerseText(
    ref: VerseRef(surah: 94, ayah: 6),
    text: 'إِنَّ مَعَ الْعُسْرِ يُسْرًا',
    page: 596,
    uqNumber: 6150,
  ),
  VerseText(
    ref: VerseRef(surah: 2, ayah: 152),
    text: 'فَاذْكُرُونِي أَذْكُرْكُمْ وَاشْكُرُوا لِي',
    page: 23,
    uqNumber: 159,
  ),
];

void main() {
  final service = QuranSearchService(corpus: _fakeCorpus);

  group('normalizeSearchText', () {
    test('strips diacritics so vocalized and plain text match', () {
      expect(normalizeSearchText('اللَّه'), 'الله');
      expect(normalizeSearchText('يُسْرًا'), 'يسرا');
    });

    test('unifies alef forms and ة/ى', () {
      expect(normalizeSearchText('إِنَّ'), 'ان');
      expect(normalizeSearchText('مدرسة'), 'مدرسه');
      expect(normalizeSearchText('على'), 'علي');
    });

    test('lowercases Latin and drops hyphens', () {
      expect(normalizeSearchText('Al-Baqarah'), 'albaqarah');
    });
  });

  group('searchVerses', () {
    test('finds a verse by an undiacritized keyword', () {
      final hits = service.searchVerses('يسرا');
      expect(hits.map((v) => v.ref.label), ['94:6']);
    });

    test('finds a verse by a vocalized keyword', () {
      final hits = service.searchVerses('الْحَيُّ');
      expect(hits.map((v) => v.ref.label), ['2:255']);
    });

    test('a surah:ayah reference jumps to that exact verse', () {
      final hits = service.searchVerses('2:255');
      expect(hits.single.ref, const VerseRef(surah: 2, ayah: 255));
    });

    test('empty and unmatched queries return nothing', () {
      expect(service.searchVerses(''), isEmpty);
      expect(service.searchVerses('zzz'), isEmpty);
    });
  });

  group('searchSurahs', () {
    test('matches English names with or without hyphen', () {
      expect(service.searchSurahs('baqarah').map((s) => s.number), [2]);
      expect(service.searchSurahs('Al-Baqarah').map((s) => s.number), [2]);
    });

    test('matches Arabic names', () {
      expect(service.searchSurahs('النساء').map((s) => s.number), [4]);
      expect(service.searchSurahs('يس').map((s) => s.number), [36]);
    });

    test('matches by surah number', () {
      expect(service.searchSurahs('112').map((s) => s.number), [112]);
    });
  });

  group('searchThemes', () {
    test('finds a theme by English title keyword', () {
      final hits = service.searchThemes('patience');
      expect(hits.map((t) => t.id), contains('patience'));
    });

    test('finds a theme by Arabic keyword', () {
      final hits = service.searchThemes('الشكر');
      expect(hits.map((t) => t.id), contains('gratitude'));
    });

    test('finds a theme by transliterated keyword', () {
      final hits = service.searchThemes('tawakkul');
      expect(hits.map((t) => t.id), contains('trust'));
    });
  });
}
