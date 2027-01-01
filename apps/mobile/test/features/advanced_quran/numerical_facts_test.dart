import 'package:flutter_test/flutter_test.dart';
import 'package:takwa/features/advanced_quran/data/numerical_facts.dart';
import 'package:takwa/features/advanced_quran/services/numerical_facts_service.dart';

void main() {
  const service = NumericalFactsService();

  group('kNumericalFacts dataset', () {
    test('ids are unique', () {
      final ids = [for (final f in kNumericalFacts) f.id];
      expect(ids.toSet().length, ids.length);
    });

    test('every fact has a headline value and bilingual text', () {
      for (final f in kNumericalFacts) {
        expect(f.value, isNotEmpty, reason: f.id);
        expect(f.titleEn, isNotEmpty, reason: f.id);
        expect(f.titleAr, isNotEmpty, reason: f.id);
        expect(f.descriptionEn, isNotEmpty, reason: f.id);
        expect(f.descriptionAr, isNotEmpty, reason: f.id);
      }
    });

    test('every category id has bilingual labels', () {
      for (final f in kNumericalFacts) {
        expect(
          kNumericalFactCategories.containsKey(f.categoryId),
          isTrue,
          reason: f.id,
        );
      }
    });

    test('headline structural counts are the well-known figures', () {
      final byId = {for (final f in kNumericalFacts) f.id: f};
      expect(byId['surahs-114']?.value, '114');
      expect(byId['verses-6236']?.value, '6,236');
      expect(byId['ajza-30']?.value, '30');
      expect(byId['longest-surah']?.value, '286');
      expect(byId['shortest-surah']?.value, '3');
    });
  });

  group('NumericalFactsService', () {
    test('category filter partitions the dataset', () {
      var total = 0;
      for (final id in service.categoryIds()) {
        total += service.factsForCategory(id).length;
      }
      expect(total, kNumericalFacts.length);
      expect(service.factsForCategory(null), hasLength(kNumericalFacts.length));
      expect(service.factsForCategory(''), hasLength(kNumericalFacts.length));
    });

    test('lookup by id', () {
      expect(service.factById('ajza-30')?.value, '30');
      expect(service.factById('nope'), isNull);
    });
  });
}
