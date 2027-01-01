/// One era bucket on a timeline (e.g. "Makkan period", "Umayyad era").
class TimelineEra {
  final String id;
  final String titleEn;
  final String titleAr;

  const TimelineEra({required this.id, required this.titleEn, required this.titleAr});
}

/// One dated event on the Seerah or Islamic-history timeline.
///
/// [sortYear] is a sortable numeric year (CE; negative not needed — the
/// datasets start at 571 CE) used to guarantee chronological order,
/// while [yearLabelEn]/[yearLabelAr] carry the display form ("571 CE",
/// "before 622 CE", "632 CE / 11 AH" style labels live in the text).
class TimelineEvent {
  final String id;
  final String eraId;
  final int sortYear;
  final String yearLabelEn;
  final String yearLabelAr;
  final String titleEn;
  final String titleAr;
  final String descriptionEn;
  final String descriptionAr;

  const TimelineEvent({
    required this.id,
    required this.eraId,
    required this.sortYear,
    required this.yearLabelEn,
    required this.yearLabelAr,
    required this.titleEn,
    required this.titleAr,
    required this.descriptionEn,
    required this.descriptionAr,
  });
}

/// Localized (EN/AR) labels for a timeline era id. Falls back to the id
/// itself so a new era never renders blank.
String timelineEraTitle(String eraId, List<TimelineEra> eras, bool isArabic) {
  for (final era in eras) {
    if (era.id == eraId) return isArabic ? era.titleAr : era.titleEn;
  }
  return eraId;
}
