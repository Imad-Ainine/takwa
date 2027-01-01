import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:takwa/features/ritual_guides/data/guide_models.dart';
import 'package:takwa/features/ritual_guides/data/hajj_umrah_data.dart';
import 'package:takwa/features/ritual_guides/data/janaza_data.dart';
import 'package:takwa/features/ritual_guides/data/wudu_salah_data.dart';
import 'package:takwa/features/ritual_guides/data/word_by_word_data.dart';
import 'package:takwa/features/ritual_guides/services/ritual_progress_service.dart';

/// Batch 7 datasets must stay internally consistent: bilingual
/// content everywhere (no empty EN/AR), unique step ids, the rites
/// that define each guide present in order, word-by-word ayah
/// counts matching the mushaf for the curated surahs, and progress
/// persistence behaving like the other feature services.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Ritual guides dataset integrity', () {
    test('five guides with the expected ids in hub order', () {
      expect(
        [for (final g in kAllRitualGuides) g.id],
        ['hajj', 'umrah', 'wudu', 'salah', 'janaza'],
      );
    });

    test('every guide and step is fully bilingual', () {
      for (final guide in kAllRitualGuides) {
        expect(guide.titleEn, isNotEmpty, reason: guide.id);
        expect(guide.titleAr, isNotEmpty, reason: guide.id);
        expect(guide.subtitleEn, isNotEmpty, reason: guide.id);
        expect(guide.subtitleAr, isNotEmpty, reason: guide.id);
        expect(guide.steps, isNotEmpty, reason: guide.id);
        for (final step in guide.steps) {
          final where = '${guide.id}/${step.id}';
          expect(step.titleEn, isNotEmpty, reason: where);
          expect(step.titleAr, isNotEmpty, reason: where);
          expect(step.descriptionEn, isNotEmpty, reason: where);
          expect(step.descriptionAr, isNotEmpty, reason: where);
          if (step.duaArabic != null) {
            expect(
              step.duaTransliteration,
              isNotEmpty,
              reason: '$where transliteration',
            );
            expect(
              step.duaTranslationEn,
              isNotEmpty,
              reason: '$where dua translation EN',
            );
            expect(
              step.duaTranslationAr,
              isNotEmpty,
              reason: '$where dua translation AR',
            );
          }
          if (step.tipEn != null) {
            expect(step.tipAr, isNotEmpty, reason: '$where tip AR');
          }
        }
      }
    });

    test('step ids are unique within each guide', () {
      for (final guide in kAllRitualGuides) {
        final ids = [for (final s in guide.steps) s.id];
        expect(
          ids.toSet(),
          hasLength(ids.length),
          reason: guide.id,
        );
      }
    });

    test('no stray Hebrew-block characters in any guide text', () {
      final buffer = StringBuffer();
      for (final guide in kAllRitualGuides) {
        buffer.write(
          '${guide.titleEn}${guide.titleAr}'
          '${guide.subtitleEn}${guide.subtitleAr}',
        );
        for (final step in guide.steps) {
          buffer.write(
            '${step.titleEn}${step.titleAr}'
            '${step.descriptionEn}${step.descriptionAr}'
            '${step.duaArabic ?? ''}${step.tipEn ?? ''}${step.tipAr ?? ''}',
          );
        }
      }
      final offenders = [
        for (final rune in buffer.toString().runes)
          if (rune >= 0x590 && rune <= 0x5FF) rune,
      ];
      expect(offenders, isEmpty);
    });

    test('defining rites of each guide are present', () {
      final hajjIds = [for (final s in kHajjGuide.steps) s.id];
      expect(
        hajjIds,
        containsAll([
          'hajj-ihram',
          'hajj-tarwiyah',
          'hajj-arafah',
          'hajj-muzdalifah',
          'hajj-nahr',
          'hajj-tashreeq',
          'hajj-wada',
        ]),
      );
      // Arafah (Wuquf) must come before Muzdalifah and Nahr.
      expect(
        hajjIds.indexOf('hajj-arafah'),
        lessThan(hajjIds.indexOf('hajj-muzdalifah')),
      );
      expect(
        hajjIds.indexOf('hajj-muzdalifah'),
        lessThan(hajjIds.indexOf('hajj-nahr')),
      );

      final umrahIds = [for (final s in kUmrahGuide.steps) s.id];
      expect(
        umrahIds,
        containsAll(['umrah-ihram', 'umrah-tawaf', 'umrah-sai', 'umrah-release']),
      );
      expect(umrahIds.length, lessThan(hajjIds.length));

      final wuduObligatory = [
        for (final s in kWuduGuide.steps)
          if (s.isObligatory) s.id,
      ];
      expect(
        wuduObligatory,
        containsAll(['wudu-face', 'wudu-forearms', 'wudu-head', 'wudu-feet']),
      );

      final salahIds = [for (final s in kSalahGuide.steps) s.id];
      expect(
        salahIds,
        containsAll([
          'salah-takbir',
          'salah-ruku',
          'salah-sujud',
          'salah-tashahhud',
          'salah-taslim',
        ]),
      );
      expect(salahIds.last, 'salah-taslim');

      final janazaPrayer = kJanazaGuide.stepById('janaza-prayer');
      expect(janazaPrayer, isNotNull);
      expect(janazaPrayer!.duaArabic, contains('اللَّهُمَّ اغْفِرْ'));
    });
  });

  group('Word-by-word dataset', () {
    test('curated surahs with mushaf ayah counts', () {
      expect(
        [for (final s in kWordByWordSurahs) s.number],
        [1, 103, 108, 112, 113, 114],
      );
      final counts = {
        for (final s in kWordByWordSurahs) s.number: s.ayahs.length,
      };
      expect(counts, {1: 7, 103: 3, 108: 3, 112: 4, 113: 5, 114: 6});
    });

    test('ayah numbering is sequential and every word is complete', () {
      for (final surah in kWordByWordSurahs) {
        for (var i = 0; i < surah.ayahs.length; i++) {
          final ayah = surah.ayahs[i];
          final where = '${surah.number}:${ayah.number}';
          expect(ayah.number, i + 1, reason: where);
          expect(ayah.words, isNotEmpty, reason: where);
          expect(ayah.reflectionEn, isNotEmpty, reason: '$where reflection EN');
          expect(ayah.reflectionAr, isNotEmpty, reason: '$where reflection AR');
          for (final word in ayah.words) {
            expect(word.arabic, isNotEmpty, reason: where);
            expect(word.transliteration, isNotEmpty, reason: where);
            expect(word.meaningEn, isNotEmpty, reason: where);
            expect(word.meaningAr, isNotEmpty, reason: where);
          }
        }
      }
    });

    test('spot checks: Fatiha 1:5 word count, Ikhlas close, Nas tail', () {
      final fatiha = kWordByWordSurahs.first;
      expect(fatiha.ayahs[4].words, hasLength(4));
      expect(fatiha.ayahs[4].words.first.arabic, 'إِيَّاكَ');
      expect(fatiha.ayahs[6].words.last.transliteration, 'ad-dallin');

      final ikhlas = kWordByWordSurahs.firstWhere((s) => s.number == 112);
      expect(ikhlas.ayahs.first.words.last.arabic, contains('أَحَد'));

      final nas = kWordByWordSurahs.firstWhere((s) => s.number == 114);
      // Last three ayahs: al-waswas (4 words), yuwaswis (5), minal-jinnati (3).
      expect(nas.ayahs[3].words, hasLength(4));
      expect(nas.ayahs[4].words, hasLength(5));
      expect(nas.ayahs[5].words, hasLength(3));
      expect(nas.ayahs[5].arabicText, contains('وَالنَّاسِ'));
    });
  });

  group('RitualProgressService', () {
    test('toggle, reload across instances, ratio and reset', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = RitualProgressService(prefs);

      expect(service.progressFor('hajj').completedStepIds, isEmpty);

      await service.toggleComplete('hajj', 'hajj-ihram');
      await service.toggleComplete('hajj', 'hajj-arafah');
      await service.setLastStep('hajj', 'hajj-arafah');

      // A fresh service over the same prefs sees the same state.
      final reloaded = RitualProgressService(
        await SharedPreferences.getInstance(),
      );
      final progress = reloaded.progressFor('hajj');
      expect(
        progress.completedStepIds,
        {'hajj-ihram', 'hajj-arafah'},
      );
      expect(progress.lastStepId, 'hajj-arafah');
      expect(progress.isCompleted('hajj-arafah'), isTrue);
      expect(progress.ratioFor(9), closeTo(2 / 9, 0.001));

      await reloaded.toggleComplete('hajj', 'hajj-arafah');
      expect(reloaded.progressFor('hajj').completedStepIds, {
        'hajj-ihram',
      });

      await reloaded.resetGuide('hajj');
      expect(reloaded.progressFor('hajj').completedStepIds, isEmpty);
      expect(reloaded.progressFor('hajj').lastStepId, isNull);
    });

    test('progress is isolated per guide', () async {
      SharedPreferences.setMockInitialValues({});
      final service = await RitualProgressService.create();
      await service.toggleComplete('wudu', 'wudu-face');
      expect(service.progressFor('wudu').isCompleted('wudu-face'), isTrue);
      expect(service.progressFor('salah').completedStepIds, isEmpty);
    });

    test('corrupted storage is tolerated as empty progress', () async {
      SharedPreferences.setMockInitialValues({
        'ritual_progress_v1': 'not-json{{{',
      });
      final service = await RitualProgressService.create();
      expect(service.loadAll(), isEmpty);
      expect(service.progressFor('hajj').completedStepIds, isEmpty);
    });

    test('GuideProgress JSON round-trip', () {
      const progress = GuideProgress(
        completedStepIds: {'a', 'b'},
        lastStepId: 'b',
      );
      final restored = GuideProgress.fromJson(progress.toJson());
      expect(restored.completedStepIds, {'a', 'b'});
      expect(restored.lastStepId, 'b');
    });
  });
}
