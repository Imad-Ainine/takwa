import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:meta/meta.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:takwa_core/takwa_core.dart';

import 'daos.dart';

// ─────────────────────────────────────────
//  ENUMS
// ─────────────────────────────────────────
//
// PrayerStatus / FastingType / ProhibitionCategory / TaqwaLevel now live in
// packages/takwa_core (shared, storage-agnostic domain logic — see the
// audit's "Architecture & Code Quality" section) and are re-exported here
// so every existing `import 'app_database.dart'` across the app keeps
// working unchanged.
export 'package:takwa_core/takwa_core.dart';

part 'app_database.g.dart';

// ─────────────────────────────────────────
//  TABLE: daily_records
// ─────────────────────────────────────────
class DailyRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime().unique()();

  // ── الصلوات ──
  IntColumn get fajrStatus =>
      intEnum<PrayerStatus>().withDefault(const Constant(0))();
  IntColumn get dhuhrStatus =>
      intEnum<PrayerStatus>().withDefault(const Constant(0))();
  IntColumn get asrStatus =>
      intEnum<PrayerStatus>().withDefault(const Constant(0))();
  IntColumn get maghribStatus =>
      intEnum<PrayerStatus>().withDefault(const Constant(0))();
  IntColumn get ishaStatus =>
      intEnum<PrayerStatus>().withDefault(const Constant(0))();
  BoolColumn get nightPrayer => boolean().withDefault(const Constant(false))();
  BoolColumn get witr => boolean().withDefault(const Constant(false))();
  IntColumn get rawatib => integer().withDefault(const Constant(0))();

  // ── القرآن ──
  IntColumn get quranPages => integer().withDefault(const Constant(0))();
  IntColumn get quranVerses => integer().withDefault(const Constant(0))();
  RealColumn get quranJuzaa => real().withDefault(const Constant(0.0))();

  // ── الأذكار ──
  BoolColumn get morningAdhkar =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get eveningAdhkar =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get afterPrayerAdhkar =>
      boolean().withDefault(const Constant(false))();
  IntColumn get tasbeehCount => integer().withDefault(const Constant(0))();

  // ── الصيام ──
  IntColumn get fastingType =>
      intEnum<FastingType>().withDefault(const Constant(0))();

  // ── الصدقة ──
  BoolColumn get sadaqah => boolean().withDefault(const Constant(false))();
  RealColumn get sadaqahAmount => real().withDefault(const Constant(0.0))();

  // ── غضّ البصر ──
  BoolColumn get ghadhBasar => boolean().withDefault(const Constant(false))();

  // ── النقاط المحسوبة ──
  IntColumn get taqwaPoints => integer().withDefault(const Constant(0))();
  IntColumn get deductedPoints => integer().withDefault(const Constant(0))();
  IntColumn get netPoints => integer().withDefault(const Constant(0))();

  // ── الملاحظات ──
  TextColumn get notes => text().withLength(max: 500).nullable()();
  TextColumn get mood => text().withLength(max: 50).nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

// ─────────────────────────────────────────
//  TABLE: prohibitions_log
// ─────────────────────────────────────────
@TableIndex(name: 'idx_prohibitions_log_record', columns: {#recordId})
class ProhibitionsLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get recordId => integer().references(DailyRecords, #id)();
  DateTimeColumn get date => dateTime()();
  IntColumn get category => intEnum<ProhibitionCategory>()();
  TextColumn get customName => text().withLength(max: 100).nullable()();
  BoolColumn get committed => boolean().withDefault(const Constant(false))();
  IntColumn get timesCount => integer().withDefault(const Constant(0))();
  IntColumn get deductPoints => integer().withDefault(const Constant(10))();
  TextColumn get notes => text().withLength(max: 200).nullable()();
}

// ─────────────────────────────────────────
//  TABLE: prayer_times_cache
// ─────────────────────────────────────────
class PrayerTimesCache extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime().unique()();
  TextColumn get fajr => text()();
  TextColumn get sunrise => text()();
  TextColumn get dhuhr => text()();
  TextColumn get asr => text()();
  TextColumn get maghrib => text()();
  TextColumn get isha => text()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  TextColumn get method => text().withDefault(const Constant('MWL'))();
}

// ─────────────────────────────────────────
//  TABLE: achievements
// ─────────────────────────────────────────
//
// `type` is the achievement's stable identifier (streak_7, quran_juz, …) and
// is what `addAchievement`/`_tryGrant` de-duplicate against, so the database
// enforces it too — two sync sweeps racing on the same threshold used to be
// able to insert the same achievement twice.
@TableIndex(
  name: 'idx_achievements_type_unique',
  unique: true,
  columns: {#type},
)
class Achievements extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => text()();
  TextColumn get titleAr => text()();
  TextColumn get descAr => text()();
  TextColumn get emoji => text()();
  IntColumn get pointsReward => integer().withDefault(const Constant(0))();
  DateTimeColumn get earnedAt => dateTime()();
  BoolColumn get seen => boolean().withDefault(const Constant(false))();
}

// ─────────────────────────────────────────
//  TABLE: custom_ibadah
// ─────────────────────────────────────────
class CustomIbadah extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nameAr => text()();
  TextColumn get emoji => text().withDefault(const Constant('⭐'))();
  BoolColumn get isPositive => boolean().withDefault(const Constant(true))();
  IntColumn get points => integer().withDefault(const Constant(5))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

// ─────────────────────────────────────────
//  TABLE: custom_ibadah_log
// ─────────────────────────────────────────
@TableIndex(
  name: 'idx_custom_ibadah_log_record_ibadah',
  columns: {#recordId, #ibadahId},
)
class CustomIbadahLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get ibadahId => integer().references(CustomIbadah, #id)();
  IntColumn get recordId => integer().references(DailyRecords, #id)();
  DateTimeColumn get date => dateTime()();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  IntColumn get count => integer().withDefault(const Constant(1))();
}

// ─────────────────────────────────────────
//  TABLE: reminders
// ─────────────────────────────────────────
class Reminders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(max: 200)();
  TextColumn get iconName =>
      text().withDefault(const Constant('favorite_rounded'))();
  // Stored as "HH:mm" 24h for a daily reminder, or "HH:mm|d" (d = Dart
  // weekday Mon=1…Sun=7) for a weekly one — see ReminderTime in
  // features/reminders/domain/reminder_time.dart, the only place that
  // knows this encoding.
  TextColumn get time => text()();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

// ─────────────────────────────────────────
//  TABLE: user_settings
// ─────────────────────────────────────────
class UserSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

// ─────────────────────────────────────────
//  TABLE: ramadan_progress
// ─────────────────────────────────────────
@TableIndex(name: 'idx_ramadan_progress_record', columns: {#recordId})
class RamadanProgress extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get year => integer()();
  IntColumn get dayNumber => integer()();
  IntColumn get recordId =>
      integer().references(DailyRecords, #id).nullable()();
  TextColumn get duaOfDay => text().nullable()();
  BoolColumn get iHyaLayl => boolean().withDefault(const Constant(false))();
  IntColumn get totalPoints => integer().withDefault(const Constant(0))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {year, dayNumber},
  ];
}

// ─────────────────────────────────────────
//  TABLE: user_adhkar
// ─────────────────────────────────────────
class UserAdhkar extends Table {
  TextColumn get id => text()(); // UUID String
  TextColumn get textAr => text()();
  IntColumn get count => integer().withDefault(const Constant(1))();
  TextColumn get categoryHint => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

// ─────────────────────────────────────────
//  TABLE: user_duas
// ─────────────────────────────────────────
class UserDuas extends Table {
  TextColumn get id => text()(); // UUID String
  TextColumn get titleAr => text()();
  TextColumn get textAr => text()();
  TextColumn get occasion => text().nullable()();
  TextColumn get source => text().nullable()();
  TextColumn get emoji => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

// ─────────────────────────────────────────
//  TABLE: book_reading_progress
// ─────────────────────────────────────────
class BookReadingProgress extends Table {
  TextColumn get bookId => text()();
  IntColumn get chapterIndex => integer().withDefault(const Constant(0))();
  IntColumn get pageIndex => integer().withDefault(const Constant(0))();

  /// Comma-separated list of read page indices, e.g. "0,1,3,7"
  TextColumn get readPages => text().withDefault(const Constant(''))();

  /// PDF page (if applicable)
  IntColumn get pdfPage => integer().withDefault(const Constant(0))();
  IntColumn get totalPdfPages => integer().withDefault(const Constant(0))();
  IntColumn get readingSeconds => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {bookId};
}

// ─────────────────────────────────────────
//  TABLE: sync_outbox
// ─────────────────────────────────────────
//
// A generic "pending push" outbox, added to fix docs/specs/
// achievements-statistics-db-persistence-fix.md R2/R3: a row here means the
// last push of that entity to Supabase failed (or hasn't been attempted
// yet), so:
//   - SyncManager retries every pending row on the next fullSync() instead
//     of only ever pushing the last few days once and silently giving up
//     on failure (R2).
//   - A pull for that same entity is skipped while it's pending, so a
//     stale/absent remote copy can never race ahead and clobber the (still
//     un-pushed, but correct) local row (R3).
// One table covers `daily_records` (key: ISO date string), `achievements`,
// `custom_ibadah_log` and `prohibitions_log` (key: local row id as string)
// rather than a separate boolean column per table, per the spec's own
// recommendation.
@TableIndex(
  name: 'idx_sync_outbox_table_key',
  columns: {#entityTable, #entityKey},
)
class SyncOutbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityTable => text()();
  TextColumn get entityKey => text()();
  TextColumn get lastError => text().nullable()();
  IntColumn get attempts => integer().withDefault(const Constant(1))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
    {entityTable, entityKey},
  ];
}

// ─────────────────────────────────────────
//  ENUM: NisabStandard
// ─────────────────────────────────────────
//
// Which threshold the user compares their zakatable wealth against — gold
// (~85g) or silver (~595g). Kept local to this file rather than in
// takwa_core since, unlike PrayerStatus/FastingType, nothing outside the
// Zakat feature needs it.
enum NisabStandard { gold, silver }

// ─────────────────────────────────────────
//  TABLE: zakat_calculations
// ─────────────────────────────────────────
//
// See docs/specs/zakat-calculator.md. Deliberately stores a user-supplied
// price-per-gram for gold/silver rather than a bundled or fetched "current"
// price — the app has no reliable live price source, and shipping a static
// number that goes stale between releases would misinform a real financial/
// religious calculation. The user looks up today's price themselves (bank,
// jeweler, local market) the same way they would for a paper calculation.
//
// Every save inserts a new row (history) rather than upserting a single
// row — `getLatest()` is what the calculator screen actually reads to
// restore the last entry, so this costs nothing today but leaves a natural
// path to a "past calculations" list later without a schema change.
class ZakatCalculations extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get computedAt => dateTime().withDefault(currentDateAndTime)();

  RealColumn get cashAmount => real().withDefault(const Constant(0.0))();
  RealColumn get bankAmount => real().withDefault(const Constant(0.0))();
  RealColumn get goldGrams => real().withDefault(const Constant(0.0))();
  RealColumn get goldPricePerGram => real().withDefault(const Constant(0.0))();

  /// Direct money value entered instead of weight × price, for users who
  /// know what their gold is worth but not what it weighs. See R1 in
  /// docs/specs/zakat-calculator.md.
  RealColumn get goldValue => real().withDefault(const Constant(0.0))();
  RealColumn get silverGrams => real().withDefault(const Constant(0.0))();
  RealColumn get silverPricePerGram =>
      real().withDefault(const Constant(0.0))();
  RealColumn get silverValue => real().withDefault(const Constant(0.0))();
  RealColumn get tradeGoodsValue => real().withDefault(const Constant(0.0))();
  RealColumn get debtAmount => real().withDefault(const Constant(0.0))();

  IntColumn get nisabStandard =>
      intEnum<NisabStandard>().withDefault(const Constant(1))(); // silver
  TextColumn get currencyLabel => text().withDefault(const Constant(''))();
  BoolColumn get hawlConfirmed =>
      boolean().withDefault(const Constant(false))();

  /// Denormalized copy of the computed result at save time, so history
  /// doesn't need to re-run the calculation against since-changed prices.
  RealColumn get resultDue => real().withDefault(const Constant(0.0))();
}

// ─────────────────────────────────────────
//  TABLE: qada_counters
// ─────────────────────────────────────────
//
// See docs/specs/qada-prayer-tracker.md. A lifetime "prayers owed" backlog
// per prayer — unrelated to PrayerStatus.qadaa, which marks a single
// same-day prayer as performed late. Local-only (no Supabase sync in v1,
// per the spec).
class QadaCounters extends Table {
  /// One of 'fajr' | 'dhuhr' | 'asr' | 'maghrib' | 'isha'.
  TextColumn get prayerName => text()();
  IntColumn get owedCount => integer().withDefault(const Constant(0))();
  IntColumn get completedCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {prayerName};
}

// ─────────────────────────────────────────
//  DATABASE CLASS
// ─────────────────────────────────────────
@DriftDatabase(
  tables: [
    DailyRecords,
    ProhibitionsLog,
    PrayerTimesCache,
    Achievements,
    CustomIbadah,
    CustomIbadahLog,
    UserSettings,
    RamadanProgress,
    Reminders,
    UserAdhkar,
    UserDuas,
    BookReadingProgress,
    SyncOutbox,
    ZakatCalculations,
    QadaCounters,
  ],
  daos: [
    DailyRecordDao,
    StatsDao,
    SettingsDao,
    RemindersDao,
    CustomIbadahDao,
    PrayerTimesCacheDao,
    RamadanProgressDao,
    UserAdhkarDao,
    UserDuasDao,
    BookProgressDao,
    SyncOutboxDao,
    ZakatDao,
    QadaDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Test-only constructor allowing a custom [QueryExecutor] to be injected
  /// (e.g. `NativeDatabase.memory()` in unit tests) instead of the real
  /// on-disk database file.
  @visibleForTesting
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 13;

  /// Drift writes `user_version` only after `onUpgrade` returns, so a step that
  /// throws midway leaves its DDL applied while the stored version stays
  /// behind — the next launch replays those steps. `ALTER TABLE … ADD COLUMN`
  /// and `CREATE INDEX` then fail with "duplicate column name" / "already
  /// exists", which aborted every later open and blanked the app on launch.
  Future<bool> _hasColumn(String tableName, String columnName) async {
    final columns = await customSelect('PRAGMA table_info($tableName)').get();
    return columns.any((row) => row.read<String>('name') == columnName);
  }

  Future<void> _createIndex(Migrator m, Index index) async {
    final existing = await customSelect(
      "SELECT 1 FROM sqlite_master WHERE type = 'index' AND name = ?",
      variables: [Variable.withString(index.entityName)],
    ).get();
    if (existing.isNotEmpty) return;
    await m.createIndex(index);
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _seedDefaultData();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.createTable(reminders);
      }
      if (from < 3) {
        if (!await _hasColumn(
          dailyRecords.actualTableName,
          dailyRecords.ghadhBasar.name,
        )) {
          await m.addColumn(dailyRecords, dailyRecords.ghadhBasar);
        }
      }
      if (from < 4) {
        // Rename all legacy camelCase setting keys → snake_case
        // so that UserPreferences.fromMap() and SettingsDao.get() use
        // a single consistent key format matching the Supabase columns.
        const renames = [
          ('calcMethod', 'calc_method'),
          ('ramadanMode', 'ramadan_mode'),
          ('prayerReminder', 'prayer_reminder'),
          ('preAdhanNotif', 'pre_adhan_notif'),
          ('iqamaNotif', 'iqama_notif'),
          ('wakeUpBeforeFajr', 'wake_up_before_fajr'),
          ('wakeUpTime', 'wake_up_time'),
          ('morningAdhkarReminder', 'morning_adhkar_reminder'),
          ('eveningAdhkarReminder', 'evening_adhkar_reminder'),
          ('adhkarNotifEnabled', 'adhkar_notif_enabled'),
          ('morningAdhkarTime', 'morning_adhkar_time'),
          ('eveningAdhkarTime', 'evening_adhkar_time'),
          ('sleepAdhkarTime', 'sleep_adhkar_time'),
          ('afterFajrAdhkar', 'after_fajr_adhkar'),
          ('afterAsrAdhkar', 'after_asr_adhkar'),
          ('eveningMuhasabaReminder', 'muhasaba_reminder'),
          ('eveningReminderTime', 'evening_reminder_time'),
          ('dailyDuasOn', 'daily_duas_on'),
          ('specialRemindersOn', 'special_reminders_on'),
          ('fastingRemindersOn', 'fasting_reminders_on'),
          ('ramadanMode', 'ramadan_mode'),
          ('themeMode', 'theme_mode'),
          ('adhanSound', 'adhan_sound'),
          ('overlayEnabled', 'overlay_popups_enabled'),
          ('adhanSoundEnabled', 'adhan_sound_enabled'),
          ('adhanScreenEnabled', 'adhan_screen_enabled'),
          ('popupIntervalMins', 'popup_interval_minutes'),
          ('adhanMode', 'adhan_mode'),
          ('adhanVolumeLevel', 'adhan_volume_level'),
          ('silentModeEnabled', 'silent_mode_enabled'),
          ('silentDurationMins', 'silent_duration_mins'),
          ('silentModeAlertStyle', 'silent_mode_alert_style'),
          ('silentVibrationEnabled', 'silent_vibration_enabled'),
          ('silentAdhanPrayers', 'silent_adhan_prayers'),
          ('silentNotifPrayers', 'silent_notif_prayers'),
          ('autoSilentAfterAdhan', 'auto_silent_after_adhan'),
          ('adhanInSilentEnabled', 'adhan_in_silent_enabled'),
          ('notifsInSilentEnabled', 'notifs_in_silent_enabled'),
          ('flipToSilenceEnabled', 'flip_to_silence_enabled'),
          ('wakeScreenEnabled', 'wake_screen_enabled'),
          ('vibrateWithAdhan', 'vibrate_with_adhan'),
          ('adhanAlarmEnabled', 'adhan_alarm_enabled'),
          ('ongoingNotifEnabled', 'ongoing_notif_enabled'),
        ];
        final db = m.database;
        for (final (oldKey, newKey) in renames) {
          // Copy old value into new key (if new key doesn't exist yet)
          await db.customStatement(
            'INSERT OR IGNORE INTO user_settings (key, value) '
            'SELECT ?, value FROM user_settings WHERE key = ?',
            [newKey, oldKey],
          );
          // Remove the old camelCase row
          await db.customStatement('DELETE FROM user_settings WHERE key = ?', [
            oldKey,
          ]);
        }
      }
      if (from < 5) {
        await m.createTable(userAdhkar);
        await m.createTable(userDuas);
      }
      if (from < 6) {
        await m.createTable(bookReadingProgress);
      }
      if (from < 7) {
        // Missing indexes on FK columns that are actually filtered on
        // (ProhibitionsLog.recordId, and the CustomIbadahLog record+ibadah
        // lookup used by recalcPoints()/logIbadah()) — previously full
        // table scans as history grew.
        await _createIndex(m, idxProhibitionsLogRecord);
        await _createIndex(m, idxCustomIbadahLogRecordIbadah);
      }
      if (from < 8) {
        // RamadanProgress.recordId isn't filtered on by any query today,
        // but it's a FK like the other two indexed below — indexing it now
        // avoids a silent full-table scan the day a lookup-by-record query
        // gets added, for the cost of one small index.
        await _createIndex(m, idxRamadanProgressRecord);
      }
      if (from < 9) {
        await m.createTable(syncOutbox);
        await _createIndex(m, idxSyncOutboxTableKey);
      }
      if (from < 10) {
        await m.createTable(zakatCalculations);
      }
      if (from < 11) {
        await m.createTable(qadaCounters);
      }
      if (from < 12) {
        // R1: gold/silver can now be entered as a straight value instead of
        // weight × price. DEFAULT 0 keeps existing rows valid — they simply
        // have no direct-value entry.
        if (!await _hasColumn(
          zakatCalculations.actualTableName,
          zakatCalculations.goldValue.name,
        )) {
          await m.addColumn(zakatCalculations, zakatCalculations.goldValue);
        }
        if (!await _hasColumn(
          zakatCalculations.actualTableName,
          zakatCalculations.silverValue.name,
        )) {
          await m.addColumn(zakatCalculations, zakatCalculations.silverValue);
        }
      }
      if (from < 13) {
        // One row per achievement `type`. Two sweeps that raced on the same
        // threshold (statistics screen opening while the achievements screen
        // refreshed) could both pass the "not earned yet" check and insert,
        // which showed the badge twice and replayed the unlock animation for
        // the second copy. Collapse any existing duplicates to the earliest
        // row — that's the original earn timestamp — before adding the
        // unique index, which would otherwise fail to build.
        final db = m.database;
        await db.customStatement(
          'DELETE FROM achievements WHERE id NOT IN '
          '(SELECT MIN(id) FROM achievements GROUP BY type)',
        );
        await _createIndex(m, idxAchievementsTypeUnique);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON;');
    },
  );

  Future<void> _seedDefaultData() async {
    // All keys are snake_case to match Supabase columns and UserPreferences.fromMap()
    await _insertSetting('madhab', 'shafi');
    await _insertSetting('calc_method', 'MWL');
    await _insertSetting('ramadan_mode', 'false');
    await _insertSetting('prayer_reminder', 'true');
    await _insertSetting('muhasaba_reminder', 'true');
    await _insertSetting('evening_reminder_time', '21:00');
    await _insertSetting('language', 'ar');

    final defaultIbadaat = [
      ('قراءة حديث', '📚', true, 3),
      ('دعاء مخصص', '🤲', true, 5),
      ('صلة الرحم', '👨‍👩‍👧', true, 10),
      ('غضّ البصر', '👁️', true, 10),
      ('الغيبة', '🗣️', false, -10),
      ('النميمة', '🗣️', false, -10),
      ('الكذب', '🗣️', false, -10),
      ('السب', '🗣️', false, -10),
      ('الشتم', '🗣️', false, -10),
      ('اللعن', '🗣️', false, -10),
    ];
    for (final item in defaultIbadaat) {
      await into(customIbadah).insert(
        CustomIbadahCompanion(
          nameAr: Value(item.$1),
          emoji: Value(item.$2),
          isPositive: Value(item.$3),
          points: Value(item.$4),
        ),
      );
    }
  }

  Future<void> _insertSetting(String key, String value) async {
    await into(userSettings).insertOnConflictUpdate(
      UserSettingsCompanion(key: Value(key), value: Value(value)),
    );
  }
}

// ─────────────────────────────────────────
//  DATABASE CONNECTION
// ─────────────────────────────────────────
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'takwa.db'));
    return NativeDatabase.createInBackground(
      file,
      setup: (db) {
        db.execute('PRAGMA journal_mode=WAL;');
        db.execute('PRAGMA busy_timeout=5000;');
        db.execute('PRAGMA foreign_keys = ON;');
      },
    );
  });
}
