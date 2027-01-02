import 'package:flutter/material.dart';

import 'package:takwa/core/routes/app_routes.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/icon3d.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/core/widgets/salah3d_icon.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../data/word_by_word_data.dart';
import '../widgets/feature_header.dart';

/// Word-by-word Qur'an study: choose a surah to explore it word by
/// word, with a tadabbur reflection on every ayah.
class WordByWordScreen extends StatelessWidget {
  const WordByWordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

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
                  title: l10n.wordByWordTitle,
                  subtitle: l10n.wordByWordSubtitle,
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    children: [
                      for (final surah in kWordByWordSurahs)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.md,
                          ),
                          child: _SurahCard(
                            surah: surah,
                            isArabic: isArabic,
                            ayahsLabel: l10n.wbwAyahsLabel,
                            onTap: () => Navigator.pushNamed(
                              context,
                              Routes.wordByWordDetail,
                              arguments: surah.number,
                            ),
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

class _SurahCard extends StatelessWidget {
  const _SurahCard({
    required this.surah,
    required this.isArabic,
    required this.ayahsLabel,
    required this.onTap,
  });

  final WordByWordSurah surah;
  final bool isArabic;
  final String ayahsLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: context.colors.gold.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: context.colors.goldDim,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${surah.number}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: context.colors.goldText,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      surah.name(isArabic),
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      '${surah.ayahs.length} $ayahsLabel',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: context.colors.goldText,
                      ),
                    ),
                  ],
                ),
              ),
              const Salah3DIcon('word-by-word', size: 40),
              const Icon3D(Icons.chevron_right_rounded,
                color: context.colors.goldText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
