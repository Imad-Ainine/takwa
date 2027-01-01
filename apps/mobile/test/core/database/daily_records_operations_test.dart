// Unit tests for DailyRecordDao operations - prayer toggling, adhkar,
// quran tracking, and other daily record mutations.
//
// These tests verify the core daily record operations work correctly,
// including the cascading point recalculation that happens on each change.

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:takwa/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('togglePrayerStatus', () {
    test('sets fajr to performed and recalculates points', () async {
      final record = await db.dailyRecordDao.getOrCreateToday();

      await db.dailyRecordDao.updatePrayerStatus(
        recordId: record.id,
        prayerName: 'fajr',
        status: PrayerStatus.performed,
      );

      final updated = await db.dailyRecordDao.getTodayRecord();
      expect(updated!.fajrStatus, PrayerStatus.performed);
      // Performed prayer = 10 points
      expect(updated.taqwaPoints, greaterThanOrEqualTo(10));
    });

    test('sets fajr to qadaa and gives partial points', () async {
      final record = await db.dailyRecordDao.getOrCreateToday();

      await db.dailyRecordDao.updatePrayerStatus(
        recordId: record.id,
        prayerName: 'fajr',
        status: PrayerStatus.qadaa,
      );

      final updated = await db.dailyRecordDao.getTodayRecord();
      expect(updated!.fajrStatus, PrayerStatus.qadaa);
      // Qadaa prayer = 5 points
      expect(updated.taqwaPoints, greaterThanOrEqualTo(5));
    });

    test('clears prayer status back to notDue', () async {
      final record = await db.dailyRecordDao.getOrCreateToday();

      await db.dailyRecordDao.updatePrayerStatus(
        recordId: record.id,
        prayerName: 'fajr',
        status: PrayerStatus.performed,
      );
      await db.dailyRecordDao.updatePrayerStatus(
        recordId: record.id,
        prayerName: 'fajr',
        status: PrayerStatus.notDue,
      );

      final updated = await db.dailyRecordDao.getTodayRecord();
      expect(updated!.fajrStatus, PrayerStatus.notDue);
    });

    test('handles all five prayers independently', () async {
      final record = await db.dailyRecordDao.getOrCreateToday();

      await db.dailyRecordDao.updatePrayerStatus(
        recordId: record.id,
        prayerName: 'fajr',
        status: PrayerStatus.performed,
      );
      await db.dailyRecordDao.updatePrayerStatus(
        recordId: record.id,
        prayerName: 'dhuhr',
        status: PrayerStatus.performed,
      );
      await db.dailyRecordDao.updatePrayerStatus(
        recordId: record.id,
        prayerName: 'asr',
        status: PrayerStatus.performed,
      );
      await db.dailyRecordDao.updatePrayerStatus(
        recordId: record.id,
        prayerName: 'maghrib',
        status: PrayerStatus.performed,
      );
      await db.dailyRecordDao.updatePrayerStatus(
        recordId: record.id,
        prayerName: 'isha',
        status: PrayerStatus.performed,
      );

      final updated = await db.dailyRecordDao.getTodayRecord();
      expect(updated!.fajrStatus, PrayerStatus.performed);
      expect(updated.dhuhrStatus, PrayerStatus.performed);
      expect(updated.asrStatus, PrayerStatus.performed);
      expect(updated.maghribStatus, PrayerStatus.performed);
      expect(updated.ishaStatus, PrayerStatus.performed);
      // 5 performed prayers = 50 points
      expect(updated.taqwaPoints, 50);
    });
  });

  group('updateAdhkar', () {
    test('marks morning adhkar as done', () async {
      final record = await db.dailyRecordDao.getOrCreateToday();

      await db.dailyRecordDao.updateAdhkar(
        recordId: record.id,
        morning: true,
      );

      final updated = await db.dailyRecordDao.getTodayRecord();
      expect(updated!.morningAdhkar, isTrue);
      // Morning adhkar = 5 points
      expect(updated.taqwaPoints, greaterThanOrEqualTo(5));
    });

    test('marks evening adhkar as done', () async {
      final record = await db.dailyRecordDao.getOrCreateToday();

      await db.dailyRecordDao.updateAdhkar(
        recordId: record.id,
        evening: true,
      );

      final updated = await db.dailyRecordDao.getTodayRecord();
      expect(updated!.eveningAdhkar, isTrue);
    });

    test('marks after-prayer adhkar as done', () async {
      final record = await db.dailyRecordDao.getOrCreateToday();

      await db.dailyRecordDao.updateAdhkar(
        recordId: record.id,
        afterPrayer: true,
      );

      final updated = await db.dailyRecordDao.getTodayRecord();
      expect(updated!.afterPrayerAdhkar, isTrue);
      // After prayer adhkar = 3 points
      expect(updated.taqwaPoints, greaterThanOrEqualTo(3));
    });

    test('can toggle adhkar off', () async {
      final record = await db.dailyRecordDao.getOrCreateToday();

      await db.dailyRecordDao.updateAdhkar(
        recordId: record.id,
        morning: true,
        evening: true,
      );
      await db.dailyRecordDao.updateAdhkar(
        recordId: record.id,
        morning: false,
        evening: false,
      );

      final updated = await db.dailyRecordDao.getTodayRecord();
      expect(updated!.morningAdhkar, isFalse);
      expect(updated.eveningAdhkar, isFalse);
    });

    test('toggleAdhkar helper works correctly', () async {
      final record = await db.dailyRecordDao.getOrCreateToday();

      await db.dailyRecordDao.toggleAdhkar(record.id, 'morning', true);
      await db.dailyRecordDao.toggleAdhkar(record.id, 'evening', true);
      await db.dailyRecordDao.toggleAdhkar(record.id, 'afterPrayer', true);

      final updated = await db.dailyRecordDao.getTodayRecord();
      expect(updated!.morningAdhkar, isTrue);
      expect(updated.eveningAdhkar, isTrue);
      expect(updated.afterPrayerAdhkar, isTrue);
    });
  });

  group('updateQuran', () {
    test('records quran pages read', () async {
      final record = await db.dailyRecordDao.getOrCreateToday();

      await db.dailyRecordDao.updateQuran(recordId: record.id, pages: 5);

      final updated = await db.dailyRecordDao.getTodayRecord();
      expect(updated!.quranPages, 5);
      // 5 pages = 5 points
      expect(updated.taqwaPoints, greaterThanOrEqualTo(5));
    });

    test('records quran juzaa (fraction of hizb)', () async {
      final record = await db.dailyRecordDao.getOrCreateToday();

      await db.dailyRecordDao.updateQuran(
        recordId: record.id,
        juzaa: 4.0, // 4 juzaa = 40 points
      );

      final updated = await db.dailyRecordDao.getTodayRecord();
      expect(updated!.quranJuzaa, 4.0);
      expect(updated.taqwaPoints, greaterThanOrEqualTo(40));
    });

    test('combines pages and juzaa', () async {
      final record = await db.dailyRecordDao.getOrCreateToday();

      await db.dailyRecordDao.updateQuran(
        recordId: record.id,
        pages: 10,
        juzaa: 2.0,
      );

      final updated = await db.dailyRecordDao.getTodayRecord();
      expect(updated!.quranPages, 10);
      expect(updated.quranJuzaa, 2.0);
      // 10 pages + 2 juzaa (20 points) = 30 points
      expect(updated.taqwaPoints, greaterThanOrEqualTo(30));
    });
  });

  group('toggleSadaqah', () {
    test('enables sadaqah', () async {
      final record = await db.dailyRecordDao.getOrCreateToday();

      await db.dailyRecordDao.toggleSadaqah(record.id, true);

      final updated = await db.dailyRecordDao.getTodayRecord();
      expect(updated!.sadaqah, isTrue);
      // Sadaqah = 10 points
      expect(updated.taqwaPoints, greaterThanOrEqualTo(10));
    });

    test('disables sadaqah and clears amount', () async {
      final record = await db.dailyRecordDao.getOrCreateToday();

      await db.dailyRecordDao.toggleSadaqah(record.id, true);
      await db.dailyRecordDao.updateSadaqahAmount(record.id, 50.0);
      await db.dailyRecordDao.toggleSadaqah(record.id, false);

      final updated = await db.dailyRecordDao.getTodayRecord();
      expect(updated!.sadaqah, isFalse);
      expect(updated.sadaqahAmount, 0);
    });
  });

  group('night prayer and witr', () {
    test('adds night prayer points', () async {
      final record = await db.dailyRecordDao.getOrCreateToday();

      await db.dailyRecordDao.updatePrayerStatus(
        recordId: record.id,
        prayerName: 'fajr',
        status: PrayerStatus.performed,
      );
      // Night prayer is stored as a boolean, not via updatePrayerStatus.
      // Drift validates the companion as an insert, so the required
      // `date` must be present even though the row already exists.
      await (db.into(db.dailyRecords)
            .insertOnConflictUpdate(DailyRecordsCompanion(
          id: Value(record.id),
          date: Value(record.date),
          nightPrayer: const Value(true),
          witr: const Value(true),
          rawatib: const Value(6),
        )));
      // The raw insert bypasses the DAO, so recalculate points explicitly
      // (toggleNightPrayer/updatePrayerStatus do this internally).
      await db.dailyRecordDao.recalcPoints(record.id);

      final updated = await db.dailyRecordDao.getTodayRecord();
      expect(updated!.nightPrayer, isTrue);
      expect(updated.witr, isTrue);
      expect(updated.rawatib, 6);
      // Fajr (10) + night prayer (15) + witr (5) + rawatib 6*2 (12) = 42
      expect(updated.taqwaPoints, 42);
    });
  });

  group('prohibitions', () {
    test('logs a committed prohibition', () async {
      final record = await db.dailyRecordDao.getOrCreateToday();

      await db.into(db.prohibitionsLog).insert(
            ProhibitionsLogCompanion.insert(
              recordId: record.id,
              date: DateTime.now(),
              category: ProhibitionCategory.gheeba,
              committed: const Value(true),
              timesCount: const Value(1),
              deductPoints: const Value(10),
        ),
      );

      // Trigger recalculation by updating something
      await db.dailyRecordDao.updatePrayerStatus(
        recordId: record.id,
        prayerName: 'fajr',
        status: PrayerStatus.performed,
      );

      final updated = await db.dailyRecordDao.getTodayRecord();
      // Fajr (10) - prohibition (10) = 0 net, but earned is still 10
      expect(updated!.taqwaPoints, 10);
      expect(updated.deductedPoints, 10);
    });

    test('multiple prohibitions accumulate deductions', () async {
      final record = await db.dailyRecordDao.getOrCreateToday();

      // Add 3 prohibitions
      for (int i = 0; i < 3; i++) {
        await db.into(db.prohibitionsLog).insert(
              ProhibitionsLogCompanion.insert(
                recordId: record.id,
                date: DateTime.now(),
                category: ProhibitionCategory.gheeba,
                committed: const Value(true),
                timesCount: const Value(1),
                deductPoints: const Value(10),
              ),
            );
      }

      await db.dailyRecordDao.updatePrayerStatus(
        recordId: record.id,
        prayerName: 'fajr',
        status: PrayerStatus.performed,
      );

      final updated = await db.dailyRecordDao.getTodayRecord();
      // Fajr (10) - 3 prohibitions (30) = -20 net
      expect(updated!.taqwaPoints, 10);
      expect(updated.deductedPoints, 30);
    });
  });

  group('custom ibadah', () {
    test('logs a positive custom ibadah', () async {
      // First create a custom ibadah definition
      await db.into(db.customIbadah).insert(
            CustomIbadahCompanion.insert(
                nameAr: 'التطوع',
                emoji: const Value('⭐'),
                isPositive: const Value(true),
                points: const Value(5),
            ),
          );

      // The table is seeded with default ibadah on database creation,
      // so select the row just inserted by name instead of getSingle()
      // over the whole table.
      final ibadah = await (db.select(db.customIbadah)
            ..where((t) => t.nameAr.equals('التطوع')))
          .getSingle();
      final ibadahId = ibadah.id;
      final record = await db.dailyRecordDao.getOrCreateToday();

      await db.into(db.customIbadahLog).insert(
            CustomIbadahLogCompanion.insert(
                ibadahId: ibadahId,
                recordId: record.id,
                date: DateTime.now(),
              done: const Value(true),
              count: const Value(2), // 2 times = 10 points
            ),
          );

      // Trigger recalculation
      await db.dailyRecordDao.updatePrayerStatus(
        recordId: record.id,
        prayerName: 'fajr',
        status: PrayerStatus.performed,
      );

      final updated = await db.dailyRecordDao.getTodayRecord();
      // Fajr (10) + custom ibadah 2*5 (10) = 20
      expect(updated!.taqwaPoints, 20);
    });

    test('logs a negative custom ibadah (deduction)', () async {
      // Create a negative custom ibadah
      await db.into(db.customIbadah).insert(
            CustomIbadahCompanion.insert(
                nameAr: 'الGhibah',
                emoji: const Value('🗣️'),
                isPositive: const Value(false),
                points: const Value(-10),
            ),
          );

      final ibadah = await (db.select(db.customIbadah)
            ..where((t) => t.nameAr.equals('الGhibah')))
          .getSingle();
      final ibadahId = ibadah.id;
      final record = await db.dailyRecordDao.getOrCreateToday();

      await db.into(db.customIbadahLog).insert(
            CustomIbadahLogCompanion.insert(
                ibadahId: ibadahId,
                recordId: record.id,
                date: DateTime.now(),
              done: const Value(true),
              count: const Value(1),
            ),
          );

      await db.dailyRecordDao.updatePrayerStatus(
        recordId: record.id,
        prayerName: 'fajr',
        status: PrayerStatus.performed,
      );

      final updated = await db.dailyRecordDao.getTodayRecord();
      // Fajr (10) - custom ibadah (10) = 0
      expect(updated!.taqwaPoints, 10);
      expect(updated.deductedPoints, 10);
    });
  });

  group('getOrCreateForDate', () {
    test('creates or retrieves a record for a specific date', () async {
      final targetDate = DateTime(2026, 6, 15);

      final record1 = await db.dailyRecordDao.getOrCreateForDate(targetDate);
      expect(record1.date, DateTime(2026, 6, 15));

      // Get again - should return the same record
      final record2 = await db.dailyRecordDao.getOrCreateForDate(targetDate);
      expect(record2.id, record1.id);
    });

    test('different dates get different records', () async {
      final date1 = DateTime(2026, 6, 15);
      final date2 = DateTime(2026, 6, 16);

      final record1 = await db.dailyRecordDao.getOrCreateForDate(date1);
      final record2 = await db.dailyRecordDao.getOrCreateForDate(date2);

      expect(record1.id, isNot(record2.id));
      expect(record1.date, DateTime(2026, 6, 15));
      expect(record2.date, DateTime(2026, 6, 16));
    });
  });
}
