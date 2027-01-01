import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:takwa/features/family_accountability/data/challenge_models.dart';
import 'package:takwa/features/family_accountability/data/challenges_catalog.dart';
import 'package:takwa/features/family_accountability/data/circle_message.dart';
import 'package:takwa/features/family_accountability/services/challenges_service.dart';
import 'package:takwa/features/family_accountability/services/circle_chat_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Challenges catalog dataset', () {
    test('ids unique, bilingual, positive durations', () {
      final ids = [for (final c in kChallengesCatalog) c.id];
      expect(ids.toSet().length, ids.length);
      expect(kChallengesCatalog.length, greaterThanOrEqualTo(6));
      for (final c in kChallengesCatalog) {
        expect(c.titleEn, isNotEmpty, reason: c.id);
        expect(c.titleAr, isNotEmpty, reason: c.id);
        expect(c.descriptionEn, isNotEmpty, reason: c.id);
        expect(c.descriptionAr, isNotEmpty, reason: c.id);
        expect(c.durationDays, greaterThan(0), reason: c.id);
      }
    });

    test('covers prayer, fasting, quran and adhkar categories', () {
      final categories = {for (final c in kChallengesCatalog) c.category};
      expect(categories, containsAll(ChallengeCategory.values));
    });
  });

  group('ChallengeParticipation model', () {
    test('JSON round-trips and completion logic works', () {
      const p = ChallengeParticipation(
        challengeId: 'fajr-on-time-7',
        durationDays: 3,
        joinedAt: '2027-01-01',
        checkInDays: const ['2027-01-01', '2027-01-02'],
      );
      final decoded = ChallengeParticipation.fromJson(
        jsonDecode(jsonEncode(p.toJson())) as Map<String, dynamic>,
      );
      expect(decoded.challengeId, p.challengeId);
      expect(decoded.checkInDays, p.checkInDays);
      expect(decoded.isCompleted, isFalse);
      expect(decoded.progress, closeTo(2 / 3, 0.001));

      final done = decoded.withCheckIn('2027-01-03');
      expect(done.isCompleted, isTrue);
      // Duplicate check-in on the same day does not double-count.
      expect(done.withCheckIn('2027-01-03').completedDays, 3);
    });
  });

  group('ChallengesService (local store)', () {
    test('join, check in today (idempotent per day), leave', () async {
      SharedPreferences.setMockInitialValues({});
      final service = await ChallengesService.create();
      final item = kChallengesCatalog.first;

      expect(service.participationFor(item.id), isNull);

      final joined = await service.join(item);
      expect(joined.completedDays, 0);
      expect(service.isCheckedInToday(item.id), isFalse);

      final after = await service.checkInToday(item.id);
      expect(after?.completedDays, 1);
      expect(
        after?.checkInDays,
        contains(challengeDayKey(DateTime.now())),
      );
      expect(service.isCheckedInToday(item.id), isTrue);

      // Second check-in the same day is a no-op for the count.
      final again = await service.checkInToday(item.id);
      expect(again?.completedDays, 1);

      await service.leave(item.id);
      expect(service.participationFor(item.id), isNull);
    });
  });

  group('CircleMessage model', () {
    test('maps snake_case backend rows and identifies own messages', () {
      final message = CircleMessage.fromMap({
        'id': 'm1',
        'circle_id': 'c1',
        'sender_id': 'u9',
        'body': 'Assalamu alaikum!',
        'created_at': '2027-01-05T09:30:00.000Z',
      });
      expect(message.body, 'Assalamu alaikum!');
      expect(message.circleId, 'c1');
      expect(message.isFrom('u9'), isTrue);
      expect(message.isFrom('someone-else'), isFalse);
    });
  });

  group('CircleChatService', () {
    test('fetch maps rows and sorts oldest-first', () async {
      final service = CircleChatService(
        fetcher: (circleId) async => [
          {
            'id': '2',
            'circle_id': circleId,
            'sender_id': 'u1',
            'body': 'second',
            'created_at': '2027-01-05T10:00:00.000Z',
          },
          {
            'id': '1',
            'circle_id': circleId,
            'sender_id': 'u2',
            'body': 'first',
            'created_at': '2027-01-05T09:00:00.000Z',
          },
        ],
        sender: (circleId, body) async {},
      );

      final messages = await service.fetchMessages('c1');
      expect(messages.map((m) => m.body), ['first', 'second']);
    });

    test('send trims and forwards; validates length', () async {
      String? sentBody;
      final service = CircleChatService(
        fetcher: (_) async => const [],
        sender: (circleId, body) async => sentBody = body,
      );

      await service.sendMessage('c1', '  salam everyone  ');
      expect(sentBody, 'salam everyone');

      await expectLater(
        service.sendMessage('c1', '   '),
        throwsArgumentError,
      );
      await expectLater(
        service.sendMessage('c1', 'x' * (CircleChatService.maxBodyLength + 1)),
        throwsArgumentError,
      );
    });
  });
}
