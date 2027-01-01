import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:takwa/core/supabase/supabase_config.dart';
import 'package:takwa/core/supabase/supabase_service.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/core/widgets/primary_button.dart';
import 'package:takwa/core/widgets/takwa_loading_indicator.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../data/mosque_models.dart';
import '../../services/mosque_community_service.dart';
import '../../services/mosque_reviews_service.dart';
import '../../services/volunteer_service.dart';
import '../widgets/feature_header.dart';
import '../widgets/mosque_stars.dart';
import 'package:takwa/core/widgets/salah3d_icon.dart';

/// Rich profile for one featured mosque: about + donation info,
/// upcoming events, weekly classes, volunteer needs (apply inline)
/// and community reviews (seeded + the user's own, addable here).
class MosqueDetailScreen extends ConsumerStatefulWidget {
  const MosqueDetailScreen({super.key, required this.mosqueId});

  final String mosqueId;

  @override
  ConsumerState<MosqueDetailScreen> createState() =>
      _MosqueDetailScreenState();
}

class _MosqueDetailScreenState extends ConsumerState<MosqueDetailScreen> {
  final _service = const MosqueCommunityService();
  MosqueReviewsService? _reviewsService;
  VolunteerService? _volunteerService;
  Set<String> _applied = const {};
  List<MosqueReview> _reviews = const [];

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
    final supabase = _trySupabaseService();
    final reviews = await MosqueReviewsService.create(supabase: supabase);
    final volunteer = await VolunteerService.create(supabase: supabase);
    if (!mounted) return;
    setState(() {
      _reviewsService = reviews;
      _volunteerService = volunteer;
      _applied = volunteer.appliedNeedIds();
      _reviews = reviews.reviewsFor(widget.mosqueId);
    });
    unawaited(_refreshRemote());
  }

  /// Merges server reviews/applications over the local copies.
  /// Both service calls fall back to local data on any failure.
  Future<void> _refreshRemote() async {
    final reviews = _reviewsService;
    final volunteer = _volunteerService;
    if (reviews == null || volunteer == null) return;
    final fetched = await reviews.fetchReviewsFor(widget.mosqueId);
    final applied = await volunteer.syncApplications();
    if (!mounted) return;
    setState(() {
      _reviews = fetched;
      _applied = applied;
    });
  }

  Future<void> _toggleApply(String needId, String mosqueId) async {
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

  Future<void> _openDirections(MosqueProfile mosque) async {
    final l10n = AppLocalizations.of(context)!;
    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${mosque.lat},${mosque.lon}',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.mosquesCannotOpenMaps)));
    }
  }

  Future<void> _callMosque(MosqueProfile mosque) async {
    final l10n = AppLocalizations.of(context)!;
    final url = Uri.parse('tel:${mosque.phone}');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.mosquesCannotMakeCall)));
    }
  }

  Future<void> _showAddReview() async {
    final reviewsService = _reviewsService;
    if (reviewsService == null) return;
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _AddReviewSheet(
        mosqueId: widget.mosqueId,
        reviewsService: reviewsService,
      ),
    );
    if (!mounted) return;
    if (added == true) {
      setState(() => _reviews = reviewsService.reviewsFor(widget.mosqueId));
      unawaited(_refreshRemote());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final mosque = _service.mosqueById(widget.mosqueId);

    if (mosque == null) {
      return Scaffold(
        backgroundColor: context.colors.background,
        body: SafeArea(
          child: MosqueCommunityHeader(title: l10n.mosqueCommunityTitle),
        ),
      );
    }

    final avg = averageRating(_reviews);
    final events = _service.eventsForMosque(mosque.id);
    final classes = _service.classesForMosque(mosque.id);
    final needs = _service.volunteerNeeds(mosqueId: mosque.id);
    final loading = _reviewsService == null;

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
                  title: mosque.name(isArabic),
                  subtitle: '${mosque.city(isArabic)} · ${mosque.address(isArabic)}',
                ),
                Expanded(
                  child: loading
                      ? const Center(child: TakwaLoadingIndicator())
                      : ListView(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          children: [
                            Row(
                              children: [
                                MosqueStarsRow(rating: avg, size: 20),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  '${avg.toStringAsFixed(1)} · ${_reviews.length} ${l10n.mosqueReviewsLabel}',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: context.colors.goldText,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              mosque.about(isArabic),
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(height: 1.55),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () =>
                                        unawaited(_openDirections(mosque)),
                                    icon: const Icon(
                                      Icons.directions_rounded,
                                      size: 18,
                                    ),
                                    label: Text(l10n.mosqueDirectionsButton),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => unawaited(_callMosque(mosque)),
                                    icon: const Icon(Icons.call_rounded, size: 18),
                                    label: Text(mosque.phone),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            _SectionTitle(
                              icon: Icons.volunteer_activism_rounded,
                              label: l10n.mosqueDonationInfoLabel,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              decoration: BoxDecoration(
                                color: context.colors.goldDim,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                                border: Border.all(
                                  color: context.colors.gold.withValues(
                                    alpha: 0.4,
                                  ),
                                ),
                              ),
                              child: Text(
                                mosque.donation(isArabic),
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            _SectionTitle(
                              icon: Icons.event_rounded,
                              label: l10n.mosqueUpcomingEventsLabel,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            ...events.map(
                              (e) => Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.sm,
                                ),
                                child: _EventCard(event: e, isArabic: isArabic),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            _SectionTitle(
                              icon: Icons.menu_book_rounded,
                              label: l10n.mosqueWeeklyClassesLabel,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            ...classes.map(
                              (c) => Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.sm,
                                ),
                                child: _ClassRow(cls: c, isArabic: isArabic),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            _SectionTitle(
                              icon: Icons.people_rounded,
                              label: l10n.mosqueVolunteerNeedsLabel,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            ...needs.map(
                              (n) => Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.sm,
                                ),
                                child: _VolunteerRow(
                                  title: n.title(isArabic),
                                  description: n.description(isArabic),
                                  spotsLeft:
                                      n.spotsTotal -
                                      (_applied.contains(n.id) ? 1 : 0),
                                  applied: _applied.contains(n.id),
                                  onApply: () => unawaited(_toggleApply(n.id, n.mosqueId)),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Row(
                              children: [
                                Expanded(
                                  child: _SectionTitle(
                                    icon: Icons.star_rounded,
                                    label: l10n.mosqueReviewsLabel,
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: _showAddReview,
                                  icon: const Icon(Icons.edit_rounded, size: 18),
                                  label: Text(l10n.addReviewButton),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            if (_reviews.isEmpty)
                              Text(
                                l10n.reviewsEmpty,
                                style: Theme.of(context).textTheme.bodyMedium,
                              )
                            else
                              ..._reviews.map(
                                (r) => Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.sm,
                                  ),
                                  child: _ReviewCard(review: r, isArabic: isArabic),
                                ),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: context.colors.goldText),
        const SizedBox(width: AppSpacing.sm),
        Text(
          label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: context.colors.goldText,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event, required this.isArabic});

  final MosqueEvent event;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final date = event.date();
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: context.colors.gold.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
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
                  mosqueEventTypeLabel(event.type, l10n),
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: context.colors.goldText,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                '${mosqueWeekdayLabel(l10n, date.weekday)} ${date.day}/${date.month} · ${event.timeLabel(isArabic)}',
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            event.title(isArabic),
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(event.description(isArabic), style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _ClassRow extends StatelessWidget {
  const _ClassRow({required this.cls, required this.isArabic});

  final WeeklyClass cls;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: context.colors.gold.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: context.colors.goldDim,
              shape: BoxShape.circle,
            ),
            child: const Salah3DIcon(
              'learning-together',
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cls.title(isArabic),
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${mosqueWeekdayLabel(l10n, cls.dayOfWeek)} · ${cls.timeLabel(isArabic)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            cls.level(isArabic),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: context.colors.goldText,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _VolunteerRow extends StatelessWidget {
  const _VolunteerRow({
    required this.title,
    required this.description,
    required this.spotsLeft,
    required this.applied,
    required this.onApply,
  });

  final String title;
  final String description;
  final int spotsLeft;
  final bool applied;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: context.colors.gold.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(description, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  applied
                      ? l10n.volunteerAppliedLabel
                      : '$spotsLeft ${l10n.volunteerSpotsLabel}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: context.colors.goldText,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              FilledButton(
                onPressed: onApply,
                style: FilledButton.styleFrom(
                  backgroundColor: context.colors.goldDim,
                  foregroundColor: context.colors.goldText,
                ),
                child: Text(
                  applied ? l10n.volunteerAppliedLabel : l10n.volunteerApplyButton,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review, required this.isArabic});

  final MosqueReview review;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: context.colors.gold.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: context.colors.goldDim,
                child: Text(
                  review.authorName.isNotEmpty ? review.authorName[0] : '?',
                  style: TextStyle(
                    color: context.colors.goldText,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  review.authorName,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              MosqueStarsRow(rating: review.rating.toDouble()),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            review.text(isArabic),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _AddReviewSheet extends StatefulWidget {
  const _AddReviewSheet({required this.mosqueId, required this.reviewsService});

  final String mosqueId;
  final MosqueReviewsService reviewsService;

  @override
  State<_AddReviewSheet> createState() => _AddReviewSheetState();
}

class _AddReviewSheetState extends State<_AddReviewSheet> {
  final _nameController = TextEditingController();
  final _textController = TextEditingController();
  int _rating = 5;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _textController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    setState(() => _saving = true);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final text = _textController.text.trim();
    await widget.reviewsService.addReview(
      mosqueId: widget.mosqueId,
      authorName: _nameController.text,
      rating: _rating,
      textEn: isArabic ? '' : text,
      textAr: isArabic ? text : '',
    );
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.sm,
        AppSpacing.xl,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.addReviewButton,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Text(
                l10n.reviewRatingLabel,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(width: AppSpacing.md),
              for (var i = 1; i <= 5; i++)
                IconButton(
                  onPressed: () => setState(() => _rating = i),
                  icon: Icon(
                    i <= _rating ? Icons.star_rounded : Icons.star_border_rounded,
                    color: i <= _rating
                        ? context.colors.goldText
                        : Theme.of(context).hintColor,
                  ),
                ),
            ],
          ),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: l10n.reviewNameLabel,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _textController,
            minLines: 3,
            maxLines: 5,
            decoration: InputDecoration(
              labelText: l10n.reviewTextLabel,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: l10n.reviewSubmitButton,
            isLoading: _saving,
            onTap: _saving ? null : _submit,
          ),
        ],
      ),
    );
  }
}
