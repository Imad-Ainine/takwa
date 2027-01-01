import 'package:flutter/material.dart';

import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../data/numerical_facts.dart';
import '../../services/numerical_facts_service.dart';
import '../widgets/feature_header.dart';

/// Numerical Facts: counts and patterns in the Qur'an, filterable by
/// category, with each fact expanding into a detail sheet.
class NumericalFactsScreen extends StatefulWidget {
  const NumericalFactsScreen({super.key});

  @override
  State<NumericalFactsScreen> createState() => _NumericalFactsScreenState();
}

class _NumericalFactsScreenState extends State<NumericalFactsScreen> {
  final _service = const NumericalFactsService();
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final facts = _service.factsForCategory(_selectedCategory);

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
                AdvancedQuranHeader(
                  title: l10n.numericalFactsTitle,
                  subtitle: l10n.numericalFactsSubtitle,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      ChoiceChip(
                        label: Text(l10n.numericalFactsAllLabel),
                        selected: _selectedCategory == null,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = null),
                      ),
                      for (final id in _service.categoryIds())
                        ChoiceChip(
                          label: Text(
                            _categoryLabel(id, isArabic),
                          ),
                          selected: _selectedCategory == id,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = id),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: facts.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, i) => _FactTile(
                      fact: facts[i],
                      isArabic: isArabic,
                      onTap: () => _showDetail(context, facts[i], isArabic),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _categoryLabel(String id, bool isArabic) {
    final cat = kNumericalFactCategories[id];
    if (cat == null) return id;
    return isArabic ? cat.ar : cat.en;
  }

  void _showDetail(BuildContext context, NumericalFact fact, bool isArabic) {
    final title = isArabic ? fact.titleAr : fact.titleEn;
    final description = isArabic ? fact.descriptionAr : fact.descriptionEn;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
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
            Text(
              fact.value,
              style: Theme.of(sheetContext).textTheme.displaySmall?.copyWith(
                color: sheetContext.colors.goldText,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              title,
              style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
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

class _FactTile extends StatelessWidget {
  const _FactTile({
    required this.fact,
    required this.isArabic,
    required this.onTap,
  });

  final NumericalFact fact;
  final bool isArabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = isArabic ? fact.titleAr : fact.titleEn;
    final description = isArabic ? fact.descriptionAr : fact.descriptionEn;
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 86,
                child: Text(
                  fact.value,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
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
            ],
          ),
        ),
      ),
    );
  }
}
