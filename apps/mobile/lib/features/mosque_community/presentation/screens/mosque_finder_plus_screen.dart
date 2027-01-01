import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:takwa/core/routes/app_routes.dart';
import 'package:takwa/core/supabase/supabase_config.dart';
import 'package:takwa/core/supabase/supabase_service.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/core/widgets/takwa_loading_indicator.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../data/mosque_models.dart';
import '../../services/mosque_community_service.dart';
import '../../services/mosque_reviews_service.dart';
import '../widgets/feature_header.dart';
import '../widgets/mosque_stars.dart';
import 'package:takwa/core/widgets/salah3d_icon.dart';

/// Mosque Finder Plus: search the featured mosques and open a rich
/// profile (events, classes, donations, volunteers, reviews) for each.
/// Complements the GPS/OSM finder in the Prayer tab.
class MosqueFinderPlusScreen extends ConsumerStatefulWidget {
  const MosqueFinderPlusScreen({super.key});

  @override
  ConsumerState<MosqueFinderPlusScreen> createState() =>
      _MosqueFinderPlusScreenState();
}

class _MosqueFinderPlusScreenState extends ConsumerState<MosqueFinderPlusScreen> {
  final _service = const MosqueCommunityService();
  final _queryController = TextEditingController();
  MosqueReviewsService? _reviewsService;

  /// Server-merged reviews per mosque, once fetched; the list's
  /// average ratings prefer these over the synchronous local view.
  Map<String, List<MosqueReview>> _remoteReviews = const {};

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  /// The Supabase service when initialized; null keeps the list on
  /// its local (seeded + own) reviews (guest/offline shells).
  SupabaseService? _trySupabaseService() {
    try {
      return ref.read(supabaseServiceProvider);
    } catch (_) {
      return null;
    }
  }

  Future<void> _loadReviews() async {
    final service = await MosqueReviewsService.create(
      supabase: _trySupabaseService(),
    );
    if (!mounted) return;
    setState(() => _reviewsService = service);
    // Best-effort: merge community reviews from the server so the
    // averages reflect everyone's ratings, not just seeded + own.
    final fetched = await Future.wait([
      for (final mosque in _service.mosques())
        service.fetchReviewsFor(mosque.id),
    ]);
    if (!mounted) return;
    setState(() {
      _remoteReviews = {
        for (var i = 0; i < fetched.length; i++)
          _service.mosques()[i].id: fetched[i],
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final mosques = _service.searchMosques(_queryController.text);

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
                  title: l10n.mosqueFinderPlusTitle,
                  subtitle: l10n.mosqueFinderPlusSubtitle,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: TextField(
                    controller: _queryController,
                    decoration: InputDecoration(
                      hintText: l10n.mosqueSearchHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        borderSide: BorderSide(
                          color: context.colors.gold.withValues(alpha: 0.3),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        borderSide: BorderSide(
                          color: context.colors.gold.withValues(alpha: 0.3),
                        ),
                      ),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: _reviewsService == null
                      ? const Center(child: TakwaLoadingIndicator())
                      : mosques.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.xl),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.search_off_rounded,
                                  size: 48,
                                  color: context.colors.goldText,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  l10n.mosqueNoResults,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          itemCount: mosques.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.md),
                          itemBuilder: (context, i) {
                            final mosque = mosques[i];
                            final reviews =
                                _remoteReviews[mosque.id] ??
                                _reviewsService!.reviewsFor(mosque.id);
                            final avg = averageRating(reviews);
                            final nextEvents = _service.eventsForMosque(
                              mosque.id,
                            );
                            return Material(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(
                                AppRadius.md,
                              ),
                              child: InkWell(
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  Routes.mosqueDetail,
                                  arguments: mosque.id,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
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
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: 48,
                                            height: 48,
                                            decoration: BoxDecoration(
                                              color: context.colors.goldDim,
                                              shape: BoxShape.circle,
                                            ),
                                            child: Salah3DIcon('mosque',
                                              color: context.colors.goldText,
                                            ),
                                          ),
                                          const SizedBox(
                                            width: AppSpacing.md,
                                          ),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  mosque.name(isArabic),
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .titleMedium
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                ),
                                                Text(
                                                  mosque.city(isArabic),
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
                                          MosqueStarsRow(rating: avg),
                                        ],
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      Text(
                                        mosque.address(isArabic),
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                      if (nextEvents.isNotEmpty) ...[
                                        const SizedBox(height: AppSpacing.sm),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.event_rounded,
                                              size: 16,
                                              color: context.colors.goldText,
                                            ),
                                            const SizedBox(
                                              width: AppSpacing.xs,
                                            ),
                                            Expanded(
                                              child: Text(
                                                nextEvents.first.title(
                                                  isArabic,
                                                ),
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelLarge,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        '${reviews.length} ${l10n.mosqueReviewsLabel}',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.labelMedium,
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
