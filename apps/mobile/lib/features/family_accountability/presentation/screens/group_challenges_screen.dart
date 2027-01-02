import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:takwa/core/routes/app_routes.dart';
import 'package:takwa/core/supabase/supabase_config.dart';
import 'package:takwa/core/supabase/supabase_service.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/core/widgets/takwa_loading_indicator.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../data/challenge_models.dart';
import '../../data/challenges_catalog.dart';
import '../../services/challenges_service.dart';
import '../widgets/feature_header.dart';
import 'package:takwa/core/widgets/salah3d_icon.dart';

/// Group challenges: the user's joined challenges with progress on
/// top, then the full catalog to join.
///
/// When [circleId] is set (entered from the Family hub's circle
/// picker), joins/check-ins are shared with that circle and the
/// detail screen shows everyone's progress; without it, challenges
/// stay personal and on-device.
class GroupChallengesScreen extends ConsumerStatefulWidget {
  const GroupChallengesScreen({super.key, this.circleId, this.circleName});

  final String? circleId;
  final String? circleName;

  @override
  ConsumerState<GroupChallengesScreen> createState() =>
      _GroupChallengesScreenState();
}

class _GroupChallengesScreenState extends ConsumerState<GroupChallengesScreen> {
  ChallengesService? _service;
  Map<String, ChallengeParticipation> _mine = const {};

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  /// The Supabase service when initialized; null keeps challenges
  /// purely local (guest/offline shells).
  SupabaseService? _trySupabaseService() {
    try {
      return ref.read(supabaseServiceProvider);
    } catch (_) {
      return null;
    }
  }

  Future<void> _load() async {
    final service = await ChallengesService.create(
      supabase: _trySupabaseService(),
    );
    if (!mounted) return;
    setState(() {
      _service = service;
      _mine = service.loadAll();
    });
  }

  Future<void> _openDetail(String challengeId) async {
    await Navigator.pushNamed(
      context,
      Routes.challengeDetail,
      arguments: widget.circleId == null
          ? challengeId
          : {
              'challengeId': challengeId,
              'circleId': widget.circleId!,
              'circleName': widget.circleName ?? '',
            },
    );
    if (!mounted) return;
    final service = _service;
    if (service != null) setState(() => _mine = service.loadAll());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final joined = [
      for (final item in kChallengesCatalog)
        if (_mine.containsKey(item.id)) item,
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
                  title: l10n.groupChallengesTitle,
                  subtitle: widget.circleName ?? l10n.groupChallengesSubtitle,
                ),
                Expanded(
                  child: _service == null
                      ? const Center(child: TakwaLoadingIndicator())
                      : ListView(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          children: [
                            _SectionLabel(text: l10n.myChallengesLabel),
                            const SizedBox(height: AppSpacing.sm),
                            if (joined.isEmpty)
                              Text(
                                l10n.challengesEmpty,
                                style: Theme.of(context).textTheme.bodyMedium,
                              )
                            else
                              ...joined.map(
                                (item) => Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.md,
                                  ),
                                  child: _ChallengeCard(
                                    item: item,
                                    participation: _mine[item.id],
                                    isArabic: isArabic,
                                    onTap: () => unawaited(_openDetail(item.id)),
                                  ),
                                ),
                              ),
                            const SizedBox(height: AppSpacing.lg),
                            _SectionLabel(text: l10n.challengeCatalogLabel),
                            const SizedBox(height: AppSpacing.sm),
                            ...kChallengesCatalog.map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.md,
                                ),
                                child: _ChallengeCard(
                                  item: item,
                                  participation: _mine[item.id],
                                  isArabic: isArabic,
                                  onTap: () => unawaited(_openDetail(item.id)),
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

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: context.colors.goldText,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({
    required this.item,
    required this.participation,
    required this.isArabic,
    required this.onTap,
  });

  final ChallengeCatalogItem item;
  final ChallengeParticipation? participation;
  final bool isArabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = participation;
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
            border: Border.all(color: context.colors.gold.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: context.colors.goldDim,
                      shape: BoxShape.circle,
                    ),
                    child: Salah3DIcon(item.icon),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title(isArabic),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${challengeCategoryLabel(item.category, l10n)} · ${item.durationDays} ${l10n.challengeDaysLabel}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: context.colors.goldText,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (p != null && p.isCompleted)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xxs,
                      ),
                      decoration: BoxDecoration(
                        color: context.colors.goldDim,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Text(
                        l10n.challengeCompletedLabel,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: context.colors.goldText,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              if (p != null) ...[
                const SizedBox(height: AppSpacing.md),
                LinearProgressIndicator(
                  value: p.progress,
                  backgroundColor: context.colors.goldDim,
                  color: context.colors.goldText,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${p.completedDays}/${p.durationDays} ${l10n.challengeDaysLabel}',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
