import 'dart:async';

import 'package:flutter/material.dart';

import 'package:takwa/core/routes/app_routes.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/icon3d.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/core/widgets/salah3d_icon.dart';
import 'package:takwa/core/widgets/takwa_loading_indicator.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../data/guide_models.dart';
import '../../data/word_by_word_data.dart';
import '../../services/ritual_progress_service.dart';
import '../widgets/feature_header.dart';

/// Ritual Guides hub: Hajj, Umrah, Wudu, Salah and Janaza
/// walkthroughs plus the Qur'an word-by-word study — each card shows
/// the user's local progress through that guide. Returning from a
/// guide reloads progress so the hub badges stay current.
class RitualGuidesHubScreen extends StatefulWidget {
  const RitualGuidesHubScreen({super.key});

  @override
  State<RitualGuidesHubScreen> createState() => _RitualGuidesHubScreenState();
}

class _RitualGuidesHubScreenState extends State<RitualGuidesHubScreen> {
  Map<String, GuideProgress> _progress = const {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final service = await RitualProgressService.create();
    if (!mounted) return;
    setState(() {
      _progress = service.loadAll();
      _loading = false;
    });
  }

  Future<void> _openGuide(String guideId) async {
    await Navigator.pushNamed(
      context,
      Routes.guideWalkthrough,
      arguments: guideId,
    );
    if (!mounted) return;
    unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final ayahCount = kWordByWordSurahs.fold<int>(
      0,
      (sum, s) => sum + s.ayahs.length,
    );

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
                RitualGuidesHeader(
                  title: l10n.ritualGuidesTitle,
                  subtitle: l10n.ritualGuidesSubtitle,
                ),
                Expanded(
                  child: _loading
                      ? const Center(child: TakwaLoadingIndicator())
                      : ListView(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          children: [
                            for (final guide in kAllRitualGuides)
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.md,
                                ),
                                child: _GuideCard(
                                  assetId: guide.assetId,
                                  title: guide.title(isArabic),
                                  subtitle: guide.subtitle(isArabic),
                                  trailing:
                                      _progressTrailing(guide, l10n),
                                  onTap: () =>
                                      unawaited(_openGuide(guide.id)),
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.md,
                              ),
                              child: _GuideCard(
                                assetId: 'word-by-word',
                                title: l10n.wordByWordTitle,
                                subtitle: l10n.wordByWordSubtitle,
                                trailing: '$ayahCount ${l10n.wbwAyahsLabel}',
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  Routes.wordByWord,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              l10n.ritualGuidesDisclaimer,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: context.colors.goldText),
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

  String _progressTrailing(Guide guide, AppLocalizations l10n) {
    final done = _progress[guide.id]?.completedStepIds.length ?? 0;
    final total = guide.steps.length;
    return done == 0
        ? '$total ${l10n.guideStepsLabel}'
        : '$done/$total ${l10n.guideStepsLabel}';
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({
    required this.assetId,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
  });

  final String assetId;
  final String title;
  final String subtitle;
  final String trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
              color: context.colors.gold.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: context.colors.goldDim,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Salah3DIcon(assetId, size: 40),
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
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      trailing,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: context.colors.goldText,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon3D(Icons.chevron_right_rounded,
                color: context.colors.goldText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
