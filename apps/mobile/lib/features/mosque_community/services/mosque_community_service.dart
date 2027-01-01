import '../data/mosque_events.dart';
import '../data/mosque_models.dart';
import '../data/mosque_profiles.dart';
import '../data/mosque_volunteers.dart';

/// Read access to the bundled Mosque Community datasets with
/// sorting/filtering/search applied in one place.
class MosqueCommunityService {
  const MosqueCommunityService();

  List<MosqueProfile> mosques() => kMosqueProfiles;

  MosqueProfile? mosqueById(String id) {
    for (final m in kMosqueProfiles) {
      if (m.id == id) return m;
    }
    return null;
  }

  /// Case-insensitive search over mosque and city names (both languages).
  List<MosqueProfile> searchMosques(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return kMosqueProfiles;
    return [
      for (final m in kMosqueProfiles)
        if (m.nameEn.toLowerCase().contains(q) ||
            m.nameAr.toLowerCase().contains(q) ||
            m.cityEn.toLowerCase().contains(q) ||
            m.cityAr.toLowerCase().contains(q))
          m,
    ];
  }

  /// Upcoming events for one mosque, soonest first.
  List<MosqueEvent> eventsForMosque(String mosqueId) {
    final events = [
      for (final e in kMosqueEvents)
        if (e.mosqueId == mosqueId) e,
    ];
    events.sort((a, b) => a.dayOffset.compareTo(b.dayOffset));
    return events;
  }

  /// All upcoming events (the community calendar), soonest first,
  /// optionally restricted to one [type].
  List<MosqueEvent> allUpcomingEvents({MosqueEventType? type}) {
    final events = [
      for (final e in kMosqueEvents)
        if (type == null || e.type == type) e,
    ];
    events.sort((a, b) {
      final byDay = a.dayOffset.compareTo(b.dayOffset);
      return byDay != 0 ? byDay : a.id.compareTo(b.id);
    });
    return events;
  }

  /// Weekly classes for one mosque, ordered Monday → Sunday.
  List<WeeklyClass> classesForMosque(String mosqueId) {
    final classes = [
      for (final c in kWeeklyClasses)
        if (c.mosqueId == mosqueId) c,
    ];
    classes.sort((a, b) => a.dayOfWeek.compareTo(b.dayOfWeek));
    return classes;
  }

  List<VolunteerNeed> volunteerNeeds({String? mosqueId}) {
    if (mosqueId == null) return kVolunteerNeeds;
    return [for (final n in kVolunteerNeeds) if (n.mosqueId == mosqueId) n];
  }

  VolunteerNeed? volunteerNeedById(String id) {
    for (final n in kVolunteerNeeds) {
      if (n.id == id) return n;
    }
    return null;
  }

  MosqueEvent? eventById(String id) {
    for (final e in kMosqueEvents) {
      if (e.id == id) return e;
    }
    return null;
  }

  List<MosqueEventType> get eventTypes => MosqueEventType.values;
}

/// Average star rating for a mosque over [reviews] (0 when none).
/// Rounded to one decimal for display.
double averageRating(List<MosqueReview> reviews) {
  if (reviews.isEmpty) return 0;
  final total = reviews.fold<int>(0, (sum, r) => sum + r.rating);
  return (total / reviews.length * 10).round() / 10;
}
