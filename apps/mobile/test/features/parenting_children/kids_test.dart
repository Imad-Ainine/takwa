import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:takwa/features/parenting_children/data/family_prayer_models.dart';
import 'package:takwa/features/parenting_children/data/kids_badges.dart';
import 'package:takwa/features/parenting_children/data/kids_stories.dart';
import 'package:takwa/features/parenting_children/data/namaz_steps.dart';
import 'package:takwa/features/parenting_children/data/quiz_questions.dart';
import 'package:takwa/features/parenting_children/services/family_prayer_service.dart';
import 'package:takwa/features/parenting_children/services/kids_game_service.dart';
import 'package:takwa/features/parenting_children/services/kids_rewards_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Kids stories dataset', () {
    test('unique ids, enough pages, fully bilingual', () {
      final ids = [for (final s in kKidsStories) s.id];
      expect(ids.toSet().length, ids.length);
      expect(kKidsStories.length, greaterThanOrEqualTo(5));
      for (final story in kKidsStories) {
        expect(story.titleEn, isNotEmpty, reason: story.id);
        expect(story.titleAr, isNotEmpty, reason: story.id);
        expect(story.pages.length, greaterThanOrEqualTo(4), reason: story.id);
        for (final page in story.pages) {
          expect(page.textEn, isNotEmpty, reason: story.id);
          expect(page.textAr, isNotEmpty, reason: story.id);
        }
      }
    });
  });

  group('Quiz dataset', () {
    test('unique ids, 4 parallel options, valid correct index', () {
      final ids = [for (final q in kQuizQuestions) q.id];
      expect(ids.toSet().length, ids.length);
      for (final q in kQuizQuestions) {
        expect(q.questionEn, isNotEmpty, reason: q.id);
        expect(q.questionAr, isNotEmpty, reason: q.id);
        expect(q.optionsEn.length, q.optionsAr.length, reason: q.id);
        expect(q.optionsEn.length, 4, reason: q.id);
        expect(
          q.correctIndex,
          inInclusiveRange(0, q.optionsEn.length - 1),
          reason: q.id,
        );
      }
    });

    test('every category has at least 5 questions', () {
      for (final category in QuizCategory.values) {
        final count = kQuizQuestions
            .where((q) => q.category == category)
            .length;
        expect(count, greaterThanOrEqualTo(5), reason: '$category');
      }
    });
  });

  group('Badge catalog integrity', () {
    test('ids unique and every awarded badge id exists', () {
      final ids = [for (final b in kKidsBadges) b.id];
      expect(ids.toSet().length, ids.length);
      for (final awarded in [
        'story-star',
        'story-hero',
        'quiz-whiz',
        'super-player',
        'salah-star',
        'prayer-champion',
      ]) {
        expect(ids, contains(awarded), reason: awarded);
      }
    });
  });

  group('KidsGameService', () {
    const game = KidsGameService();

    test('buildRound returns a category-only, unique, full round', () {
      final round = game.buildRound(QuizCategory.quran, seed: 42);
      expect(round, hasLength(KidsGameService.roundSize));
      expect(round.every((q) => q.category == QuizCategory.quran), isTrue);
      expect(round.map((q) => q.id).toSet(), hasLength(round.length));
    });

    test('same seed reproduces the same round', () {
      final a = game.buildRound(QuizCategory.prophets, seed: 7);
      final b = game.buildRound(QuizCategory.prophets, seed: 7);
      expect(a.map((q) => q.id), b.map((q) => q.id));
    });

    test('scoreRound counts only correct answers', () {
      final round = game.buildRound(QuizCategory.salah, seed: 1);
      final perfect = [for (final q in round) q.correctIndex];
      expect(game.scoreRound(round, perfect), round.length);
      final allWrong = [
        for (final q in round) (q.correctIndex + 1) % q.optionsEn.length,
      ];
      expect(game.scoreRound(round, allWrong), 0);
      expect(game.isCorrect(round.first, round.first.correctIndex), isTrue);
    });
  });

  group('Namaz steps dataset', () {
    test('wudu steps come before salah steps, all bilingual', () {
      expect(kNamazSteps.length, greaterThanOrEqualTo(12));
      final phases = [for (final s in kNamazSteps) s.phase];
      final firstSalah = phases.indexOf(NamazPhase.salah);
      expect(firstSalah, greaterThan(0));
      expect(phases.sublist(firstSalah).every((p) => p == NamazPhase.salah), isTrue);
      expect(phases.sublist(0, firstSalah).every((p) => p == NamazPhase.wudu), isTrue);
      final ids = [for (final s in kNamazSteps) s.id];
      expect(ids.toSet().length, ids.length);
      for (final s in kNamazSteps) {
        expect(s.titleEn, isNotEmpty, reason: s.id);
        expect(s.descriptionAr, isNotEmpty, reason: s.id);
      }
    });
  });

  group('KidsRewardsService (local store)', () {
    test('stories: stars once per story, badges at 1 and 3 stories', () async {
      SharedPreferences.setMockInitialValues({});
      final service = await KidsRewardsService.create();

      expect(service.load().stars, 0);

      final first = await service.markStoryFinished('yunus-fish');
      expect(first.starsGranted, KidsRewardsService.storyStars);
      expect(first.newBadges, contains('story-star'));
      expect(service.load().stars, KidsRewardsService.storyStars);

      final repeat = await service.markStoryFinished('yunus-fish');
      expect(repeat.starsGranted, 0);
      expect(service.load().stars, KidsRewardsService.storyStars);

      await service.markStoryFinished('musa-sea');
      final third = await service.markStoryFinished('nuh-ark');
      expect(third.newBadges, contains('story-hero'));
      expect(service.load().finishedStories, hasLength(3));
    });

    test('game: stars per correct answer, perfect-round badge', () async {
      SharedPreferences.setMockInitialValues({});
      final service = await KidsRewardsService.create();

      final normal = await service.recordGameResult(correct: 3, total: 5);
      expect(normal.starsGranted, 3);
      expect(normal.newBadges, contains('super-player'));
      expect(normal.newBadges, isNot(contains('quiz-whiz')));

      final perfect = await service.recordGameResult(correct: 5, total: 5);
      expect(perfect.starsGranted, 5);
      expect(perfect.newBadges, contains('quiz-whiz'));
      expect(service.load().stars, 8);
    });

    test('namaz + family prayer badges grant stars only once', () async {
      SharedPreferences.setMockInitialValues({});
      final service = await KidsRewardsService.create();

      final namaz1 = await service.recordNamazComplete();
      expect(namaz1.starsGranted, KidsRewardsService.namazStars);
      expect(namaz1.newBadges, contains('salah-star'));
      final namaz2 = await service.recordNamazComplete();
      expect(namaz2.starsGranted, 0);

      final prayer1 = await service.recordFamilyPrayerComplete();
      expect(prayer1.starsGranted, KidsRewardsService.prayerChampionStars);
      final prayer2 = await service.recordFamilyPrayerComplete();
      expect(prayer2.starsGranted, 0);
      expect(prayer2.newBadges, isEmpty);

      expect(
        service.load().stars,
        KidsRewardsService.namazStars + KidsRewardsService.prayerChampionStars,
      );
    });
  });

  group('FamilyPrayerService (local store)', () {
    test('members and check-offs persist; removal purges checks', () async {
      SharedPreferences.setMockInitialValues({});
      final service = await FamilyPrayerService.create();

      var data = service.load();
      expect(data.members, isEmpty);

      data = await service.addMember('Yusuf');
      expect(data.members.single.name, 'Yusuf');
      final memberId = data.members.single.id;
      final day = familyPrayerDayKey(DateTime(2027, 3, 3));

      data = await service.toggle(
        memberId: memberId,
        prayerKey: 'fajr',
        dateKey: day,
      );
      expect(data.isChecked(day, memberId, 'fajr'), isTrue);
      expect(data.countFor(day, memberId), 1);

      // Persisted across instances over the same prefs.
      final reloaded = service.load();
      expect(reloaded.isChecked(day, memberId, 'fajr'), isTrue);
      expect(reloaded.members.single.name, 'Yusuf');

      data = await service.toggle(
        memberId: memberId,
        prayerKey: 'fajr',
        dateKey: day,
      );
      expect(data.isChecked(day, memberId, 'fajr'), isFalse);

      data = await service.removeMember(memberId);
      expect(data.members, isEmpty);
      expect(data.checks[day]?[memberId], isNull);
      expect(kFamilyPrayerKeys, hasLength(5));
    });
  });
}
