import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Local-first store of the user's volunteer applications.
///
/// Applying persists the need id under `volunteer_applications_v1`
/// (same SharedPreferences pattern as AskScholarService) until mosques
/// can receive applications through a backend; the stored shape
/// ({needId, appliedAt}) maps directly onto a future
/// `volunteer_applications` table row.
class VolunteerService {
  VolunteerService(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'volunteer_applications_v1';

  static Future<VolunteerService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return VolunteerService(prefs);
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

  Future<void> apply(String needId) async {
    final current = {..._load()};
    if (current.containsKey(needId)) return;
    current[needId] = DateTime.now().toIso8601String();
    await _save(current);
  }

  Future<void> cancel(String needId) async {
    final current = {..._load()};
    current.remove(needId);
    await _save(current);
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
