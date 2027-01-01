import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/family_prayer_models.dart';

/// yyyy-MM-dd key for a date (same format as challenge check-ins).
String familyPrayerDayKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

/// Local-first store for tracking the family's five daily prayers
/// together. Members and check-offs persist in SharedPreferences
/// under `family_prayer_v1`; check-offs are keyed by day so history
/// accumulates naturally for the weekly view.
class FamilyPrayerService {
  FamilyPrayerService(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'family_prayer_v1';

  static Future<FamilyPrayerService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return FamilyPrayerService(prefs);
  }

  FamilyPrayerData load() {
    final raw = _prefs.getString(_key);
    const empty = FamilyPrayerData(members: [], checks: {});
    if (raw == null || raw.isEmpty) return empty;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return empty;
      final members = [
        for (final m in (decoded['members'] as List? ?? const []))
          if (m is Map<String, dynamic>) FamilyMember.fromJson(m),
      ];
      final checks = <String, Map<String, Map<String, bool>>>{};
      final rawChecks = decoded['checks'];
      if (rawChecks is Map<String, dynamic>) {
        for (final dayEntry in rawChecks.entries) {
          final memberMap = <String, Map<String, bool>>{};
          final rawMembers = dayEntry.value;
          if (rawMembers is Map<String, dynamic>) {
            for (final memberEntry in rawMembers.entries) {
              final prayers = <String, bool>{};
              final rawPrayers = memberEntry.value;
              if (rawPrayers is Map<String, dynamic>) {
                for (final p in rawPrayers.entries) {
                  if (p.value is bool) prayers[p.key] = p.value as bool;
                }
              }
              memberMap[memberEntry.key] = prayers;
            }
          }
          checks[dayEntry.key] = memberMap;
        }
      }
      return FamilyPrayerData(members: members, checks: checks);
    } catch (_) {
      return empty;
    }
  }

  Future<void> _save(FamilyPrayerData data) async {
    await _prefs.setString(
      _key,
      jsonEncode({
        'members': [for (final m in data.members) m.toJson()],
        'checks': data.checks,
      }),
    );
  }

  /// Adds a family member and returns the updated data.
  Future<FamilyPrayerData> addMember(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return load();
    final data = load();
    final member = FamilyMember(
      id: 'm-${DateTime.now().microsecondsSinceEpoch}',
      name: trimmed,
    );
    final updated = data.copyWith(members: [...data.members, member]);
    await _save(updated);
    return updated;
  }

  /// Removes a member and purges their check-offs everywhere.
  Future<FamilyPrayerData> removeMember(String memberId) async {
    final data = load();
    final checks = <String, Map<String, Map<String, bool>>>{};
    for (final day in data.checks.entries) {
      final members = {...day.value}..remove(memberId);
      checks[day.key] = members;
    }
    final updated = data.copyWith(
      members: [for (final m in data.members) if (m.id != memberId) m],
      checks: checks,
    );
    await _save(updated);
    return updated;
  }

  /// Toggles one prayer's check-off for a member on [dateKey].
  Future<FamilyPrayerData> toggle({
    required String memberId,
    required String prayerKey,
    required String dateKey,
  }) async {
    final data = load();
    final checks = {
      for (final day in data.checks.entries)
        day.key: {
          for (final m in day.value.entries)
            m.key: {...m.value},
        },
    };
    final dayMap = checks.putIfAbsent(dateKey, () => {});
    final memberMap = dayMap.putIfAbsent(memberId, () => {});
    final current = memberMap[prayerKey] ?? false;
    memberMap[prayerKey] = !current;
    final updated = data.copyWith(checks: checks);
    await _save(updated);
    return updated;
  }
}
