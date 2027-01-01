import 'package:flutter/material.dart';

import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../data/timeline_models.dart';

/// Shared timeline UI for the Seerah and Islamic-history screens:
/// era filter chips on top, then a vertical rail of events. Tapping an
/// event opens its detail bottom sheet.
class TimelineListView extends StatelessWidget {
  const TimelineListView({
    super.key,
    required this.eras,
    required this.events,
    required this.selectedEraId,
    required this.onEraSelected,
    required this.isArabic,
  });

  final List<TimelineEra> eras;
  final List<TimelineEvent> events;
  final String? selectedEraId;
  final ValueChanged<String?> onEraSelected;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            children: [
              ChoiceChip(
                label: Text(l10n.timelineAllErasLabel),
                selected: selectedEraId == null,
                onSelected: (_) => onEraSelected(null),
              ),
              for (final era in eras) ...[
                const SizedBox(width: AppSpacing.sm),
                ChoiceChip(
                  label: Text(isArabic ? era.titleAr : era.titleEn),
                  selected: selectedEraId == era.id,
                  onSelected: (_) => onEraSelected(era.id),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            itemCount: events.length,
            itemBuilder: (context, i) => _TimelineRow(
              event: events[i],
              isArabic: isArabic,
              isLast: i == events.length - 1,
              onTap: () => _showDetail(context, events[i]),
            ),
          ),
        ),
      ],
    );
  }

  void _showDetail(BuildContext context, TimelineEvent event) {
    final year = isArabic ? event.yearLabelAr : event.yearLabelEn;
    final title = isArabic ? event.titleAr : event.titleEn;
    final description = isArabic
        ? event.descriptionAr
        : event.descriptionEn;
    final era = timelineEraTitle(
      event.eraId,
      eras,
      isArabic,
    );
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.sm,
          AppSpacing.xl,
          AppSpacing.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
                    color: sheetContext.colors.goldDim,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    year,
                    style: Theme.of(sheetContext).textTheme.labelLarge
                        ?.copyWith(
                          color: sheetContext.colors.goldText,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  era,
                  style: Theme.of(sheetContext).textTheme.labelLarge,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              description,
              style: Theme.of(
                sheetContext,
              ).textTheme.bodyMedium?.copyWith(height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.event,
    required this.isArabic,
    required this.isLast,
    required this.onTap,
  });

  final TimelineEvent event;
  final bool isArabic;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final year = isArabic ? event.yearLabelAr : event.yearLabelEn;
    final title = isArabic ? event.titleAr : event.titleEn;
    final description = isArabic
        ? event.descriptionAr
        : event.descriptionEn;
    final gold = context.colors.gold;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 72,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  year,
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: context.colors.goldText,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    color: gold,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).colorScheme.surface,
                      width: 2,
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: gold.withValues(alpha: 0.35),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: isLast ? AppSpacing.xs : AppSpacing.lg,
              ),
              child: Material(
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
                        color: gold.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          description,
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
