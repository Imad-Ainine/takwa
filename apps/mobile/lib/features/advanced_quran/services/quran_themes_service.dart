import '../data/quran_corpus.dart';
import '../data/quran_themes.dart';
import '../data/verse_models.dart';
import 'quran_search_service.dart';

/// Read access to the curated theme dataset: listing, lookup, topic
/// search (sharing the search service's Arabic normalization), and
/// resolving a theme's verse references to actual verse texts.
class QuranThemesService {
  const QuranThemesService();

  List<QuranTheme> allThemes() => kQuranThemes;

  QuranTheme? themeById(String id) {
    for (final t in kQuranThemes) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Themes whose title/description/keywords match [query] in either
  /// language. An empty query returns every theme.
  List<QuranTheme> searchThemes(String query) {
    final needle = normalizeSearchText(query);
    if (needle.isEmpty) return kQuranThemes;
    bool hit(String s) => normalizeSearchText(s).contains(needle);
    return [
      for (final t in kQuranThemes)
        if (hit(t.titleEn) ||
            hit(t.titleAr) ||
            hit(t.descriptionEn) ||
            hit(t.descriptionAr) ||
            t.keywordsEn.any(hit) ||
            t.keywordsAr.any(hit))
          t,
    ];
  }

  /// The verse texts of [theme], in dataset order. Refs that don't
  /// resolve (library not initialized yet) are skipped rather than
  /// crashing the detail screen.
  List<VerseText> versesOf(QuranTheme theme) => QuranCorpus.byRefs(theme.refs);
}
