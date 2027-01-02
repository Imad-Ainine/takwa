import 'package:flutter/material.dart';

import 'package:takwa/core/routes/app_routes.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/core/widgets/salah3d_icon.dart';
import 'package:takwa/features/advanced_quran/presentation/widgets/feature_header.dart';
import 'package:takwa/l10n/app_localizations.dart';
import 'package:takwa/core/widgets/icon3d.dart';

/// Hub for Quran memorization: Hifz Tracker, Audio Comparison, Tajweed
/// Learning and Verse-by-Verse practice. Linked from the Qur'an screen
/// grid and the drawer.
class QuranMemorizationHubScreen extends StatelessWidget {
  const QuranMemorizationHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tiles = <({Widget icon, String title, String subtitle, String route})>[
      (
        icon: const Salah3DIcon('hifz', size: 26),
        title: l10n.hifzTrackerTitle,
        subtitle: l10n.quranMemorizationHifzSubtitle,
        route: Routes.hifzTracker,
      ),
      (
        icon: const Salah3DIcon('record-recitation', size: 26),
        title: l10n.audioComparisonTitle,
        subtitle: l10n.quranMemorizationAudioSubtitle,
        route: Routes.audioComparison,
      ),
      (
        icon: const Salah3DIcon('tajweed', size: 26),
        title: l10n.tajweedLearningTitle,
        subtitle: l10n.quranMemorizationTajweedSubtitle,
        route: Routes.tajweedLearning,
      ),
      (
        icon: const Salah3DIcon('word-by-word', size: 26),
        title: l10n.verseByVerseTitle,
        subtitle: l10n.quranMemorizationVerseSubtitle,
        route: Routes.verseByVerse,
      ),
    ];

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
                AdvancedQuranHeader(
                  title: l10n.quranMemorizationTitle,
                  subtitle: l10n.quranMemorizationSubtitle,
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: tiles.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, i) {
                      final tile = tiles[i];
                      return _HubTile(
                        icon: tile.icon,
                        title: tile.title,
                        subtitle: tile.subtitle,
                        onTap: () =>
                            Navigator.pushNamed(context, tile.route),
                      );
                    },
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

class _HubTile extends StatelessWidget {
  const _HubTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Widget icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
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
              color: colors.gold.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: colors.goldDim,
                  shape: BoxShape.circle,
                ),
                child: icon,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Icon3D(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: colors.goldText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
