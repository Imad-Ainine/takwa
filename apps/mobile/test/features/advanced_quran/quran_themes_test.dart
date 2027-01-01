import 'package:flutter_test/flutter_test.dart';
import 'package:takwa/features/advanced_quran/data/quran_corpus.dart';
import 'package:takwa/features/advanced_quran/data/quran_themes.dart';
import 'package:takwa/features/advanced_quran/services/quran_themes_service.dart';

void main() {
  const service = QuranThemesService();

  group('kQuranThemes dataset', () {
    test('theme ids are unique', () {
      final ids = [for (final t in kQuranThemes) t.id];
      expect(ids.toSet().length, ids.length);
    });

    test('every theme has bilingual text and keywords', () {
      for (final t in kQuranThemes) {
        expect(t.titleEn, isNotEmpty, reason: t.id);
        expect(t.titleAr, isNotEmpty, reason: t.id);
        expect(t.descriptionEn, isNotEmpty, reason: t.id);
        expect(t.descriptionAr, isNotEmpty, reason: t.id);
        expect(t.keywordsEn, isNotEmpty, reason: t.id);
        expect(t.keywordsAr, isNotEmpty, reason: t.id);
        expect(t.refs, isNotEmpty, reason: t.id);
      }
    });

    test('every verse reference points at a verse that exists', () {
      for (final t in kQuranThemes) {
        for (final ref in t.refs) {
          expect(
            QuranCorpus.isValidRef(ref),
            isTrue,
            reason: '${t.id} -> ${ref.label}',
          );
        }
      }
    });

    test('covers the requested core topics', () {
      final ids = [for (final t in kQuranThemes) t.id];
      for (final expected in ['patience', 'gratitude', 'mercy']) {
        expect(ids, contains(expected));
      }
      expect(kQuranThemes.length, greaterThanOrEqualTo(10));
    });
  });

  group('QuranThemesService', () {
    test('lookup by id round-trips', () {
      expect(service.themeById('mercy')?.titleEn, 'Mercy');
      expect(service.themeById('does-not-exist'), isNull);
    });

    test('empty search returns every theme', () {
      expect(service.searchThemes(''), hasLength(kQuranThemes.length));
      expect(service.searchThemes('   '), hasLength(kQuranThemes.length));
    });

    test('search matches Arabic descriptions too', () {
      final hits = service.searchThemes('طمأنينة');
      expect(hits.map((t) => t.id), contains('remembrance'));
    });
  });
}
