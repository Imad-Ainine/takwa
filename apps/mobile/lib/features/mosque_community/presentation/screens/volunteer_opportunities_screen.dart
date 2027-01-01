import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:takwa/core/supabase/supabase_config.dart';
import 'package:takwa/core/supabase/supabase_service.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/core/widgets/takwa_loading_indicator.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../services/mosque_community_service.dart';
import '../../services/volunteer_service.dart';
import '../widgets/feature_header.dart';

/// Volunteer opportunities across the featured mosques: see where help
/// is needed and apply (stored locally until mosques can receive
/// applications through a backend).
class VolunteerOpportunitiesScreen extends ConsumerStatefulWidget {
  const VolunteerOpportunitiesScreen({super.key});

  @override
  ConsumerState<VolunteerOpportunitiesScreen> createState() =>
      _VolunteerOpportunitiesScreenState();
}

class _VolunteerOpportunitiesScreenState
    extends ConsumerState<VolunteerOpportunitiesScreen> {
  final _service = const MosqueCommunityService();
  VolunteerService? _volunteerService;
  Set<String> _applied = const {};

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  /// The Supabase service when initialized; null keeps the screen on
  /// its local-first behavior (guest/offline shells).
  SupabaseService? _trySupabaseService() {
    try {
      return ref.read(supabaseServiceProvider);
    } catch (_) {
      return null;
    }
  }

  Future<void> _load() async {
    final service = await VolunteerService.create(
      supabase: _trySupabaseService(),
    );
    if (!mounted) return;
    setState(() {
      _volunteerService = service;
      _applied = service.appliedNeedIds();
    });
    final synced = await service.syncApplications();
    if (!mounted) return;
    setState(() => _applied = synced);
  }

  Future<void> _toggle(String needId, String mosqueId) async {
    final service = _volunteerService;
    if (service == null) return;
    if (_applied.contains(needId)) {
      await service.cancel(needId);
    } else {
      await service.apply(needId, mosqueId: mosqueId);
    }
    if (!mounted) return;
    setState(() => _applied = service.appliedNeedIds());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final needs = _service.volunteerNeeds();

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
                  title: l10n.volunteerTitle,
                  subtitle: l10n.volunteerSubtitle,
                ),
                Expanded(
                  child: _volunteerService == null
                      ? const Center(child: TakwaLoadingIndicator())
                      : needs.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.xl),
                            child: Text(
                              l10n.volunteerEmpty,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          itemCount: needs.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.md),
                          itemBuilder: (context, i) {
                            final need = needs[i];
                            final mosque = _service.mosqueById(need.mosqueId);
                            final applied = _applied.contains(need.id);
                            final spotsLeft =
                                need.spotsTotal - (applied ? 1 : 0);
                            return Container(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.surface,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                                border: Border.all(
                                  color: context.colors.gold.withValues(
                                    alpha: 0.3,
                                  ),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: context.colors.goldDim,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.volunteer_activism_rounded,
                                          color: context.colors.goldText,
                                          size: 22,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.md),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              need.title(isArabic),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                            if (mosque != null)
                                              Text(
                                                '${mosque.name(isArabic)} · ${mosque.city(isArabic)}',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      color: context
                                                          .colors
                                                          .goldText,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(
                                    need.description(isArabic),
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          applied
                                              ? l10n.volunteerAppliedLabel
                                              : '$spotsLeft ${l10n.volunteerSpotsLabel}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelLarge
                                              ?.copyWith(
                                                color: context.colors.goldText,
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                      ),
                                      FilledButton(
                                        onPressed: () =>
                                            unawaited(_toggle(need.id, need.mosqueId)),
                                        style: FilledButton.styleFrom(
                                          backgroundColor:
                                              context.colors.goldDim,
                                          foregroundColor:
                                              context.colors.goldText,
                                        ),
                                        child: Text(
                                          applied
                                              ? l10n.volunteerAppliedLabel
                                              : l10n.volunteerApplyButton,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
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
