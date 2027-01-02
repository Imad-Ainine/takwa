import 'package:flutter/material.dart';

import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/core/widgets/primary_button.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../data/quran_corpus.dart';
import '../../data/quran_reflections.dart';
import '../widgets/feature_header.dart';
import '../widgets/verse_card.dart';
import 'package:takwa/core/widgets/icon3d.dart';

/// One reflection in full: its verse (Arabic text), the reflection
/// body, today's small action, and a button into the reader at the verse.
class ReflectionDetailScreen extends StatelessWidget {
  const ReflectionDetailScreen({super.key, required this.reflection});

  final QuranReflection reflection;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final title = isArabic ? reflection.titleAr : reflection.titleEn;
    final body = isArabic ? reflection.bodyAr : reflection.bodyEn;
    final action = isArabic ? reflection.actionAr : reflection.actionEn;
    final verse = QuranCorpus.byRef(reflection.ref);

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
                      if (verse != null) VerseCard(verse: verse),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        body,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: context.colors.goldDim,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                            color: context.colors.gold.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon3D(
                                  Icons.check_circle_outline_rounded,
                                  size: 20,
                                  color: context.colors.goldText,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  l10n.reflectionActionLabel,
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(
                                        color: context.colors.goldText,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              action,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      if (verse != null)
                        PrimaryButton(
                          label: l10n.readInQuranButton,
                          onTap: () => openVerseInReader(context, verse),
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
