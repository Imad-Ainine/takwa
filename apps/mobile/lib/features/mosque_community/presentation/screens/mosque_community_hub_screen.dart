import 'package:flutter/material.dart';

import 'package:takwa/core/routes/app_routes.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../widgets/feature_header.dart';

/// Mosque Community hub: Finder Plus, the community events calendar
/// and volunteer opportunities in one place.
class MosqueCommunityHubScreen extends StatelessWidget {
  const MosqueCommunityHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final tiles = <_HubTile>[
      _HubTile(
        icon: Icons.mosque_rounded,
        title: l10n.mosqueFinderPlusTitle,
        subtitle: l10n.mosqueFinderPlusSubtitle,
        route: Routes.mosqueFinderPlus,
      ),
      _HubTile(
        icon: Icons.event_rounded,
        title: l10n.communityEventsTitle,
        subtitle: l10n.communityEventsSubtitle,
        route: Routes.communityEvents,
      ),
      _HubTile(
        icon: Icons.volunteer_activism_rounded,
        title: l10n.volunteerTitle,
        subtitle: l10n.volunteerSubtitle,
        route: Routes.volunteerOpportunities,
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
                MosqueCommunityHeader(
                  title: l10n.mosqueCommunityTitle,
                  subtitle: l10n.mosqueCommunitySubtitle,
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: tiles.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, i) {
                      final tile = tiles[i];
                      return Material(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        child: InkWell(
                          onTap: () =>
                              Navigator.pushNamed(context, tile.route),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: Container(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                AppRadius.md,
                              ),
                              border: Border.all(
                                color: context.colors.gold.withValues(
                                  alpha: 0.3,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: context.colors.goldDim,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    tile.icon,
                                    color: context.colors.goldText,
                                    size: 26,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tile.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      const SizedBox(height: AppSpacing.xxs),
                                      Text(
                                        tile.subtitle,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: context.colors.goldText,
                                ),
                              ],
                            ),
                          ),
                        ),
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

class _HubTile {
  const _HubTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
}
