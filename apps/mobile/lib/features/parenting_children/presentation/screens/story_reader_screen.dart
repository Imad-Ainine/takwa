import 'dart:async';

import 'package:flutter/material.dart';

import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../data/kids_stories.dart';
import '../../services/kids_rewards_service.dart';
import '../widgets/feature_header.dart';
import 'package:takwa/core/widgets/salah3d_icon.dart';

/// Reads one story page by page: a big picture area, short text,
/// page dots and Back/Next controls. Finishing the last page awards
/// stars (first finish only, handled by KidsRewardsService).
class StoryReaderScreen extends StatefulWidget {
  const StoryReaderScreen({super.key, required this.storyId});

  final String storyId;

  @override
  State<StoryReaderScreen> createState() => _StoryReaderScreenState();
}

class _StoryReaderScreenState extends State<StoryReaderScreen> {
  int _pageIndex = 0;
  bool _finishing = false;

  KidsStory? get _story {
    for (final story in kKidsStories) {
      if (story.id == widget.storyId) return story;
    }
    return null;
  }

  Future<void> _finish() async {
    if (_finishing) return;
    final story = _story;
    if (story == null) return;
    setState(() => _finishing = true);
    final service = await KidsRewardsService.create();
    final grant = await service.markStoryFinished(story.id);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    if (grant.starsGranted > 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.storyFinishedStars)));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final story = _story;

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
                  title: story?.title(isArabic) ?? l10n.kidsStoriesTitle,
                ),
                Expanded(
                  child: story == null
                      ? const SizedBox.shrink()
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.lg),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: story.color,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.lg,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Salah3DIcon(
                                        story.pages[_pageIndex].icon,
                                        size: 130,
                                      ),
                                      const SizedBox(height: AppSpacing.xl),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.xl,
                                        ),
                                        child: Text(
                                          story.pages[_pageIndex].text(
                                            isArabic,
                                          ),
                                          textAlign: TextAlign.center,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleLarge
                                              ?.copyWith(
                                                color: Colors.white,
                                                height: 1.5,
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (var i = 0; i < story.pages.length; i++)
                                  Container(
                                    width: i == _pageIndex ? 26 : 10,
                                    height: 10,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.xxs,
                                    ),
                                    decoration: BoxDecoration(
                                      color: i == _pageIndex
                                          ? context.colors.goldText
                                          : context.colors.goldDim,
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.xs,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              '${l10n.storyPageOfLabel} ${_pageIndex + 1}/${story.pages.length}',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.lg,
                                0,
                                AppSpacing.lg,
                                AppSpacing.xl,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: _pageIndex == 0
                                          ? null
                                          : () => setState(
                                              () => _pageIndex--,
                                            ),
                                      child: Text(l10n.storyPrevButton),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: FilledButton(
                                      onPressed: _finishing
                                          ? null
                                          : _pageIndex == story.pages.length - 1
                                          ? () => unawaited(_finish())
                                          : () => setState(() => _pageIndex++),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: story.color,
                                        foregroundColor: Colors.white,
                                      ),
                                      child: Text(
                                        _pageIndex == story.pages.length - 1
                                            ? l10n.storyFinishButton
                                            : l10n.storyNextButton,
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
          ),
        ],
      ),
    );
  }
}
