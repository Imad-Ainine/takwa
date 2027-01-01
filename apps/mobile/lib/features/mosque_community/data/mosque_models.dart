import 'package:takwa/l10n/app_localizations.dart';

/// Models for the Mosque Community feature (Finder Plus layer):
/// curated mosque profiles enriched with events, weekly classes,
/// volunteer needs and community reviews. The plain OSM-based finder
/// in prayer/mosque_repository stays the "find what's near me" tool;
/// this layer answers "what happens at this mosque, and how do I join
/// in?" with bundled content plus locally-stored reviews/applications
/// (MosqueReviewsService / VolunteerService, SharedPreferences-backed
/// and shaped for a future Supabase sync).
class MosqueProfile {
  const MosqueProfile({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.cityEn,
    required this.cityAr,
    required this.addressEn,
    required this.addressAr,
    required this.lat,
    required this.lon,
    required this.phone,
    required this.aboutEn,
    required this.aboutAr,
    required this.donationEn,
    required this.donationAr,
  });

  final String id;
  final String nameEn;
  final String nameAr;
  final String cityEn;
  final String cityAr;
  final String addressEn;
  final String addressAr;
  final double lat;
  final double lon;
  final String phone;
  final String aboutEn;
  final String aboutAr;
  final String donationEn;
  final String donationAr;

  String name(bool isArabic) => isArabic ? nameAr : nameEn;
  String city(bool isArabic) => isArabic ? cityAr : cityEn;
  String address(bool isArabic) => isArabic ? addressAr : addressEn;
  String about(bool isArabic) => isArabic ? aboutAr : aboutEn;
  String donation(bool isArabic) => isArabic ? donationAr : donationEn;
}

enum MosqueEventType { lecture, iftaar, klass, eid, youth, charity }

/// Localized weekday name for an ISO day number (1 = Monday …
/// 7 = Sunday), reusing the app-wide `weekdayFull*` keys.
String mosqueWeekdayLabel(AppLocalizations l10n, int dayOfWeek) {
  return switch (dayOfWeek) {
    1 => l10n.weekdayFullMonday,
    2 => l10n.weekdayFullTuesday,
    3 => l10n.weekdayFullWednesday,
    4 => l10n.weekdayFullThursday,
    5 => l10n.weekdayFullFriday,
    6 => l10n.weekdayFullSaturday,
    _ => l10n.weekdayFullSunday,
  };
}

String mosqueEventTypeLabel(MosqueEventType type, AppLocalizations l10n) {
  return switch (type) {
    MosqueEventType.lecture => l10n.eventTypeLecture,
    MosqueEventType.iftaar => l10n.eventTypeIftaar,
    MosqueEventType.klass => l10n.eventTypeClass,
    MosqueEventType.eid => l10n.eventTypeEid,
    MosqueEventType.youth => l10n.eventTypeYouth,
    MosqueEventType.charity => l10n.eventTypeCharity,
  };
}

/// A one-off community event. [dayOffset] is days from "today" so the
/// bundled calendar always shows upcoming dates whenever it is opened.
class MosqueEvent {
  const MosqueEvent({
    required this.id,
    required this.mosqueId,
    required this.type,
    required this.titleEn,
    required this.titleAr,
    required this.descriptionEn,
    required this.descriptionAr,
    required this.dayOffset,
    required this.timeLabelEn,
    required this.timeLabelAr,
  });

  final String id;
  final String mosqueId;
  final MosqueEventType type;
  final String titleEn;
  final String titleAr;
  final String descriptionEn;
  final String descriptionAr;
  final int dayOffset;
  final String timeLabelEn;
  final String timeLabelAr;

  String title(bool isArabic) => isArabic ? titleAr : titleEn;
  String description(bool isArabic) =>
      isArabic ? descriptionAr : descriptionEn;
  String timeLabel(bool isArabic) =>
      isArabic ? timeLabelAr : timeLabelEn;

  DateTime date([DateTime? now]) {
    final base = now ?? DateTime.now();
    final today = DateTime(base.year, base.month, base.day);
    return today.add(Duration(days: dayOffset));
  }
}

/// A recurring weekly class at a mosque. [dayOfWeek] follows ISO:
/// 1 = Monday … 7 = Sunday (same as DateTime.weekday).
class WeeklyClass {
  const WeeklyClass({
    required this.id,
    required this.mosqueId,
    required this.dayOfWeek,
    required this.titleEn,
    required this.titleAr,
    required this.timeLabelEn,
    required this.timeLabelAr,
    required this.levelEn,
    required this.levelAr,
  });

  final String id;
  final String mosqueId;
  final int dayOfWeek;
  final String titleEn;
  final String titleAr;
  final String timeLabelEn;
  final String timeLabelAr;
  final String levelEn;
  final String levelAr;

  String title(bool isArabic) => isArabic ? titleAr : titleEn;
  String timeLabel(bool isArabic) =>
      isArabic ? timeLabelAr : timeLabelEn;
  String level(bool isArabic) => isArabic ? levelAr : levelEn;
}

/// A concrete way to volunteer at a mosque, with limited spots.
class VolunteerNeed {
  const VolunteerNeed({
    required this.id,
    required this.mosqueId,
    required this.titleEn,
    required this.titleAr,
    required this.descriptionEn,
    required this.descriptionAr,
    required this.spotsTotal,
  });

  final String id;
  final String mosqueId;
  final String titleEn;
  final String titleAr;
  final String descriptionEn;
  final String descriptionAr;
  final int spotsTotal;

  String title(bool isArabic) => isArabic ? titleAr : titleEn;
  String description(bool isArabic) =>
      isArabic ? descriptionAr : descriptionEn;
}

/// A community review of a mosque. Seeded reviews ship in the bundle;
/// the signed-in user's own reviews are stored locally first
/// (MosqueReviewsService) ready for a future `mosque_reviews` table.
class MosqueReview {
  const MosqueReview({
    required this.id,
    required this.mosqueId,
    required this.authorName,
    required this.rating,
    required this.textEn,
    required this.textAr,
    required this.daysAgo,
    this.isMine = false,
  });

  final String id;
  final String mosqueId;
  final String authorName;

  /// 1 (poor) – 5 (excellent).
  final int rating;
  final String textEn;
  final String textAr;
  final int daysAgo;
  final bool isMine;

  String text(bool isArabic) => isArabic ? textAr : textEn;

  Map<String, dynamic> toJson() => {
    'id': id,
    'mosqueId': mosqueId,
    'authorName': authorName,
    'rating': rating,
    'textEn': textEn,
    'textAr': textAr,
    'daysAgo': daysAgo,
    'isMine': isMine,
  };

  factory MosqueReview.fromJson(Map<String, dynamic> json) => MosqueReview(
    id: json['id'] as String? ?? '',
    mosqueId: json['mosqueId'] as String? ?? '',
    authorName: json['authorName'] as String? ?? '',
    rating: (json['rating'] as num?)?.toInt() ?? 5,
    textEn: json['textEn'] as String? ?? '',
    textAr: json['textAr'] as String? ?? '',
    daysAgo: (json['daysAgo'] as num?)?.toInt() ?? 0,
    isMine: json['isMine'] as bool? ?? false,
  );

  MosqueReview copyWith({String? id}) => MosqueReview(
    id: id ?? this.id,
    mosqueId: mosqueId,
    authorName: authorName,
    rating: rating,
    textEn: textEn,
    textAr: textAr,
    daysAgo: daysAgo,
    isMine: isMine,
  );

  /// Maps a `mosque_reviews` server row (snake_case columns).
  /// [daysAgo] is derived from `created_at` against [now] so server
  /// reviews render with the same "N days ago" label as seeded ones.
  factory MosqueReview.fromServerRow(
    Map<String, dynamic> row, {
    bool isMine = false,
    DateTime? now,
  }) {
    final created = DateTime.tryParse(row['created_at'] as String? ?? '');
    final reference = now ?? DateTime.now();
    final days = created == null
        ? 0
        : reference.difference(created).inDays.clamp(0, 1 << 30);
    return MosqueReview(
      id: row['id'] as String? ?? '',
      mosqueId: row['mosque_id'] as String? ?? '',
      authorName: row['author_name'] as String? ?? '',
      rating: (row['rating'] as num?)?.toInt() ?? 5,
      textEn: row['text_en'] as String? ?? '',
      textAr: row['text_ar'] as String? ?? '',
      daysAgo: days,
      isMine: isMine,
    );
  }
}
