import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:takwa/core/routes/app_routes.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/features/circles/providers/circles_providers.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../widgets/feature_header.dart';
import 'package:takwa/core/widgets/salah3d_icon.dart';

/// Family & Accountability hub: the existing Supabase-backed
/// circles (create/join/leaderboard live in CirclesListScreen) plus
/// group challenges and circle chat.
class FamilyAccountabilityHubScreen extends ConsumerWidget {
  const FamilyAccountabilityHubScreen({super.key});

  void _openChatPicker(BuildContext context, WidgetRef ref) =>
      _openCirclePicker(context, ref, (circleId, circleName) {
        Navigator.pushNamed(context, Routes.circleChat, arguments: {
          'circleId': circleId,
          'circleName': circleName,
        });
      });

  void _openChallengesPicker(BuildContext context, WidgetRef ref) =>
      _openCirclePicker(context, ref, (circleId, circleName) {
        Navigator.pushNamed(context, Routes.groupChallenges, arguments: {
          'circleId': circleId,
          'circleName': circleName,
        });
      });

  /// Shared "which circle?" sheet behind the chat and circle-
  /// challenges hub tiles; [onPicked] receives the chosen circle.
  void _openCirclePicker(
    BuildContext context,
    WidgetRef ref,
    void Function(String circleId, String circleName) onPicked,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final circles = ref.read(myCirclesProvider).valueOrNull;
    if (circles == null || circles.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.circleChatNoCircles)));
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            l10n.circleChatPickCircle,
            style: Theme.of(
              sheetContext,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final circle in circles)
            ListTile(
              leading: const Salah3DIcon('jamaah'),
              title: Text(circle.name),
              subtitle: Text('${circle.memberCount}'),
              onTap: () {
                Navigator.pop(sheetContext);
                onPicked(circle.id, circle.name);
              },
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    final tiles = <_HubTile>[
      _HubTile(
        icon: Icons.groups_rounded,
        title: l10n.accountabilityCirclesTitle,
        subtitle: l10n.accountabilityCirclesSubtitle,
        onTap: () => Navigator.pushNamed(context, Routes.circles),
      ),
      _HubTile(
        icon: Icons.emoji_events_rounded,
        title: l10n.groupChallengesTitle,
        subtitle: l10n.groupChallengesSubtitle,
        onTap: () => Navigator.pushNamed(context, Routes.groupChallenges),
      ),
      _HubTile(
        icon: Icons.chat_rounded,
        title: l10n.circleChatTitle,
        subtitle: l10n.circleChatSubtitle,
        onTap: () => _openChatPicker(context, ref),
      ),
      _HubTile(
        icon: Icons.groups_rounded,
        title: l10n.circleChallengesTitle,
        subtitle: l10n.circleChallengesSubtitle,
        onTap: () => _openChallengesPicker(context, ref),
      ),
      _HubTile(
        icon: Icons.leaderboard_rounded,
        title: l10n.accountabilityLeaderboardTitle,
        subtitle: l10n.accountabilityLeaderboardSubtitle,
        onTap: () => Navigator.pushNamed(context, Routes.circles),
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
                FamilyAccountabilityHeader(
                  title: l10n.familyAccountabilityTitle,
                  subtitle: l10n.familyAccountabilitySubtitle,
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
                          onTap: tile.onTap,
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
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
}
