import 'package:flutter/material.dart';

import 'package:takwa/core/routes/app_routes.dart';
import 'package:takwa/core/theme/app_theme.dart';
import '../../data/quran_corpus.dart';
import '../../data/verse_models.dart';

/// Opens [verse] in the Qur'an reader at its exact ayah.
void openVerseInReader(BuildContext context, VerseText verse) {
  Navigator.pushNamed(
    context,
    Routes.quranReader,
    arguments: {
      'initialSurah': verse.ref.surah,
      'initialAyahUQNumber': verse.uqNumber,
    },
  );
}

/// Opens a surah in the reader at its first verse.
void openSurahInReader(BuildContext context, int surahNumber) {
  Navigator.pushNamed(
    context,
    Routes.quranReader,
    arguments: {'initialSurah': surahNumber},
  );
}

/// A card showing one verse: surah name + reference header, Arabic text
/// in Amiri, and an optional inline highlight of the matched query.
class VerseCard extends StatelessWidget {
  const VerseCard({
    super.key,
    required this.verse,
    this.onTap,
    this.highlightQuery,
    this.maxLines,
  });

  final VerseText verse;
  final VoidCallback? onTap;
  final String? highlightQuery;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ref = verse.ref;
    final header =
        '${QuranCorpus.surahNameEn(ref.surah)} • ${ref.label}';

    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap ?? () => openVerseInReader(context, verse),
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: colors.gold.withValues(alpha: 0.25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs,
                    ),
                    decoration: BoxDecoration(
                      color: colors.goldDim,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Text(
                      ref.label,
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(
                            color: colors.goldText,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      header,
                      style: Theme.of(context).textTheme.labelLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    QuranCorpus.surahNameAr(ref.surah),
                    style: const TextStyle(fontFamily: 'Amiri', fontSize: 16),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              _verseText(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _verseText(BuildContext context) {
    const baseStyle = TextStyle(fontFamily: 'Amiri', fontSize: 20, height: 1.9);
    final query = highlightQuery?.trim() ?? '';
    if (query.isEmpty) {
      return Text(
        verse.text,
        style: baseStyle,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
      );
    }
    // Highlight the first literal occurrence (Arabic script is unaffected
    // by case; Latin queries fold case). Normalized matches that only
    // appear after diacritic stripping simply render unhighlighted.
    final lowerText = verse.text.toLowerCase();
    final idx = lowerText.indexOf(query.toLowerCase());
    if (idx < 0) {
      return Text(
        verse.text,
        style: baseStyle,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
      );
    }
    final end = idx + query.length;
    final highlight = baseStyle.copyWith(
      backgroundColor: context.colors.gold.withValues(alpha: 0.35),
      fontWeight: FontWeight.bold,
    );
    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          if (idx > 0) TextSpan(text: verse.text.substring(0, idx)),
          TextSpan(text: verse.text.substring(idx, end), style: highlight),
          if (end < verse.text.length)
            TextSpan(text: verse.text.substring(end)),
        ],
      ),
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
  }
}
