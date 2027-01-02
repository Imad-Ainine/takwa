import 'package:flutter/material.dart';

import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../data/fiqh_topics.dart';
import '../widgets/feature_header.dart';
import 'package:takwa/core/widgets/icon3d.dart';

/// One fiqh topic in full: introduction, the key rulings as cards, a
/// "good to know" note, and the educational-use disclaimer.
class FiqhTopicScreen extends StatelessWidget {
  const FiqhTopicScreen({super.key, required this.topic});

  final FiqhTopic topic;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final title = isArabic ? topic.titleAr : topic.titleEn;
    final intro = isArabic ? topic.introAr : topic.introEn;
    final note = isArabic ? topic.noteAr : topic.noteEn;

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
                IslamicEducationHeader(title: title),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    children: [
                      Text(
                        intro,
                        style: Theme.of(
                          context,
                        ).textTheme.bodyLarge?.copyWith(height: 1.6),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Text(
                        l10n.fiqhKeyRulingsLabel,
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(
                              color: context.colors.goldText,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ...topic.points.map(
                        (point) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.md,
                          ),
                          child: _RulingCard(point: point, isArabic: isArabic),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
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
                                  Icons.info_outline_rounded,
                                  size: 20,
                                  color: context.colors.goldText,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  l10n.fiqhNoteLabel,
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
                              note,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        l10n.fiqhDisclaimer,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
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

class _RulingCard extends StatelessWidget {
  const _RulingCard({required this.point, required this.isArabic});

  final FiqhPoint point;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final title = isArabic ? point.titleAr : point.titleEn;
    final body = isArabic ? point.bodyAr : point.bodyEn;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: context.colors.gold.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            body,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}
