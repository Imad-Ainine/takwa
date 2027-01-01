import 'package:quran_library/quran_library.dart' as ql;

import '../../quran/data/quran_data.dart';
import 'verse_models.dart';

/// Read-only access to the full Qur'an text shipped inside quran_library
/// (the same corpus the reader and audio engine use), plus surah names
/// from the app's own [kSurahData] table.
///
/// The corpus is built lazily on first use and cached: 6,236 verses is
/// cheap to walk once, and every search/theme/reflection screen shares it.
class QuranCorpus {
  QuranCorpus._();

  static List<VerseText>? _cache;
  static Map<String, VerseText>? _byLabel;

  /// All 6,236 verses (empty if the library has not been initialized yet —
  /// screens surface their loading/empty state in that case rather than
  /// crashing).
  static List<VerseText> all() {
    final cached = _cache;
    if (cached != null) return cached;
    final built = _build();
    _cache = built;
    _byLabel = {for (final v in built) v.ref.label: v};
    return built;
  }

  static List<VerseText> _build() {
    try {
      final surahs = ql.QuranLibrary.quranCtrl.surahs;
      final out = <VerseText>[];
      for (var i = 0; i < surahs.length; i++) {
        for (final a in surahs[i].ayahs) {
          out.add(
            VerseText(
              ref: VerseRef(surah: i + 1, ayah: a.ayahNumber),
              text: a.text,
              page: a.page,
              uqNumber: a.ayahUQNumber,
            ),
          );
        }
      }
      return out;
    } catch (_) {
      // Library not initialized (e.g. a unit test that never calls the
      // reader's setup) — callers treat an empty corpus as "no data".
      return const [];
    }
  }

  /// Verse text for [ref], or null when the ref is out of range.
  static VerseText? byRef(VerseRef ref) {
    all();
    return _byLabel?[ref.label];
  }

  /// Verse texts for a list of refs, skipping any that don't resolve.
  static List<VerseText> byRefs(Iterable<VerseRef> refs) {
    final out = <VerseText>[];
    for (final ref in refs) {
      final v = byRef(ref);
      if (v != null) out.add(v);
    }
    return out;
  }

  static String surahNameEn(int surahNumber) {
    if (surahNumber < 1 || surahNumber > kSurahData.length) return '';
    return kSurahData[surahNumber - 1].nameEn;
  }

  static String surahNameAr(int surahNumber) {
    if (surahNumber < 1 || surahNumber > kSurahData.length) return '';
    return kSurahData[surahNumber - 1].nameAr;
  }

  /// True when [ref] points at a verse that actually exists — curators of
  /// the themes/reflections datasets rely on this (and the unit tests pin
  /// every curated ref against [kSurahData] ayah counts).
  static bool isValidRef(VerseRef ref) {
    if (ref.surah < 1 || ref.surah > kSurahData.length) return false;
    return ref.ayah >= 1 &&
        ref.ayah <= kSurahData[ref.surah - 1].ayahCount;
  }
}
