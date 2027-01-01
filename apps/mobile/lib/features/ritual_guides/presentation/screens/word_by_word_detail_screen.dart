import 'package:flutter/material.dart';

import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../data/word_by_word_data.dart';
import '../widgets/feature_header.dart';

/// One surah word by word: each ayah shows its Arabic words in
/// reading order (always right-to-left), each word with its
/// transliteration and meaning in the reader's language, followed
/// by a short tadabbur reflection for the ayah.
class WordByWordDetailScreen extends StatelessWidget {
  const WordByWordDetailScreen({super.key, required this.surahNumber});

  final int surahNumber;

  WordByWordSurah? get _surah {
    for (final surah in kWordByWordSurahs) {
      if (surah.number == surahNumber) return surah;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final surah = _surah;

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
                RitualGuidesHeader(
                  title: surah?.name(isArabic) ?? l10n.wordByWordTitle,
                  subtitle: surah == null
                      ? null
                      : '${surah.ayahs.length} ${l10n.wbwAyahsLabel}',
                ),
                Expanded(
                  child: surah == null
                      ? const SizedBox.shrink()
                      : ListView(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          children: [
                            for (final ayah in surah.ayahs)
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.md,
                                ),
                                child: _AyahCard(
                                  ayah: ayah,
                                  isArabic: isArabic,
                                  tadabburLabel: l10n.tadabburLabel,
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

class _AyahCard extends StatelessWidget {
  const _AyahCard({
    required this.ayah,
    required this.isArabic,
    required this.tadabburLabel,
  });

  final WordByWordAyah ayah;
  final bool isArabic;
  final String tadabburLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: context.colors.gold.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: context.colors.goldDim,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${ayah.number}',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: context.colors.goldText,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    ayah.arabicText,
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontFamily: 'Amiri', fontSize: 22),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          // Words always flow right-to-left (Arabic reading order),
          // regardless of the UI language.
          Directionality(
            textDirection: TextDirection.rtl,
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.md,
              children: [
                for (final word in ayah.words)
                  SizedBox(
                    width: 92,
                    child: Column(
                      children: [
                        Text(
                          word.arabic,
                          style: const TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 21,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          word.transliteration,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(fontStyle: FontStyle.italic),
                        ),
                        Text(
                          isArabic ? word.meaningAr : word.meaningEn,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: context.colors.goldText),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: context.colors.goldDim,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tadabburLabel,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: context.colors.goldText,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  isArabic ? ayah.reflectionAr : ayah.reflectionEn,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    height: 1.55,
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
