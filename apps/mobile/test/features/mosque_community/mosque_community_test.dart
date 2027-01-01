import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:takwa/features/mosque_community/data/mosque_events.dart';
import 'package:takwa/features/mosque_community/data/mosque_models.dart';
import 'package:takwa/features/mosque_community/data/mosque_profiles.dart';
import 'package:takwa/features/mosque_community/data/mosque_volunteers.dart';
import 'package:takwa/features/mosque_community/services/mosque_community_service.dart';
import 'package:takwa/features/mosque_community/services/mosque_reviews_service.dart';
import 'package:takwa/features/mosque_community/services/volunteer_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const service = MosqueCommunityService();
  final mosqueIds = [for (final m in kMosqueProfiles) m.id].toSet();

  group('Mosque profiles dataset', () {
    test('ids are unique and >= 8 mosques ship', () {
      expect(mosqueIds.length, kMosqueProfiles.length);
      expect(kMosqueProfiles.length, greaterThanOrEqualTo(8));
    });

    test('every profile is fully bilingual with sane coordinates', () {
      for (final m in kMosqueProfiles) {
        expect(m.nameEn, isNotEmpty, reason: m.id);
        expect(m.nameAr, isNotEmpty, reason: m.id);
        expect(m.cityEn, isNotEmpty, reason: m.id);
        expect(m.cityAr, isNotEmpty, reason: m.id);
        expect(m.aboutEn, isNotEmpty, reason: m.id);
        expect(m.aboutAr, isNotEmpty, reason: m.id);
        expect(m.donationEn, isNotEmpty, reason: m.id);
        expect(m.donationAr, isNotEmpty, reason: m.id);
        expect(m.lat, inInclusiveRange(-90, 90), reason: m.id);
        expect(m.lon, inInclusiveRange(-180, 180), reason: m.id);
      }
    });
  });

  group('Events, classes and volunteer needs referential integrity', () {
    test('every event points at a known mosque and is upcoming', () {
      final ids = [for (final e in kMosqueEvents) e.id];
      expect(ids.toSet().length, ids.length);
      for (final e in kMosqueEvents) {
        expect(mosqueIds.contains(e.mosqueId), isTrue, reason: e.id);
        expect(e.dayOffset, greaterThanOrEqualTo(0), reason: e.id);
        expect(e.titleEn, isNotEmpty, reason: e.id);
        expect(e.titleAr, isNotEmpty, reason: e.id);
      }
    });

    test('every weekly class has a valid weekday and mosque', () {
      for (final c in kWeeklyClasses) {
        expect(mosqueIds.contains(c.mosqueId), isTrue, reason: c.id);
        expect(c.dayOfWeek, inInclusiveRange(1, 7), reason: c.id);
        expect(c.titleEn, isNotEmpty, reason: c.id);
      }
    });

    test('every volunteer need has spots and a known mosque', () {
      for (final n in kVolunteerNeeds) {
        expect(mosqueIds.contains(n.mosqueId), isTrue, reason: n.id);
        expect(n.spotsTotal, greaterThan(0), reason: n.id);
        expect(n.titleEn, isNotEmpty, reason: n.id);
        expect(n.titleAr, isNotEmpty, reason: n.id);
      }
    });

    test('seeded reviews reference mosques with valid ratings', () {
      for (final r in kSeededMosqueReviews) {
        expect(mosqueIds.contains(r.mosqueId), isTrue, reason: r.id);
        expect(r.rating, inInclusiveRange(1, 5), reason: r.id);
        expect(r.textEn, isNotEmpty, reason: r.id);
        expect(r.textAr, isNotEmpty, reason: r.id);
      }
    });
  });

  group('MosqueCommunityService', () {
    test('search matches English city and Arabic name', () {
      expect(service.searchMosques('London').map((m) => m.id), ['al-noor']);
      expect(service.searchMosques('الفرقان').map((m) => m.id), ['al-furqan']);
      expect(
        service.searchMosques(''),
        hasLength(kMosqueProfiles.length),
      );
      expect(service.searchMosques('zzz'), isEmpty);
    });

    test('calendar is sorted soonest-first and filterable by type', () {
      final all = service.allUpcomingEvents();
      expect(all, hasLength(kMosqueEvents.length));
      final offsets = [for (final e in all) e.dayOffset];
      expect(offsets, [...offsets]..sort());
      final lectures = service.allUpcomingEvents(
        type: MosqueEventType.lecture,
      );
      expect(lectures, isNotEmpty);
      expect(
        lectures.every((e) => e.type == MosqueEventType.lecture),
        isTrue,
      );
    });

    test('event date is today + dayOffset', () {
      final event = service.eventById('nur-sunrise-dhikr');
      expect(event, isNotNull);
      final date = event!.date(DateTime(2027, 5, 10, 15, 30));
      expect(date, DateTime(2027, 5, 10));
    });

    test('averageRating handles empty and rounds to one decimal', () {
      expect(averageRating(const []), 0);
      MosqueReview review(int rating) => MosqueReview(
        id: 'r$rating',
        mosqueId: 'al-noor',
        authorName: 'T',
        rating: rating,
        textEn: 'x',
        textAr: 'y',
        daysAgo: 1,
      );
      expect(averageRating([review(5), review(4)]), 4.5);
      expect(averageRating([review(5), review(5), review(4)]), 4.7);
    });
  });

  group('MosqueReviewsService (local store)', () {
    test('add, merge with seeded, clamp rating, default author', () async {
      SharedPreferences.setMockInitialValues({});
      final service = await MosqueReviewsService.create();

      final seededBefore = service.reviewsFor('al-noor').length;
      expect(seededBefore, greaterThan(0));

      final mine = await service.addReview(
        mosqueId: 'al-noor',
        authorName: '  ',
        rating: 9,
        textEn: 'Beautiful community.',
      );
      expect(mine.rating, 5);
      expect(mine.authorName, 'You');
      expect(mine.isMine, isTrue);

      final merged = service.reviewsFor('al-noor');
      expect(merged, hasLength(seededBefore + 1));
      expect(merged.last.isMine, isTrue);
      expect(service.loadMine().single.textEn, 'Beautiful community.');
    });
  });

  group('VolunteerService (local store)', () {
    test('apply, isApplied, cancel round-trip', () async {
      SharedPreferences.setMockInitialValues({});
      final service = await VolunteerService.create();

      expect(service.isApplied('v-noor-welcome'), isFalse);
      await service.apply('v-noor-welcome');
      expect(service.isApplied('v-noor-welcome'), isTrue);
      expect(service.appliedNeedIds(), contains('v-noor-welcome'));

      await service.apply('v-noor-welcome'); // idempotent
      expect(service.appliedNeedIds(), hasLength(1));

      await service.cancel('v-noor-welcome');
      expect(service.isApplied('v-noor-welcome'), isFalse);
    });
  });
}
