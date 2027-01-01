import '../data/fiqh_topics.dart';
import '../data/history_events.dart';
import '../data/seerah_events.dart';
import '../data/timeline_models.dart';

/// Read access to the education datasets (Seerah timeline, Islamic
/// history timeline, Fiqh encyclopedia) with sorting/filtering/search
/// applied in one place so screens stay dumb.
class EducationContentService {
  const EducationContentService();

  // ── Seerah ────────────────────────────────────────────────

  List<TimelineEra> seerahEras() => kSeerahEras;

  /// Seerah events in chronological order, optionally only [eraId].
  List<TimelineEvent> seerahEvents({String? eraId}) => _sorted(
    kSeerahEvents,
    eraId: eraId,
  );

  TimelineEvent? seerahEventById(String id) => _byId(kSeerahEvents, id);

  // ── Islamic history ───────────────────────────────────────

  List<TimelineEra> historyEras() => kHistoryEras;

  List<TimelineEvent> historyEvents({String? eraId}) => _sorted(
    kHistoryEvents,
    eraId: eraId,
  );

  TimelineEvent? historyEventById(String id) => _byId(kHistoryEvents, id);

  // ── Fiqh encyclopedia ─────────────────────────────────────

  List<FiqhTopic> fiqhTopics() => kFiqhTopics;

  FiqhTopic? fiqhTopicById(String id) {
    for (final t in kFiqhTopics) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Topic search over titles/intros (both languages) and ruling titles.
  List<FiqhTopic> searchFiqhTopics(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return kFiqhTopics;
    bool hit(String s) => s.toLowerCase().contains(q);
    return [
      for (final t in kFiqhTopics)
        if (hit(t.titleEn) ||
            hit(t.titleAr) ||
            hit(t.introEn) ||
            hit(t.introAr) ||
            t.points.any((p) => hit(p.titleEn) || hit(p.titleAr)))
          t,
    ];
  }

  // ── helpers ───────────────────────────────────────────────

  List<TimelineEvent> _sorted(List<TimelineEvent> source, {String? eraId}) {
    final events = [
      for (final e in source)
        if (eraId == null || eraId.isEmpty || e.eraId == eraId) e,
    ];
    events.sort((a, b) {
      final byYear = a.sortYear.compareTo(b.sortYear);
      return byYear != 0 ? byYear : a.id.compareTo(b.id);
    });
    return events;
  }

  TimelineEvent? _byId(List<TimelineEvent> source, String id) {
    for (final e in source) {
      if (e.id == id) return e;
    }
    return null;
  }
}
