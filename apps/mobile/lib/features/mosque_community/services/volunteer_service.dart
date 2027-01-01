import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:takwa/core/supabase/supabase_service.dart';

import '../data/mosque_volunteers.dart';

/// Inserts one application server-side.
typedef VolunteerApplier =
    Future<void> Function({required String needId, required String mosqueId});

/// Deletes one application server-side.
typedef VolunteerCanceller = Future<void> Function(String needId);

/// Fetches the caller's server-side applications (raw rows).
typedef VolunteerApplicationsFetcher =
    Future<List<Map<String, dynamic>>> Function();

/// Local-first store of the user's volunteer applications, synced to
/// the `volunteer_applications` table (migration
/// 20261001120500_add_mosque_reviews_volunteers_and_admins.sql) when a
/// remote is wired — so the mosque (its admins) can actually receive
/// them.
///
/// Applying persists locally first (SharedPreferences key
/// `volunteer_applications_v1`, as before) and pushes best-effort;
/// cancelling removes locally and remotely. [syncApplications] folds
/// server-side applications back into the local map, which is how a
/// reinstall or second device restores them. Every remote failure is
/// swallowed: the local record stays authoritative for the UI.
class VolunteerService {
  VolunteerService(
    this._prefs, {
    this.remoteApply,
    this.remoteCancel,
    this.remoteFetchMine,
  });

  factory VolunteerService.fromSupabase(
    SharedPreferences prefs,
    SupabaseService service,
  ) => VolunteerService(
    prefs,
    remoteApply: service.applyToVolunteer,
    remoteCancel: service.cancelVolunteerApplication,
    remoteFetchMine: service.getMyVolunteerApplications,
  );

  final SharedPreferences _prefs;
  final VolunteerApplier? remoteApply;
  final VolunteerCanceller? remoteCancel;
  final VolunteerApplicationsFetcher? remoteFetchMine;

  static const _key = 'volunteer_applications_v1';

  static Future<VolunteerService> create({SupabaseService? supabase}) async {
    final prefs = await SharedPreferences.getInstance();
    return supabase == null
        ? VolunteerService(prefs)
        : VolunteerService.fromSupabase(prefs, supabase);
  }

  Map<String, String> _load() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const {};
      return {
        for (final item in decoded)
          if (item is Map<String, dynamic> && item['needId'] is String)
            item['needId'] as String: item['appliedAt'] as String? ?? '',
      };
    } catch (_) {
      return const {};
    }
  }

  Set<String> appliedNeedIds() => _load().keys.toSet();

  bool isApplied(String needId) => _load().containsKey(needId);

  /// The bundled mosque owning [needId], used to fill the server
  /// row's mosque column when the caller didn't pass one.
  static String? mosqueIdForNeed(String needId) {
    for (final need in kVolunteerNeeds) {
      if (need.id == needId) return need.mosqueId;
    }
    return null;
  }

  Future<void> apply(String needId, {String? mosqueId}) async {
    final current = {..._load()};
    if (current.containsKey(needId)) return;
    current[needId] = DateTime.now().toIso8601String();
    await _save(current);

    final applier = remoteApply;
    if (applier != null) {
      final resolvedMosqueId = mosqueId ?? mosqueIdForNeed(needId);
      if (resolvedMosqueId != null) {
        try {
          await applier(needId: needId, mosqueId: resolvedMosqueId);
        } catch (_) {
          // Offline (or signed out): local record stays as the queue.
        }
      }
    }
  }

  Future<void> cancel(String needId) async {
    final current = {..._load()};
    current.remove(needId);
    await _save(current);

    final canceller = remoteCancel;
    if (canceller != null) {
      try {
        await canceller(needId);
      } catch (_) {
        // Local record already removed.
      }
    }
  }

  /// Unions server-side applications into the local map (existing
  /// local timestamps win) and returns the applied need ids.
  Future<Set<String>> syncApplications() async {
    final fetcher = remoteFetchMine;
    if (fetcher == null) return appliedNeedIds();
    try {
      final rows = await fetcher();
      final current = {..._load()};
      var changed = false;
      for (final row in rows) {
        final needId = row['need_id'] as String?;
        if (needId == null || current.containsKey(needId)) continue;
        current[needId] = row['created_at'] as String? ?? '';
        changed = true;
      }
      if (changed) await _save(current);
    } catch (_) {
      // Keep showing the local record.
    }
    return appliedNeedIds();
  }

  Future<void> _save(Map<String, String> applications) async {
    await _prefs.setString(
      _key,
      jsonEncode([
        for (final e in applications.entries)
          {'needId': e.key, 'appliedAt': e.value},
      ]),
    );
  }
}
