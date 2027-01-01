/// Models for the Ritual Guides feature: Hajj & Umrah companion,
/// Wudu & Salah guide, Janaza guide, plus (in word_by_word_data) the
/// Qur'an word-by-word/tadabbur study data.
///
/// A [Guide] is an ordered walkthrough of [GuideStep]s. Each step
/// carries bilingual titles/descriptions, an optional du'a (Arabic
/// text + transliteration + translation), an optional practical tip,
/// and an optional SalahIcons illustration id (see Salah3DIcon).
/// Progress through guides is tracked locally by
/// RitualProgressService.
class GuideStep {
  const GuideStep({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.descriptionEn,
    required this.descriptionAr,
    this.duaArabic,
    this.duaTransliteration,
    this.duaTranslationEn,
    this.duaTranslationAr,
    this.tipEn,
    this.tipAr,
    this.assetId,
    this.isObligatory = false,
  });

  final String id;
  final String titleEn;
  final String titleAr;
  final String descriptionEn;
  final String descriptionAr;

  /// Arabic du'a/recitation for this step, when the step has one.
  final String? duaArabic;

  /// Romanized pronunciation of [duaArabic].
  final String? duaTransliteration;

  /// Meaning of the du'a in English / Arabic.
  final String? duaTranslationEn;
  final String? duaTranslationAr;

  /// A short practical tip for performing the step well.
  final String? tipEn;
  final String? tipAr;

  /// SalahIcons illustration id (assets/salah3d/<id>.png), if any.
  final String? assetId;

  /// Whether the step is an obligatory part of the rite (used by the
  /// Wudu guide to mark the fard washing/wiping duties).
  final bool isObligatory;

  String title(bool isArabic) => isArabic ? titleAr : titleEn;
  String description(bool isArabic) => isArabic ? descriptionAr : descriptionEn;
  String? tip(bool isArabic) => isArabic ? tipAr : tipEn;
  String? duaTranslation(bool isArabic) =>
      isArabic ? duaTranslationAr : duaTranslationEn;
}

/// An ordered ritual walkthrough (Hajj, Umrah, Wudu, Salah, Janaza).
class Guide {
  const Guide({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.subtitleEn,
    required this.subtitleAr,
    required this.assetId,
    required this.steps,
  });

  final String id;
  final String titleEn;
  final String titleAr;
  final String subtitleEn;
  final String subtitleAr;

  /// SalahIcons illustration id for the guide card/screen header.
  final String assetId;

  /// Ordered steps of the rite.
  final List<GuideStep> steps;

  String title(bool isArabic) => isArabic ? titleAr : titleEn;
  String subtitle(bool isArabic) => isArabic ? subtitleAr : subtitleEn;

  GuideStep? stepById(String stepId) {
    for (final step in steps) {
      if (step.id == stepId) return step;
    }
    return null;
  }
}
