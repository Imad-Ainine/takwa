import '../../quran/data/quran_data.dart';
import '../data/quran_corpus.dart';
import '../data/quran_themes.dart';
import '../data/verse_models.dart';

/// How the user is searching: raw verse text, surah names, or topics.
enum QuranSearchMode { verses, surahs, themes }

/// Normalizes text for forgiving Arabic (and Latin) search:
///
/// - strips vowel marks (tashkeel), superscript alef and tatweel, so
///   `الرحمن` written with or without diacritics matches both ways;
/// - unifies alef forms (`أ إ آ` → `ا`), `ى` → `ي`, `ة` → `ه`, `ؤ` → `و`,
///   `ئ` → `ي` — the variants people actually type on phone keyboards;
/// - lowercases Latin text and drops hyphens, so `al-baqarah`,
///   `Al Baqarah` and `albaqarah` all match the surah name.
String normalizeSearchText(String input) {
  final buf = StringBuffer();
  for (final rune in input.runes) {
    final ch = String.fromCharCode(rune);
    // Arabic vowel marks, superscript alef, tatweel, Quranic annotation marks.
    if ((rune >= 0x064B && rune <= 0x0652) ||
        rune == 0x0670 ||
        rune == 0x0640 ||
        (rune >= 0x06D6 && rune <= 0x06ED)) {
      continue;
    }
    buf.write(switch (ch) {
      'أ' || 'إ' || 'آ' => 'ا',
      'ى' => 'ي',
      'ة' => 'ه',
      'ؤ' => 'و',
      'ئ' => 'ي',
      '-' => '',
      _ => ch,
    });
  }
  return buf.toString().toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Search over the Qur'an corpus: by verse text/reference, by surah name,
/// and by topic (theme). The corpus is injectable so unit tests can run
/// against a tiny fake instead of quran_library's full text.
class QuranSearchService {
  QuranSearchService({List<VerseText>? corpus})
      : _corpus = corpus ?? QuranCorpus.all();

  final List<VerseText> _corpus;

  /// Normalized verse texts, computed once per service instance — the
  /// screen creates one service and reuses it for every keystroke.
  List<String>? _normalized;

  List<String> get _normalizedCorpus =>
      _normalized ??= [for (final v in _corpus) normalizeSearchText(v.text)];

  static final RegExp _refPattern = RegExp(r'^(\d{1,3})\s*[:：]\s*(\d{1,3})$');

  /// Parses a `2:255`-style reference, or null when [query] is not one.
  static VerseRef? parseReference(String query) {
    final m = _refPattern.firstMatch(query.trim());
    if (m == null) return null;
    return VerseRef(
      surah: int.parse(m.group(1)!),
      ayah: int.parse(m.group(2)!),
    );
  }

  /// Verse-text search. A `surah:ayah` reference jumps straight to that
  /// verse; otherwise every verse whose normalized text contains the
  /// normalized query is returned, in mushaf order.
  List<VerseText> searchVerses(String query) {
    final q = query.trim();
    if (q.isEmpty) return const [];
    final ref = parseReference(q);
    if (ref != null) {
      return [
        for (final v in _corpus)
          if (v.ref == ref) v,
      ];
    }
    final needle = normalizeSearchText(q);
    if (needle.isEmpty) return const [];
    final normalized = _normalizedCorpus;
    return [
      for (var i = 0; i < _corpus.length; i++)
        if (normalized[i].contains(needle)) _corpus[i],
    ];
  }

  /// Surah-name search over both English and Arabic names.
  List<SurahMeta> searchSurahs(String query) {
    final needle = normalizeSearchText(query);
    if (needle.isEmpty) return const [];
    return [
      for (final meta in kSurahData)
        if (normalizeSearchText(meta.nameEn).contains(needle) ||
            normalizeSearchText(meta.nameAr).contains(needle) ||
            meta.number.toString() == query.trim())
          meta,
    ];
  }

  /// Topic search over [kQuranThemes] titles, descriptions and keywords.
  List<QuranTheme> searchThemes(String query) {
    final needle = normalizeSearchText(query);
    if (needle.isEmpty) return const [];
    bool matches(QuranTheme t) =>
        normalizeSearchText(t.titleEn).contains(needle) ||
        normalizeSearchText(t.titleAr).contains(needle) ||
        t.keywordsEn.any((k) => normalizeSearchText(k).contains(needle)) ||
        t.keywordsAr.any((k) => normalizeSearchText(k).contains(needle)) ||
        normalizeSearchText(t.descriptionEn).contains(needle) ||
        normalizeSearchText(t.descriptionAr).contains(needle);
    return [for (final t in kQuranThemes) if (matches(t)) t];
  }
}
