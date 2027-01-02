import 'dart:async';

import 'package:flutter/material.dart';

import 'package:takwa/core/routes/app_routes.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/core/widgets/takwa_loading_indicator.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../data/kids_badges.dart';
import '../../services/kids_rewards_service.dart';
import '../widgets/feature_header.dart';
import 'package:takwa/core/widgets/salah3d_icon.dart';
import 'package:takwa/core/widgets/icon3d.dart';

/// Kids Mode hub: big friendly tiles for stories, the quiz game,
/// Namaz teaching and family prayer tracking, plus the child's star
/// balance and badge shelf (all stored locally on this device).
class KidsModeHubScreen extends StatefulWidget {
  const KidsModeHubScreen({super.key});

  @override
  State<KidsModeHubScreen> createState() => _KidsModeHubScreenState();
}

class _KidsModeHubScreenState extends State<KidsModeHubScreen> {
  KidsRewardsState? _rewards;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final service = await KidsRewardsService.create();
    if (!mounted) return;
    setState(() => _rewards = service.load());
  }

  Future<void> _open(String route) async {
    await Navigator.pushNamed(context, route);
    if (!mounted) return;
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final rewards = _rewards;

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
                KidsFeatureHeader(
                  title: l10n.kidsModeTitle,
                  subtitle: l10n.kidsModeSubtitle,
                ),
                Expanded(
                  child: rewards == null
                      ? const Center(child: TakwaLoadingIndicator())
                      : ListView(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.md,
                                    vertical: AppSpacing.sm,
                                  ),
                                  decoration: BoxDecoration(
                                    color: context.colors.goldDim,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.lg,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon3D(
                                        Icons.star_rounded,
                                        color: context.colors.goldText,
                                        size: 28,
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Text(
                                        '${rewards.stars} ${l10n.kidsStarsLabel}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge
                                            ?.copyWith(
                                              color: context.colors.goldText,
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            Text(
                              l10n.kidsBadgesLabel,
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(
                                    color: context.colors.goldText,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Wrap(
                              spacing: AppSpacing.md,
                              runSpacing: AppSpacing.md,
                              children: [
                                for (final badge in kKidsBadges)
                                  _BadgeChip(
                                    badge: badge,
                                    earned: rewards.badges.contains(badge.id),
                                    isArabic: isArabic,
                                  ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            _KidsTile(
                              icon: 'mushaf',
                              color: const Color(0xFF2E8B72),
                              title: l10n.kidsStoriesTitle,
                              subtitle: l10n.kidsStoriesSubtitle,
                              onTap: () => unawaited(_open(Routes.kidsStories)),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _KidsTile(
                              icon: 'learning-together',
                              color: const Color(0xFF5B5BD6),
                              title: l10n.islamicGameTitle,
                              subtitle: l10n.islamicGameSubtitle,
                              onTap: () => unawaited(_open(Routes.islamicGame)),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _KidsTile(
                              icon: 'mosque',
                              color: const Color(0xFFB0528A),
                              title: l10n.namazTeachingTitle,
                              subtitle: l10n.namazTeachingSubtitle,
                              onTap: () =>
                                  unawaited(_open(Routes.namazTeaching)),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _KidsTile(
                              icon: 'jamaah',
                              color: const Color(0xFF3E7C59),
                              title: l10n.familyPrayerTitle,
                              subtitle: l10n.familyPrayerSubtitle,
                              onTap: () =>
                                  unawaited(_open(Routes.familyPrayer)),
                            ),
                            const SizedBox(height: AppSpacing.xxl),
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

class _BadgeChip extends StatelessWidget {
  const _BadgeChip({
    required this.badge,
    required this.earned,
    required this.isArabic,
  });

  final KidsBadge badge;
  final bool earned;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final color = earned
        ? context.colors.goldText
        : Theme.of(context).hintColor.withValues(alpha: 0.6);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: earned
            ? context.colors.goldDim
            : Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Salah3DIcon(badge.icon, size: 22, color: color),
          const SizedBox(width: AppSpacing.sm),
          Text(
            badge.title(isArabic),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _KidsTile extends StatelessWidget {
  const _KidsTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Row(
            children: [
              Salah3DIcon(icon, size: 44),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
