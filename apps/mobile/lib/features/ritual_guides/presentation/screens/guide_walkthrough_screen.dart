import 'dart:async';

import 'package:flutter/material.dart';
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

/// One ritual walkthrough (Hajj, Umrah, Wudu, Salah, Janaza):
/// ordered step cards with du'as and tips, a header progress bar,
/// per-step completion checkboxes, and reset. Progress persists
/// locally; on open the list scrolls to the step the user left off.
class GuideWalkthroughScreen extends StatefulWidget {
  const GuideWalkthroughScreen({super.key, required this.guideId});

  final String guideId;

  @override
  State<GuideWalkthroughScreen> createState() => _GuideWalkthroughScreenState();
}

class _GuideWalkthroughScreenState extends State<GuideWalkthroughScreen> {
  RitualProgressService? _service;
  GuideProgress _progress = const GuideProgress();
  final _stepKeys = <String, GlobalKey>{};

  Guide? get _guide {
    for (final guide in kAllRitualGuides) {
      if (guide.id == widget.guideId) return guide;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final service = await RitualProgressService.create();
    if (!mounted) return;
    setState(() {
      _service = service;
      _progress = service.progressFor(widget.guideId);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToCurrent());
  }

  /// Scrolls to the last-viewed step, else the first incomplete one.
  void _scrollToCurrent() {
    final guide = _guide;
    if (guide == null || !mounted) return;
    String? targetId = _progress.lastStepId;
    if (targetId == null || guide.stepById(targetId) == null) {
      for (final step in guide.steps) {
        if (!_progress.isCompleted(step.id)) {
          targetId = step.id;
          break;
        }
      }
    }
    final key = _stepKeys[targetId];
    final stepContext = key?.currentContext;
    if (stepContext == null) return;
    Scrollable.ensureVisible(
      stepContext,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _toggle(String stepId) async {
    final service = _service;
    if (service == null) return;
    await service.toggleComplete(widget.guideId, stepId);
    await service.setLastStep(widget.guideId, stepId);
    if (!mounted) return;
    setState(() => _progress = service.progressFor(widget.guideId));
  }

  Future<void> _reset() async {
    final service = _service;
    if (service == null) return;
    await service.resetGuide(widget.guideId);
    if (!mounted) return;
    setState(() => _progress = const GuideProgress());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final guide = _guide;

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
                  title: guide?.title(isArabic) ?? l10n.ritualGuidesTitle,
                  subtitle: guide?.subtitle(isArabic),
                ),
                Expanded(
                  child: _service == null || guide == null
                      ? const Center(child: TakwaLoadingIndicator())
                      : ListView(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          children: [
                            _ProgressHeader(
                              progress: _progress,
                              totalSteps: guide.steps.length,
                              onReset: _reset,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            for (var i = 0; i < guide.steps.length; i++)
                              Padding(
                                key: _stepKeys.putIfAbsent(
                                  guide.steps[i].id,
                                  () => GlobalKey(),
                                ),
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.md,
                                ),
                                child: _StepCard(
                                  index: i + 1,
                                  step: guide.steps[i],
                                  isArabic: isArabic,
                                  completed: _progress.isCompleted(
                                    guide.steps[i].id,
                                  ),
                                  onToggle: () =>
                                      unawaited(_toggle(guide.steps[i].id)),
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

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({
    required this.progress,
    required this.totalSteps,
    required this.onReset,
  });

  final GuideProgress progress;
  final int totalSteps;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final done = progress.completedStepIds.length;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: context.colors.gold.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '$done/$totalSteps ${l10n.guideStepsLabel}',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: context.colors.goldText,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (done > 0)
                TextButton.icon(
                  onPressed: onReset,
                  icon: const Icon3D(Icons.restart_alt_rounded, size: 20),
                  label: Text(l10n.guideResetLabel),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          LinearProgressIndicator(
            value: progress.ratioFor(totalSteps),
            minHeight: 8,
            backgroundColor: context.colors.goldDim,
            color: context.colors.goldText,
            borderRadius: BorderRadius.circular(AppRadius.xs),
          ),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.index,
    required this.step,
    required this.isArabic,
    required this.completed,
    required this.onToggle,
  });

  final int index;
  final GuideStep step;
  final bool isArabic;
  final bool completed;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tip = step.tip(isArabic);
    final duaTranslation = step.duaTranslation(isArabic);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: completed
              ? context.colors.goldText
              : context.colors.gold.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: completed
                      ? context.colors.goldText
                      : context.colors.goldDim,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: completed
                    ? const Icon3D(Icons.check_rounded,
                        size: 20,
                        color: Theme.of(context).colorScheme.surface,
                      )
                    : Text(
                        '$index',
                        style: TextStyle(
                          color: context.colors.goldText,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title(isArabic),
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    if (step.isObligatory) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        l10n.guideObligatoryLabel,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: context.colors.goldText,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
              if (step.assetId != null)
                Salah3DIcon(step.assetId!, size: 44),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            step.description(isArabic),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              height: 1.6,
            ),
          ),
          if (step.duaArabic != null) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: context.colors.goldDim,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.guideDuaLabel,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: context.colors.goldText,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      step.duaArabic!,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 20,
                        height: 1.9,
                      ),
                    ),
                  ),
                  if (step.duaTransliteration != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      step.duaTransliteration!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                  if (duaTranslation != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      duaTranslation,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (tip != null) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon3D(Icons.lightbulb_rounded,
                  size: 18,
                  color: context.colors.goldText,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    tip,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: context.colors.goldText,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: onToggle,
              icon: Icon(
                completed
                    ? Icons.check_circle_rounded
                    : Icons.circle_outlined,
                size: 20,
                color: context.colors.goldText,
              ),
              label: Text(
                completed ? l10n.guideCompletedLabel : l10n.guideMarkDoneLabel,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
