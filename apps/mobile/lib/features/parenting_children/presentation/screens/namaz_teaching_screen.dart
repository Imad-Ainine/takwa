import 'dart:async';

import 'package:flutter/material.dart';

import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../data/namaz_steps.dart';
import '../../services/kids_rewards_service.dart';
import '../widgets/feature_header.dart';
import 'package:takwa/core/widgets/salah3d_icon.dart';

/// Learn Salah step by step: walk through Wudu then the prayer
/// positions one step at a time, and earn the Salah Star badge at
/// the end (stars granted once by KidsRewardsService).
class NamazTeachingScreen extends StatefulWidget {
  const NamazTeachingScreen({super.key});

  @override
  State<NamazTeachingScreen> createState() => _NamazTeachingScreenState();
}

class _NamazTeachingScreenState extends State<NamazTeachingScreen> {
  int _index = 0;
  bool _finishing = false;

  Future<void> _finish() async {
    if (_finishing) return;
    setState(() => _finishing = true);
    final service = await KidsRewardsService.create();
    final grant = await service.recordNamazComplete();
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
    final step = kNamazSteps[_index];
    final isLast = _index == kNamazSteps.length - 1;
    final phaseColor = step.phase == NamazPhase.wudu
        ? const Color(0xFF2E7D9B)
        : const Color(0xFFB0528A);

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
                  title: l10n.namazTeachingTitle,
                  subtitle: l10n.namazTeachingSubtitle,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: phaseColor,
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                            ),
                            child: Text(
                              step.phase == NamazPhase.wudu
                                  ? l10n.namazPhaseWudu
                                  : l10n.namazPhasePrayer,
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            '${l10n.namazStepLabel} ${_index + 1}/${kNamazSteps.length}',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  color: context.colors.goldText,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      LinearProgressIndicator(
                        value: (_index + 1) / kNamazSteps.length,
                        minHeight: 8,
                        backgroundColor: context.colors.goldDim,
                        color: phaseColor,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(
                          color: phaseColor.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(
                              color: phaseColor,
                              shape: BoxShape.circle,
                            ),
                            child: Salah3DIcon(
                              step.icon,
                              size: 76,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xl,
                            ),
                            child: Text(
                              step.title(isArabic),
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    color: phaseColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xl,
                            ),
                            child: Text(
                              step.description(isArabic),
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(height: 1.55),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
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
                          onPressed: _index == 0
                              ? null
                              : () => setState(() => _index--),
                          child: Text(l10n.storyPrevButton),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: FilledButton(
                          onPressed: _finishing
                              ? null
                              : isLast
                              ? () => unawaited(_finish())
                              : () => setState(() => _index++),
                          style: FilledButton.styleFrom(
                            backgroundColor: phaseColor,
                            foregroundColor: Colors.white,
                          ),
                          child: Text(
                            isLast ? l10n.storyFinishButton : l10n.storyNextButton,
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
    );
  }
}
