import 'package:flutter/material.dart';

import 'package:takwa/core/routes/app_routes.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../widgets/feature_header.dart';
import 'package:takwa/core/widgets/salah3d_icon.dart';
import 'package:takwa/core/widgets/icon3d.dart';

/// Hub for the Advanced Qur'an tools: Search, by-Topic browsing, daily
/// Reflections and Numerical Facts — the four entry points also linked
/// from the Qur'an screen grid and the drawer.
class AdvancedQuranHubScreen extends StatelessWidget {
  const AdvancedQuranHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tiles = <({Widget icon, String title, String subtitle, String route})>[
      (
        icon: const Salah3DIcon('search-ayah', size: 26),
        title: l10n.quranSearchTitle,
        subtitle: l10n.advancedQuranSearchSubtitle,
        route: Routes.quranSearch,
      ),
      (
        icon: const Salah3DIcon('translation', size: 26),
        title: l10n.quranThemesTitle,
        subtitle: l10n.advancedQuranThemesSubtitle,
        route: Routes.quranThemes,
      ),
      (
        icon: const Salah3DIcon('quran-reflections', size: 26),
        title: l10n.quranReflectionsTitle,
        subtitle: l10n.advancedQuranReflectionsSubtitle,
        route: Routes.quranReflections,
      ),
      (
        icon: const Salah3DIcon('arabic-numerals', size: 26),
        title: l10n.numericalFactsTitle,
        subtitle: l10n.advancedQuranFactsSubtitle,
        route: Routes.numericalFacts,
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
                  title: l10n.advancedQuranTitle,
                  subtitle: l10n.advancedQuranSubtitle,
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
