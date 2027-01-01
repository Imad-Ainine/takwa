import 'package:flutter/material.dart';

import 'package:takwa/core/routes/app_routes.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../widgets/feature_header.dart';
import 'package:takwa/core/widgets/salah3d_icon.dart';
import 'package:takwa/core/widgets/icon3d.dart';

/// Hub for Islamic Education: Seerah timeline, Islamic history
/// timeline, Fiqh encyclopedia and Ask a Scholar.
class IslamicEducationHubScreen extends StatelessWidget {
  const IslamicEducationHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tiles = <({Widget icon, String title, String subtitle, String route})>[
      (
        icon: const Salah3DIcon('seerah-study', size: 26),
        title: l10n.seerahTimelineTitle,
        subtitle: l10n.seerahTimelineSubtitle,
        route: Routes.seerahTimeline,
      ),
      (
        icon: const Salah3DIcon('blue-mosque', size: 26),
        title: l10n.islamicHistoryTitle,
        subtitle: l10n.islamicHistorySubtitle,
        route: Routes.islamicHistory,
      ),
      (
        icon: const Salah3DIcon('learning-salah', size: 26),
        title: l10n.fiqhEncyclopediaTitle,
        subtitle: l10n.fiqhEncyclopediaSubtitle,
        route: Routes.fiqhEncyclopedia,
      ),
      (
        icon: const Salah3DIcon('ask-a-scholar', size: 26),
        title: l10n.askScholarTitle,
        subtitle: l10n.askScholarSubtitle,
        route: Routes.askScholar,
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
                IslamicEducationHeader(
                  title: l10n.islamicEducationTitle,
                  subtitle: l10n.islamicEducationSubtitle,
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
