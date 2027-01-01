import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// One guide's local progress: which steps are marked done, and the
/// step the user was last looking at (so a walkthrough can scroll
/// back to where they stopped).
class GuideProgress {
  const GuideProgress({this.completedStepIds = const {}, this.lastStepId});

  final Set<String> completedStepIds;
  final String? lastStepId;

  bool isCompleted(String stepId) => completedStepIds.contains(stepId);

  double ratioFor(int totalSteps) =>
      totalSteps == 0 ? 0 : completedStepIds.length / totalSteps;

  GuideProgress toggled(String stepId) {
    final next = {...completedStepIds};
    if (!next.remove(stepId)) next.add(stepId);
    return GuideProgress(completedStepIds: next, lastStepId: lastStepId);
  }

  GuideProgress withLastStep(String? stepId) =>
      GuideProgress(completedStepIds: completedStepIds, lastStepId: stepId);

  Map<String, dynamic> toJson() => {
    'completed': completedStepIds.toList(),
    'lastStepId': lastStepId,
  };

  factory GuideProgress.fromJson(Map<String, dynamic> json) => GuideProgress(
    completedStepIds: {
      for (final id in (json['completed'] as List? ?? const []))
        if (id is String) id,
    },
    lastStepId: json['lastStepId'] as String?,
  );
}

/// Local-first progress store for the ritual guides.
///
/// Persists, per guide, the completed step ids and the last-viewed
/// step under `ritual_progress_v1` (same SharedPreferences pattern
/// as the other feature services). Purely on-device: guide progress
/// is personal preparation, not shared data.
class RitualProgressService {
  RitualProgressService(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'ritual_progress_v1';

  static Future<RitualProgressService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return RitualProgressService(prefs);
  }

  Map<String, GuideProgress> loadAll() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return const {};
      return {
        for (final entry in decoded.entries)
          if (entry.value is Map<String, dynamic>)
            entry.key: GuideProgress.fromJson(
              entry.value as Map<String, dynamic>,
            ),
      };
    } catch (_) {
      return const {};
    }
  }

  GuideProgress progressFor(String guideId) =>
      loadAll()[guideId] ?? const GuideProgress();

  Future<void> _save(Map<String, GuideProgress> all) async {
    await _prefs.setString(
      _key,
      jsonEncode({
        for (final entry in all.entries) entry.key: entry.value.toJson(),
      }),
    );
  }

  Future<void> _update(String guideId, GuideProgress Function(GuideProgress) f) async {
    final all = {...loadAll()};
    all[guideId] = f(all[guideId] ?? const GuideProgress());
    await _save(all);
  }

  /// Marks (or unmarks) one step done.
  Future<void> toggleComplete(String guideId, String stepId) =>
      _update(guideId, (p) => p.toggled(stepId));

  /// Records the step the user is currently viewing.
  Future<void> setLastStep(String guideId, String stepId) =>
      _update(guideId, (p) => p.withLastStep(stepId));

  /// Clears all progress for one guide.
  Future<void> resetGuide(String guideId) async {
    final all = {...loadAll()}..remove(guideId);
    await _save(all);
  }
}
