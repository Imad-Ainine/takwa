import 'package:flutter_test/flutter_test.dart';
import 'package:takwa/features/advanced_quran/data/quran_corpus.dart';
import 'package:takwa/features/advanced_quran/data/quran_reflections.dart';
import 'package:takwa/features/advanced_quran/services/reflections_service.dart';

void main() {
  const service = ReflectionsService();

  group('kQuranReflections dataset', () {
    test('ids are unique and there is a solid rotation set', () {
      final ids = [for (final r in kQuranReflections) r.id];
      expect(ids.toSet().length, ids.length);
      expect(kQuranReflections.length, greaterThanOrEqualTo(30));
    });

    test('every reflection is fully bilingual with an action', () {
      for (final r in kQuranReflections) {
        expect(r.titleEn, isNotEmpty, reason: r.id);
        expect(r.titleAr, isNotEmpty, reason: r.id);
        expect(r.bodyEn, isNotEmpty, reason: r.id);
        expect(r.bodyAr, isNotEmpty, reason: r.id);
        expect(r.actionEn, isNotEmpty, reason: r.id);
        expect(r.actionAr, isNotEmpty, reason: r.id);
      }
    });

    test('every reflection verse reference exists', () {
      for (final r in kQuranReflections) {
        expect(
          QuranCorpus.isValidRef(r.ref),
          isTrue,
          reason: '${r.id} -> ${r.ref.label}',
        );
      }
    });
  });

  group('ReflectionsService', () {
    test('dayOfYear is calendar based', () {
      expect(ReflectionsService.dayOfYear(DateTime(2027, 1, 1)), 1);
      expect(ReflectionsService.dayOfYear(DateTime(2027, 12, 31)), 365);
      expect(ReflectionsService.dayOfYear(DateTime(2028, 12, 31)), 366);
    });

    test('daily pick is deterministic for a date', () {
      final date = DateTime(2027, 3, 14, 18, 30);
      expect(
        service.reflectionForDate(date).id,
        service.reflectionForDate(date).id,
      );
      expect(
        service.reflectionForDate(DateTime(2027, 3, 14)).id,
        service.reflectionForDate(DateTime(2027, 3, 14, 23, 59)).id,
      );
    });

    test('consecutive offsets walk the cycle', () {
      final base = DateTime(2027, 1, 1);
      final ids = [
        for (var i = 0; i < 5; i++) service.reflectionForOffset(base, i).id,
      ];
      expect(ids.toSet().length, 5);
    });

    test('lookup by id', () {
      final first = kQuranReflections.first;
      expect(service.reflectionById(first.id)?.id, first.id);
      expect(service.reflectionById('nope'), isNull);
    });
  });
}
