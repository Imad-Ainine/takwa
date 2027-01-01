import 'dart:async';

import 'package:flutter/material.dart';

import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/core/widgets/primary_button.dart';
import 'package:takwa/core/widgets/takwa_loading_indicator.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../data/challenge_models.dart';
import '../../data/challenges_catalog.dart';
import '../../services/challenges_service.dart';
import '../widgets/feature_header.dart';

/// One group challenge in detail: join, daily check-in and progress
/// dots toward completion.
class ChallengeDetailScreen extends StatefulWidget {
  const ChallengeDetailScreen({super.key, required this.challengeId});

  final String challengeId;

  @override
  State<ChallengeDetailScreen> createState() => _ChallengeDetailScreenState();
}

class _ChallengeDetailScreenState extends State<ChallengeDetailScreen> {
  ChallengesService? _service;
  ChallengeParticipation? _participation;
  bool _busy = false;

  ChallengeCatalogItem? get _item {
    for (final item in kChallengesCatalog) {
      if (item.id == widget.challengeId) return item;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final service = await ChallengesService.create();
    if (!mounted) return;
    setState(() {
      _service = service;
      _participation = service.participationFor(widget.challengeId);
    });
  }

  Future<void> _join() async {
    final service = _service;
    final item = _item;
    if (service == null || item == null || _busy) return;
    setState(() => _busy = true);
    final participation = await service.join(item);
    if (!mounted) return;
    setState(() {
      _participation = participation;
      _busy = false;
    });
  }

  Future<void> _leave() async {
    final service = _service;
    if (service == null || _busy) return;
    setState(() => _busy = true);
    await service.leave(widget.challengeId);
    if (!mounted) return;
    setState(() {
      _participation = null;
      _busy = false;
    });
  }

  Future<void> _checkIn() async {
    final service = _service;
    if (service == null || _busy) return;
    setState(() => _busy = true);
    final updated = await service.checkInToday(widget.challengeId);
    if (!mounted) return;
    setState(() {
      _participation = updated;
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final item = _item;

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
                  title: item?.title(isArabic) ?? l10n.groupChallengesTitle,
                  subtitle: item == null
                      ? null
                      : '${challengeCategoryLabel(item.category, l10n)} · ${item.durationDays} ${l10n.challengeDaysLabel}',
                ),
                Expanded(
                  child: _service == null || item == null
                      ? const Center(child: TakwaLoadingIndicator())
                      : ListView(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          children: [
                            Text(
                              item.description(isArabic),
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(height: 1.55),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            if (_participation == null) ...[
                              PrimaryButton(
                                label: l10n.challengeJoinButton,
                                icon: Icons.group_add_rounded,
                                isLoading: _busy,
                                onTap: _busy ? null : _join,
                              ),
                            ] else ...[
                              Text(
                                l10n.challengeProgressLabel,
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(
                                      color: context.colors.goldText,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              LinearProgressIndicator(
                                value: _participation!.progress,
                                minHeight: 10,
                                backgroundColor: context.colors.goldDim,
                                color: context.colors.goldText,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.xs,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                _participation!.isCompleted
                                    ? '${l10n.challengeCompletedLabel} · ${_participation!.completedDays}/${_participation!.durationDays} ${l10n.challengeDaysLabel}'
                                    : '${_participation!.completedDays}/${_participation!.durationDays} ${l10n.challengeDaysLabel}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Wrap(
                                spacing: AppSpacing.xs,
                                runSpacing: AppSpacing.xs,
                                children: [
                                  for (
                                    var i = 0;
                                    i < _participation!.durationDays;
                                    i++
                                  )
                                    Container(
                                      width: 14,
                                      height: 14,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color:
                                            i < _participation!.completedDays
                                            ? context.colors.goldText
                                            : context.colors.goldDim,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              if (!_participation!.isCompleted) ...[
                                PrimaryButton(
                                  label:
                                      _service!.isCheckedInToday(item.id)
                                      ? l10n.challengeCheckedInLabel
                                      : l10n.challengeCheckInButton,
                                  icon: Icons.check_circle_rounded,
                                  isLoading: _busy,
                                  onTap:
                                      _busy ||
                                          _service!.isCheckedInToday(item.id)
                                      ? null
                                      : _checkIn,
                                ),
                                const SizedBox(height: AppSpacing.md),
                              ],
                              TextButton(
                                onPressed: _busy ? null : _leave,
                                child: Text(l10n.challengeLeaveButton),
                              ),
                            ],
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
