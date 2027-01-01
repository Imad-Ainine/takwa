import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:takwa/features/islamic_education/data/ask_scholar_models.dart';
import 'package:takwa/features/islamic_education/data/fiqh_topics.dart';
import 'package:takwa/features/islamic_education/data/history_events.dart';
import 'package:takwa/features/islamic_education/data/scholars.dart';
import 'package:takwa/features/islamic_education/data/seerah_events.dart';
import 'package:takwa/features/islamic_education/data/timeline_models.dart';
import 'package:takwa/features/islamic_education/services/ask_scholar_service.dart';
import 'package:takwa/features/islamic_education/services/education_content_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const education = EducationContentService();

  group('Seerah dataset', () {
    test('era ids and event era references are consistent', () {
      final eraIds = [for (final e in kSeerahEras) e.id].toSet();
      for (final event in kSeerahEvents) {
        expect(eraIds.contains(event.eraId), isTrue, reason: event.id);
      }
      expect(eraIds.length, kSeerahEras.length);
    });

    test('events are chronologically sorted and unique', () {
      final years = [for (final e in kSeerahEvents) e.sortYear];
      expect(years, [...years]..sort());
      final ids = [for (final e in kSeerahEvents) e.id];
      expect(ids.toSet().length, ids.length);
      expect(kSeerahEvents.length, greaterThanOrEqualTo(20));
    });

    test('every event is fully bilingual', () {
      for (final e in kSeerahEvents) {
        expect(e.titleEn, isNotEmpty, reason: e.id);
        expect(e.titleAr, isNotEmpty, reason: e.id);
        expect(e.descriptionEn, isNotEmpty, reason: e.id);
        expect(e.descriptionAr, isNotEmpty, reason: e.id);
        expect(e.yearLabelEn, isNotEmpty, reason: e.id);
        expect(e.yearLabelAr, isNotEmpty, reason: e.id);
      }
    });
  });

  group('Islamic history dataset', () {
    test('events reference known eras and are sorted', () {
      final eraIds = [for (final e in kIslamicHistoryEras) e.id].toSet();
      for (final event in kIslamicHistoryEvents) {
        expect(eraIds.contains(event.eraId), isTrue, reason: event.id);
      }
      final years = [for (final e in kIslamicHistoryEvents) e.sortYear];
      // Service output is chronologically sorted even though the dataset
      // is grouped by era (e.g. Andalus entries precede Ottoman ones by era).
      for (final era in kIslamicHistoryEras) {
        final sorted = education.historyEvents(eraId: era.id);
        final eraYears = [for (final e in sorted) e.sortYear];
        expect(eraYears, [...eraYears]..sort(), reason: era.id);
      }
      final allServiceYears = [
        for (final e in education.historyEvents()) e.sortYear,
      ];
      expect(allServiceYears, [...allServiceYears]..sort());
      expect(kIslamicHistoryEvents.length, greaterThanOrEqualTo(12));
    });

    test('era filter composes with the full list', () {
      expect(education.historyEvents(), hasLength(kIslamicHistoryEvents.length));
      for (final era in kIslamicHistoryEras) {
        final filtered = education.historyEvents(eraId: era.id);
        expect(filtered, isNotEmpty, reason: era.id);
        expect(
          filtered.every((e) => e.eraId == era.id),
          isTrue,
          reason: era.id,
        );
      }
    });
  });

  group('Fiqh dataset', () {
    test('topics are unique and complete', () {
      final ids = [for (final t in kFiqhTopics) t.id];
      expect(ids.toSet().length, ids.length);
      expect(kFiqhTopics.length, greaterThanOrEqualTo(8));
      for (final t in kFiqhTopics) {
        expect(t.titleEn, isNotEmpty, reason: t.id);
        expect(t.titleAr, isNotEmpty, reason: t.id);
        expect(t.introEn, isNotEmpty, reason: t.id);
        expect(t.noteEn, isNotEmpty, reason: t.id);
        expect(t.points, isNotEmpty, reason: t.id);
        for (final point in t.points) {
          expect(point.titleEn, isNotEmpty, reason: '${t.id} point');
          expect(point.bodyAr, isNotEmpty, reason: '${t.id} point');
        }
      }
    });

    test('search finds topics by Latin and Arabic keywords', () {
      expect(
        education.searchFiqhTopics('fasting').map((t) => t.id),
        contains('fasting'),
      );
      expect(
        education.searchFiqhTopics('الوضوء').map((t) => t.id),
        contains('purification'),
      );
      expect(education.searchFiqhTopics('zzz-no-match'), isEmpty);
      expect(
        education.searchFiqhTopics(''),
        hasLength(kFiqhTopics.length),
      );
    });

    test('topic lookup by id', () {
      expect(education.fiqhTopicById('zakat')?.titleEn, 'Zakat');
      expect(education.fiqhTopicById('nope'), isNull);
    });
  });

  group('Ask a Scholar', () {
    test('scholar panel and FAQ are populated and bilingual', () {
      expect(kScholars, isNotEmpty);
      for (final s in kScholars) {
        expect(s.nameEn, isNotEmpty, reason: s.id);
        expect(s.nameAr, isNotEmpty, reason: s.id);
      }
      expect(kFaqItems, isNotEmpty);
      for (final item in kFaqItems) {
        expect(item.questionEn, isNotEmpty, reason: item.id);
        expect(item.answerAr, isNotEmpty, reason: item.id);
        expect(scholarCategoryTitle(item.categoryId, false), isNotEmpty, reason: item.id);
      }
    });

    test('question JSON round-trips', () {
      final question = ScholarQuestion(
        id: 'x1',
        question: 'Is it allowed to pray sitting down?',
        name: 'Sara',
        categoryId: 'prayer',
        createdAt: DateTime(2027, 1, 5, 9, 30),
        status: ScholarQuestionStatus.answered,
        answer: 'Yes, when needed.',
      );
      final decoded = ScholarQuestion.decode(
        jsonDecode(jsonEncode(question.toJson())),
      );
      expect(decoded.id, question.id);
      expect(decoded.question, question.question);
      expect(decoded.categoryId, 'prayer');
      expect(decoded.status, ScholarQuestionStatus.answered);
      expect(decoded.answer, 'Yes, when needed.');
      expect(decoded.createdAt, question.createdAt);
    });

    test('service validates, stores, loads, deletes', () async {
      SharedPreferences.setMockInitialValues({});
      final service = await AskScholarService.create();

      expect(
        () => service.submit(
          question: 'short',
          name: '',
          categoryId: 'prayer',
        ),
        throwsArgumentError,
      );

      final stored = await service.submit(
        question: 'What breaks the fast during Ramadan?',
        name: 'Omar',
        categoryId: 'not-real',
      );
      expect(stored.categoryId, 'other');
      expect(stored.status, ScholarQuestionStatus.pending);

      var loaded = service.loadQuestions();
      expect(loaded, hasLength(1));
      expect(loaded.single.question, contains('breaks the fast'));

      await service.markAnswered(stored.id, 'Eating deliberately.');
      loaded = service.loadQuestions();
      expect(loaded.single.status, ScholarQuestionStatus.answered);
      expect(loaded.single.answer, 'Eating deliberately.');

      await service.deleteQuestion(stored.id);
      expect(service.loadQuestions(), isEmpty);
    });
  });

  group('timelineEraTitle', () {
    test('resolves both languages and falls back to the id', () {
      expect(timelineEraTitle('makkah', kSeerahEras, false), 'Makkan Period');
      expect(timelineEraTitle('makkah', kSeerahEras, true), isNotEmpty);
      expect(timelineEraTitle('unknown-era', kSeerahEras, false), 'unknown-era');
    });
  });
}
