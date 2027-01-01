import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:takwa/features/family_accountability/data/challenge_models.dart';
import 'package:takwa/features/family_accountability/data/challenges_catalog.dart';
import 'package:takwa/features/family_accountability/services/challenges_service.dart';
import 'package:takwa/features/islamic_education/data/ask_scholar_models.dart';
import 'package:takwa/features/islamic_education/data/scholars.dart';
import 'package:takwa/features/islamic_education/services/ask_scholar_service.dart';
import 'package:takwa/features/mosque_community/data/mosque_models.dart';
import 'package:takwa/features/mosque_community/services/mosque_reviews_service.dart';
import 'package:takwa/features/mosque_community/services/volunteer_service.dart';

import '../../support/fake_supabase_service.dart';

/// The batch that took Ask-a-Scholar, mosque reviews + volunteer
/// applications, and circle challenge sharing from local-first to
/// synced: services keep their on-device outbox behavior and treat
/// every remote failure as "stay local", while successful pushes
/// swap local ids for server ids and pulls merge server state
/// (scholar answers, community reviews, applications, circle
/// progress) over the top.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<SharedPreferences> prefs() async {
    SharedPreferences.setMockInitialValues({});
    return SharedPreferences.getInstance();
  }

  group('AskScholarService sync', () {
    test('submit swaps in the server id when the push succeeds', () async {
      String? pushedQuestion;
      final service = AskScholarService(
        await prefs(),
        remoteSubmit: ({required question, name, required categoryId}) async {
          pushedQuestion = question;
          return 'server-uuid-1';
        },
      );

      final created = await service.submit(
        question: '  Does chewing gum break wudu?  ',
        categoryId: 'prayer',
      );

      expect(pushedQuestion, 'Does chewing gum break wudu?');
      expect(created.id, 'server-uuid-1');
      expect(service.loadQuestions().single.id, 'server-uuid-1');
      expect(service.loadQuestions().single.status, ScholarQuestionStatus.pending);
    });

    test('submit keeps the local outbox copy when the push fails', () async {
      final service = AskScholarService(
        await prefs(),
        remoteSubmit: ({required question, name, required categoryId}) async {
          throw Exception('offline');
        },
      );

      final created = await service.submit(
        question: 'How many rakats is Maghrib?',
        categoryId: 'prayer',
      );

      expect(created.id, isNot('server-uuid-1'));
      expect(service.loadQuestions(), hasLength(1));
      expect(service.loadQuestions().single.question, 'How many rakats is Maghrib?');
    });

    test('syncQuestions merges answers and retains unsynced locals', () async {
      final localOnly = AskScholarService(await prefs());
      await localOnly.submit(
        question: 'Is witr obligatory or sunnah?',
        categoryId: 'prayer',
      );

      final service = AskScholarService(
        await prefs(),
        remoteFetchMine: () async => [
          {
            'id': 'srv-answered',
            'question': 'Does zakat apply to a car?',
            'name': null,
            'category_id': 'zakat',
            'status': 'answered',
            'answer': 'No, personal cars are exempt.',
            'scholar_id': 'omar-farouk',
            'created_at': '2026-09-30T10:00:00.000Z',
          },
        ],
      );
      // Seed the same prefs with the local question from above.
      final seeded = service.loadQuestions();
      expect(seeded, isEmpty);

      final merged = await service.syncQuestions();
      expect(merged, hasLength(1));
      expect(merged.single.status, ScholarQuestionStatus.answered);
      expect(merged.single.answer, 'No, personal cars are exempt.');
      expect(merged.single.scholarId, 'omar-farouk');

      // Now with a genuinely unsynced local entry in the same store:
      await service.submit(
        question: 'Can I pray sitting if standing is hard?',
        categoryId: 'prayer',
      );
      final merged2 = await service.syncQuestions();
      expect(merged2, hasLength(2));
      expect(
        merged2.map((q) => q.question),
        containsAll([
          'Does zakat apply to a car?',
          'Can I pray sitting if standing is hard?',
        ]),
      );
    });

    test('fetchScholars prefers server rows, falls back to bundled', () async {
      final offline = AskScholarService(
        await prefs(),
        remoteFetchScholars: () async => throw Exception('offline'),
      );
      expect(await offline.fetchScholars(), kScholars);

      final online = AskScholarService(
        await prefs(),
        remoteFetchScholars: () async => [
          {
            'id': 'live-scholar',
            'name_en': 'Dr. Live',
            'name_ar': 'د. حي',
            'specialization_en': 'Fiqh',
            'specialization_ar': 'فقه',
            'affiliation_en': 'Somewhere',
            'affiliation_ar': 'مكان',
            'verified': true,
          },
        ],
      );
      final scholars = await online.fetchScholars();
      expect(scholars, hasLength(1));
      expect(scholars.single.id, 'live-scholar');
      expect(scholars.single.nameEn, 'Dr. Live');
    });

    test('deleteQuestion removes locally and remotely', () async {
      String? deletedId;
      final service = AskScholarService(
        await prefs(),
        remoteDelete: (id) async => deletedId = id,
      );
      final created = await service.submit(
        question: 'What breaks a fast besides food?',
        categoryId: 'fasting',
      );
      await service.deleteQuestion(created.id);
      expect(deletedId, created.id);
      expect(service.loadQuestions(), isEmpty);
    });

    test('server row mapping covers status, answer and dates', () {
      final q = ScholarQuestion.fromServerRow({
        'id': 'q1',
        'question': 'Any question here?',
        'name': 'Sara',
        'category_id': 'family',
        'status': 'answered',
        'answer': 'Yes.',
        'scholar_id': 'fatima-zahra',
        'created_at': '2026-09-29T08:30:00.000Z',
      });
      expect(q.categoryId, 'family');
      expect(q.status, ScholarQuestionStatus.answered);
      expect(q.createdAt.year, 2026);
      expect(q.createdAt.month, 9);
    });
  });

  group('MosqueReviewsService sync', () {
    test('addReview swaps in the server id on push success', () async {
      final service = MosqueReviewsService(
        await prefs(),
        remoteAdd:
            ({required mosqueId, required authorName, required rating, required textEn, required textAr}) async =>
                {'id': 'srv-review-1'},
      );

      final review = await service.addReview(
        mosqueId: 'al-noor',
        authorName: 'Imad',
        rating: 5,
        textEn: 'Welcoming community.',
      );

      expect(review.id, 'srv-review-1');
      expect(service.loadMine().single.id, 'srv-review-1');
    });

    test('addReview keeps the local copy when the push fails', () async {
      final service = MosqueReviewsService(
        await prefs(),
        remoteAdd:
            ({required mosqueId, required authorName, required rating, required textEn, required textAr}) async =>
                throw Exception('offline'),
      );

      final review = await service.addReview(
        mosqueId: 'al-noor',
        authorName: 'Imad',
        rating: 4,
        textEn: 'Quiet and clean.',
      );

      expect(review.id, startsWith('mine-'));
      expect(service.reviewsFor('al-noor').last.textEn, 'Quiet and clean.');
    });

    test('fetchReviewsFor merges server rows without duplicating mine', () async {
      final service = MosqueReviewsService(
        await prefs(),
        currentUserId: () => 'me-1',
        remoteAdd:
            ({required mosqueId, required authorName, required rating, required textEn, required textAr}) async =>
                {'id': 'srv-mine'},
        remoteFetch: (mosqueId) async => [
          {
            'id': 'srv-mine',
            'mosque_id': 'al-noor',
            'user_id': 'me-1',
            'author_name': 'Imad',
            'rating': 5,
            'text_en': 'My synced review',
            'text_ar': '',
            'created_at': '2026-09-30T10:00:00.000Z',
          },
          {
            'id': 'srv-other',
            'mosque_id': 'al-noor',
            'user_id': 'someone-else',
            'author_name': 'Sara',
            'rating': 4,
            'text_en': 'Peaceful.',
            'text_ar': '',
            'created_at': '2026-09-29T10:00:00.000Z',
          },
        ],
      );
      await service.addReview(
        mosqueId: 'al-noor',
        authorName: 'Imad',
        rating: 5,
        textEn: 'My synced review',
      );

      final merged = await service.fetchReviewsFor('al-noor');
      final syncedMine = [
        for (final r in merged)
          if (r.textEn == 'My synced review') r,
      ];
      // addReview swapped the local id to srv-mine on push, so the
      // merge surfaces the review exactly once (the server copy).
      expect(syncedMine, hasLength(1));
      expect(syncedMine.single.isMine, isTrue);
      expect(merged.firstWhere((r) => r.id == 'srv-other').isMine, isFalse);
    });

    test('fetchReviewsFor falls back to local-only on failure', () async {
      final service = MosqueReviewsService(
        await prefs(),
        remoteFetch: (mosqueId) async => throw Exception('offline'),
      );
      await service.addReview(
        mosqueId: 'al-noor',
        authorName: 'Imad',
        rating: 4,
        textEn: 'Added offline.',
      );
      final fetched = await service.fetchReviewsFor('al-noor');
      final local = service.reviewsFor('al-noor');
      expect(fetched, hasLength(local.length));
      expect(
        [for (final r in fetched) r.textEn],
        [for (final r in local) r.textEn],
      );
    });

    test('fromServerRow derives daysAgo from created_at', () {
      final review = MosqueReview.fromServerRow(
        {
          'id': 'r1',
          'mosque_id': 'al-noor',
          'author_name': 'Sara',
          'rating': 5,
          'text_en': 'Lovely.',
          'text_ar': '',
          'created_at': '2026-09-28T12:00:00.000Z',
        },
        now: DateTime.utc(2026, 10, 1, 12),
      );
      expect(review.daysAgo, 3);
      expect(review.rating, 5);
    });
  });

  group('VolunteerService sync', () {
    test('apply resolves the mosque from the bundled need and pushes', () async {
      String? pushedNeed;
      String? pushedMosque;
      final service = VolunteerService(
        await prefs(),
        remoteApply: ({required needId, required mosqueId}) async {
          pushedNeed = needId;
          pushedMosque = mosqueId;
        },
      );

      await service.apply('v-noor-welcome');

      expect(service.isApplied('v-noor-welcome'), isTrue);
      expect(pushedNeed, 'v-noor-welcome');
      expect(pushedMosque, 'al-noor');
    });

    test('apply failure keeps the local application', () async {
      final service = VolunteerService(
        await prefs(),
        remoteApply: ({required needId, required mosqueId}) async {
          throw Exception('offline');
        },
      );
      await service.apply('v-noor-welcome');
      expect(service.isApplied('v-noor-welcome'), isTrue);
    });

    test('syncApplications unions server rows; cancel pushes delete', () async {
      String? cancelled;
      final service = VolunteerService(
        await prefs(),
        remoteFetchMine: () async => [
          {
            'need_id': 'v-noor-audio',
            'mosque_id': 'al-noor',
            'status': 'pending',
            'created_at': '2026-09-30T09:00:00.000Z',
          },
        ],
        remoteCancel: (needId) async => cancelled = needId,
      );

      final applied = await service.syncApplications();
      expect(applied, contains('v-noor-audio'));

      await service.cancel('v-noor-audio');
      expect(cancelled, 'v-noor-audio');
      expect(service.isApplied('v-noor-audio'), isFalse);
    });
  });

  group('ChallengesService circle sync', () {
    test('circle join + check-in sync; personal join does not', () async {
      final synced = <ChallengeParticipation>[];
      final service = ChallengesService(
        await prefs(),
        remoteSync: (p) async => synced.add(p),
      );
      final item = kChallengesCatalog.first;

      final personal = await service.join(item);
      expect(personal.circleId, isNull);
      expect(synced, isEmpty);

      final circleJoin = await service.join(item, circleId: 'circle-9');
      expect(circleJoin.circleId, 'circle-9');
      expect(synced, hasLength(1));
      expect(synced.single.circleId, 'circle-9');

      final checkedIn = await service.checkInToday(item.id);
      expect(checkedIn, isNotNull);
      expect(checkedIn!.completedDays, 1);
      expect(synced, hasLength(2));
      expect(synced.last.completedDays, 1);

      expect(service.participationFor(item.id)?.circleId, 'circle-9');
    });

    test('leave deletes the remote circle row', () async {
      String? deletedCircle;
      String? deletedChallenge;
      final service = ChallengesService(
        await prefs(),
        remoteDelete: (circleId, challengeId) async {
          deletedCircle = circleId;
          deletedChallenge = challengeId;
        },
      );
      final item = kChallengesCatalog.first;
      await service.join(item, circleId: 'circle-9');
      await service.leave(item.id);

      expect(deletedCircle, 'circle-9');
      expect(deletedChallenge, item.id);
      expect(service.participationFor(item.id), isNull);
    });

    test('fetchCircleProgress maps, flags today, sorts by progress', () async {
      final today = challengeDayKey(DateTime.now());
      final service = ChallengesService(
        await prefs(),
        remoteFetchCircle: (circleId, challengeId) async => [
          {
            'circle_id': 'circle-9',
            'user_id': 'u-slow',
            'challenge_id': challengeId,
            'display_name': 'Slow',
            'duration_days': 7,
            'joined_at': '2026-09-29',
            'check_in_days': ['2026-09-29'],
          },
          {
            'circle_id': 'circle-9',
            'user_id': 'u-fast',
            'challenge_id': challengeId,
            'display_name': 'Fast',
            'duration_days': 7,
            'joined_at': '2026-09-25',
            'check_in_days': ['2026-09-25', '2026-09-26', today],
          },
        ],
      );

      final progress = await service.fetchCircleProgress(
        'circle-9',
        kChallengesCatalog.first.id,
      );

      expect(progress, hasLength(2));
      expect(progress.first.displayName, 'Fast');
      expect(progress.first.completedDays, 3);
      expect(progress.first.checkedInToday, isTrue);
      expect(progress.last.checkedInToday, isFalse);
      expect(progress.first.progress, closeTo(3 / 7, 0.001));
    });

    test('fetchCircleProgress is empty when unwired or failing', () async {
      final unwired = ChallengesService(await prefs());
      expect(
        await unwired.fetchCircleProgress('c', kChallengesCatalog.first.id),
        isEmpty,
      );

      final failing = ChallengesService(
        await prefs(),
        remoteFetchCircle: (a, b) async => throw Exception('offline'),
      );
      expect(
        await failing.fetchCircleProgress('c', kChallengesCatalog.first.id),
        isEmpty,
      );
    });
  });

  group('FakeSupabaseService round-trips', () {
    test('scholar questions submit, list, delete', () async {
      final fake = FakeSupabaseService();
      final id = await fake.submitScholarQuestion(
        question: 'Does pumping gas break wudu?',
        categoryId: 'prayer',
      );
      final mine = await fake.getMyScholarQuestions();
      expect(mine, hasLength(1));
      expect(mine.single['id'], id);

      await fake.deleteScholarQuestion(id);
      expect(await fake.getMyScholarQuestions(), isEmpty);
    });

    test('mosque reviews add and list per mosque', () async {
      final fake = FakeSupabaseService();
      final row = await fake.addMosqueReview(
        mosqueId: 'al-noor',
        authorName: 'Imad',
        rating: 5,
        textEn: 'Great.',
        textAr: '',
      );
      expect(row['id'], isNotEmpty);
      expect(await fake.getMosqueReviews('al-noor'), hasLength(1));
      expect(await fake.getMosqueReviews('al-ihsan'), isEmpty);
    });

    test('volunteer apply, list, cancel', () async {
      final fake = FakeSupabaseService();
      await fake.applyToVolunteer(needId: 'v-noor-welcome', mosqueId: 'al-noor');
      await fake.applyToVolunteer(needId: 'v-noor-welcome', mosqueId: 'al-noor');
      expect(await fake.getMyVolunteerApplications(), hasLength(1));

      await fake.cancelVolunteerApplication('v-noor-welcome');
      expect(await fake.getMyVolunteerApplications(), isEmpty);
    });

    test('circle challenge participation upsert, list, delete', () async {
      final fake = FakeSupabaseService();
      await fake.upsertCircleChallengeParticipation(
        circleId: 'circle-1',
        challengeId: 'fajr-7',
        durationDays: 7,
        joinedAt: '2026-09-30',
        checkInDays: const ['2026-09-30'],
      );
      await fake.upsertCircleChallengeParticipation(
        circleId: 'circle-1',
        challengeId: 'fajr-7',
        durationDays: 7,
        joinedAt: '2026-09-30',
        checkInDays: const ['2026-09-30', '2026-10-01'],
      );

      final rows = await fake.getCircleChallengeParticipations(
        circleId: 'circle-1',
        challengeId: 'fajr-7',
      );
      expect(rows, hasLength(1));
      expect(rows.single['check_in_days'], hasLength(2));

      await fake.deleteCircleChallengeParticipation(
        circleId: 'circle-1',
        challengeId: 'fajr-7',
      );
      expect(
        await fake.getCircleChallengeParticipations(
          circleId: 'circle-1',
          challengeId: 'fajr-7',
        ),
        isEmpty,
      );
    });
  });
}
