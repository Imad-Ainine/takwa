import 'package:flutter/material.dart';

import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../data/quran_corpus.dart';
import '../../data/quran_themes.dart';
import '../../services/quran_themes_service.dart';
import '../widgets/feature_header.dart';
import '../widgets/verse_card.dart';

/// One theme's verses: the theme's explanation up top, then every verse
/// in the collection with its Arabic text (tap → reader at that ayah).
class QuranThemeDetailScreen extends StatelessWidget {
  const QuranThemeDetailScreen({super.key, required this.theme});

  final QuranTheme theme;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final verses = const QuranThemesService().versesOf(theme);
    final title = isArabic ? theme.titleAr : theme.titleEn;
    final description = isArabic
        ? theme.descriptionAr
        : theme.descriptionEn;

    return Scaffold(
      backgroundColor: context.colors.background,
      body: Stack(
        children: [
          const Positioned.fill(
            child: CustomPatternBackground(
              pattern: BackgroundPattern.adhkar,
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AdvancedQuranHeader(title: title),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    children: [
                      Text(
                        description,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '${l10n.quranSearchModeVerses}: ${theme.refs.length}',
                        style: Theme.of(context).textTheme.labelLarge
                            ?.copyWith(
                              color: context.colors.goldText,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (verses.isEmpty)
                        // Corpus not ready yet (library still loading):
                        // show the references themselves so the screen is
                        // never blank.
                        ...theme.refs.map(
                          (ref) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.md,
                            ),
                            child: Material(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(
                                AppRadius.md,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.lg),
                                child: Text(
                                  '${QuranCorpus.surahNameEn(ref.surah)} • ${ref.label}',
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                            ),
                          ),
                        )
                      else
                        ...verses.map(
                          (v) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.md,
                            ),
                            child: VerseCard(verse: v),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
