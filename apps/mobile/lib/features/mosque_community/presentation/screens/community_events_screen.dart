import 'package:flutter/material.dart';

import 'package:takwa/core/routes/app_routes.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../data/mosque_models.dart';
import '../../services/mosque_community_service.dart';
import '../widgets/feature_header.dart';
import 'package:takwa/core/widgets/salah3d_icon.dart';
import 'package:takwa/core/widgets/icon3d.dart';

/// Community events calendar: every upcoming event across the featured
/// mosques, filterable by type (lecture, iftaar, class, youth…).
class CommunityEventsScreen extends StatefulWidget {
  const CommunityEventsScreen({super.key});

  @override
  State<CommunityEventsScreen> createState() => _CommunityEventsScreenState();
}

class _CommunityEventsScreenState extends State<CommunityEventsScreen> {
  final _service = const MosqueCommunityService();
  MosqueEventType? _type;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final events = _service.allUpcomingEvents(type: _type);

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
                  title: l10n.communityEventsTitle,
                  subtitle: l10n.communityEventsSubtitle,
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: Text(l10n.eventsAllTypesLabel),
                        selected: _type == null,
                        onSelected: (_) => setState(() => _type = null),
                      ),
                      for (final t in MosqueEventType.values) ...[
                        const SizedBox(width: AppSpacing.sm),
                        ChoiceChip(
                          label: Text(mosqueEventTypeLabel(t, l10n)),
                          selected: _type == t,
                          onSelected: (_) => setState(() => _type = t),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: events.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.xl),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon3D(
                                  Icons.event_busy_rounded,
                                  size: 48,
                                  color: context.colors.goldText,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  l10n.eventsEmpty,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          itemCount: events.length,
                          itemBuilder: (context, i) {
                            final event = events[i];
                            final mosque = _service.mosqueById(event.mosqueId);
                            final date = event.date();
                            final showDateHeader =
                                i == 0 ||
                                events[i - 1].dayOffset != event.dayOffset;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (showDateHeader) ...[
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: AppSpacing.sm,
                                      top: AppSpacing.xs,
                                    ),
                                    child: Text(
                                      '${mosqueWeekdayLabel(l10n, date.weekday)} ${date.day}/${date.month}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            color: context.colors.goldText,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ),
                                ],
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.md,
                                  ),
                                  child: Material(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.surface,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.md,
                                    ),
                                    child: InkWell(
                                      onTap: mosque == null
                                          ? null
                                          : () => Navigator.pushNamed(
                                              context,
                                              Routes.mosqueDetail,
                                              arguments: mosque.id,
                                            ),
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.md,
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.all(
                                          AppSpacing.lg,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.md,
                                          ),
                                          border: Border.all(
                                            color: context.colors.gold
                                                .withValues(alpha: 0.3),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal:
                                                            AppSpacing.sm,
                                                        vertical:
                                                            AppSpacing.xxs,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        context.colors.goldDim,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          AppRadius.sm,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    mosqueEventTypeLabel(
                                                      event.type,
                                                      l10n,
                                                    ),
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .labelMedium
                                                        ?.copyWith(
                                                          color: context
                                                              .colors
                                                              .goldText,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                  ),
                                                ),
                                                const SizedBox(
                                                  width: AppSpacing.sm,
                                                ),
                                                Text(
                                                  event.timeLabel(isArabic),
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelLarge,
                                                ),
                                              ],
                                            ),
                                            const SizedBox(
                                              height: AppSpacing.sm,
                                            ),
                                            Text(
                                              event.title(isArabic),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                            const SizedBox(
                                              height: AppSpacing.xxs,
                                            ),
                                            Text(
                                              event.description(isArabic),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall,
                                            ),
                                            if (mosque != null) ...[
                                              const SizedBox(
                                                height: AppSpacing.sm,
                                              ),
                                              Row(
                                                children: [
                                                  Salah3DIcon('mosque',
                                                    size: 16,
                                                    color: context
                                                        .colors
                                                        .goldText,
                                                  ),
                                                  const SizedBox(
                                                    width: AppSpacing.xs,
                                                  ),
                                                  Text(
                                                    '${mosque.name(isArabic)} · ${mosque.city(isArabic)}',
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .labelLarge
                                                        ?.copyWith(
                                                          color: context
                                                              .colors
                                                              .goldText,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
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
