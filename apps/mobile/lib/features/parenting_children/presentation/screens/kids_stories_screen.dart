import 'dart:async';

import 'package:flutter/material.dart';

import 'package:takwa/core/routes/app_routes.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../data/kids_stories.dart';
import '../../services/kids_rewards_service.dart';
import '../widgets/feature_header.dart';
import 'package:takwa/core/widgets/salah3d_icon.dart';
import 'package:takwa/core/widgets/icon3d.dart';

/// Story shelf: pick a story to read page by page. Finished stories
/// get a check, and the first finish earns stars.
class KidsStoriesScreen extends StatefulWidget {
  const KidsStoriesScreen({super.key});

  @override
  State<KidsStoriesScreen> createState() => _KidsStoriesScreenState();
}

class _KidsStoriesScreenState extends State<KidsStoriesScreen> {
  Set<String> _finished = const {};

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final service = await KidsRewardsService.create();
    if (!mounted) return;
    setState(() => _finished = service.load().finishedStories);
  }

  Future<void> _openStory(String storyId) async {
    await Navigator.pushNamed(
      context,
      Routes.storyReader,
      arguments: storyId,
    );
    if (!mounted) return;
    await _load();
  }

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
                KidsFeatureHeader(
                  title: l10n.kidsStoriesTitle,
                  subtitle: l10n.kidsStoriesSubtitle,
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: kKidsStories.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, i) {
                      final story = kKidsStories[i];
                      final finished = _finished.contains(story.id);
                      return Material(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        child: InkWell(
                          onTap: () => unawaited(_openStory(story.id)),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: Container(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                AppRadius.md,
                              ),
                              border: Border.all(
                                color: story.color.withValues(alpha: 0.6),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: story.color,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Salah3DIcon(
                                    story.icon,
                                    size: 30,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Text(
                                    story.title(isArabic),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ),
                                if (finished)
                                  Icon3D(
                                    Icons.check_circle_rounded,
                                    color: context.colors.goldText,
                                  ),
                                const SizedBox(width: AppSpacing.sm),
                                FilledButton(
                                  onPressed: () =>
                                      unawaited(_openStory(story.id)),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: story.color,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: Text(l10n.storyReadButton),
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

