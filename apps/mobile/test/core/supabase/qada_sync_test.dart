// Qada' counters sync: push on mutation, pull last-write-wins merge, and
// SyncOutbox retry — the sync path added after the v1 local-only shipment
// (docs/specs/qada-prayer-tracker.md).
//
// Counters are absolute values, so the merge compares each row's own
// `updated_at`: newer remote wins locally, newer local is pushed up.

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:takwa/core/database/app_database.dart';
import 'package:takwa/core/database/daos.dart';
import 'package:takwa/core/providers/database_providers.dart';
import 'package:takwa/core/providers/shared_preferences_provider.dart';
import 'package:takwa/core/supabase/supabase_config.dart';
import 'package:takwa/core/supabase/supabase_providers.dart';
import 'package:takwa/core/supabase/sync_manager.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/fake_supabase_service.dart';

User _fakeUser() => User(
  id: 'test-user-id',
  appMetadata: const {},
  userMetadata: const {},
  aud: 'authenticated',
  createdAt: DateTime.now().toIso8601String(),
);

void main() {
  late AppDatabase db;
  late FakeSupabaseService fakeService;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    fakeService = FakeSupabaseService();
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(prefs),
        supabaseServiceProvider.overrideWithValue(fakeService),
        currentUserProvider.overrideWithValue(_fakeUser()),
        connectivityCheckerProvider.overrideWithValue(() async => true),
      ],
    );
    addTearDown(container.dispose);
  });

  tearDown(() async {
    await db.close();
  });

  // Local functions, not getters — Dart has no local getter syntax.
  QadaDao qadaDao() => container.read(qadaDaoProvider);
  SyncManager syncManager() => container.read(syncManagerProvider);

  Map<String, dynamic> remoteRow(
    String prayer, {
    required int owed,
    int completed = 0,
    required DateTime updatedAt,
  }) => {
    'prayer_name': prayer,
    'owed_count': owed,
    'completed_count': completed,
    'updated_at': updatedAt.toIso8601String(),
  };

  test('syncQadaCounter pushes the local row (set + mark completed)', () async {
    await qadaDao().setOwed('fajr', 10);
    await qadaDao().markOneCompleted('fajr');

    await syncManager().syncQadaCounter('fajr');

    final remote = fakeService.qadaCountersByPrayer['fajr'];
    expect(remote, isNotNull);
    expect(remote!['owed_count'], 9);
    expect(remote['completed_count'], 1);
    expect(fakeService.callLog, contains('upsertQadaCounter:fajr'));
  });

  test('fullSync pull: newer remote row wins locally', () async {
    await qadaDao().setOwed('fajr', 3);
    fakeService.qadaCountersByPrayer['fajr'] = remoteRow(
      'fajr',
      owed: 99,
      updatedAt: DateTime.now().add(const Duration(days: 1)),
    );

    await syncManager().fullSync();

    final local = await qadaDao().getByPrayer('fajr');
    expect(local!.owedCount, 99);
  });

  test('fullSync pull: newer local row wins and is pushed up', () async {
    await qadaDao().setOwed('dhuhr', 5);
    fakeService.qadaCountersByPrayer['dhuhr'] = remoteRow(
      'dhuhr',
      owed: 3,
      updatedAt: DateTime.now().subtract(const Duration(days: 1)),
    );

    await syncManager().fullSync();

    final local = await qadaDao().getByPrayer('dhuhr');
    expect(local!.owedCount, 5);
    // The stale remote copy was overwritten with the local values.
    expect(fakeService.qadaCountersByPrayer['dhuhr']!['owed_count'], 5);
  });

  test('fullSync pull: remote-only row restores onto a fresh device', () async {
    fakeService.qadaCountersByPrayer['maghrib'] = remoteRow(
      'maghrib',
      owed: 4,
      completed: 2,
      updatedAt: DateTime.now(),
    );

    await syncManager().fullSync();

    final local = await qadaDao().getByPrayer('maghrib');
    expect(local, isNotNull);
    expect(local!.owedCount, 4);
    expect(local.completedCount, 2);
  });

  test('failed push lands in the outbox and fullSync retries it', () async {
    final outbox = container.read(syncOutboxDaoProvider);
    await qadaDao().setOwed('asr', 7);

    fakeService.failQadaPushes = true;
    await syncManager().syncQadaCounter('asr');
    expect(fakeService.qadaCountersByPrayer, isEmpty);
    expect(await outbox.getPendingKeys('qada_counters'), contains('asr'));

    fakeService.failQadaPushes = false;
    await syncManager().fullSync();

    expect(fakeService.qadaCountersByPrayer['asr']!['owed_count'], 7);
    expect(await outbox.getPendingKeys('qada_counters'), isEmpty);
  });
}
