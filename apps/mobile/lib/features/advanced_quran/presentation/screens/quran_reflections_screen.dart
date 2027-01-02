import 'package:flutter/material.dart';

import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../data/quran_corpus.dart';
import '../../data/quran_reflections.dart';
import '../../services/reflections_service.dart';
import '../widgets/feature_header.dart';
import 'reflection_detail_screen.dart';
import 'package:takwa/core/widgets/icon3d.dart';

/// Daily Reflections: today's reflection as a hero card (picked
/// deterministically by day of year), with the full archive below.
class QuranReflectionsScreen extends StatelessWidget {
  const QuranReflectionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    const service = ReflectionsService();
    final today = service.reflectionForDate(DateTime.now());
    final archive = service.all();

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
                AdvancedQuranHeader(title: l10n.quranReflectionsTitle),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    children: [
                      Text(
                        l10n.reflectionOfTheDay,
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(
                              color: context.colors.goldText,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _ReflectionCard(
                        reflection: today,
                        isArabic: isArabic,
                        hero: true,
                        onTap: () => _open(context, today),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Text(
                        l10n.reflectionBrowseTitle,
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(
                              color: context.colors.goldText,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ...archive.map(
                        (r) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.md,
                          ),
                          child: _ReflectionCard(
                            reflection: r,
                            isArabic: isArabic,
                            hero: false,
                            onTap: () => _open(context, r),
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

  void _open(BuildContext context, QuranReflection reflection) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReflectionDetailScreen(reflection: reflection),
      ),
    );
  }
}

class _ReflectionCard extends StatelessWidget {
  const _ReflectionCard({
    required this.reflection,
    required this.isArabic,
    required this.hero,
    required this.onTap,
  });

  final QuranReflection reflection;
  final bool isArabic;
  final bool hero;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = isArabic ? reflection.titleAr : reflection.titleEn;
    final body = isArabic ? reflection.bodyAr : reflection.bodyEn;
    final refLabel =
        '${QuranCorpus.surahNameEn(reflection.ref.surah)} • ${reflection.ref.label}';

    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: EdgeInsets.all(hero ? AppSpacing.xl : AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: context.colors.gold.withValues(alpha: hero ? 0.45 : 0.25),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon3D(
                    Icons.wb_sunny_outlined,
                    size: 18,
                    color: context.colors.goldText,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      refLabel,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: context.colors.goldText,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                title,
                style: (hero
                        ? Theme.of(context).textTheme.titleLarge
                        : Theme.of(context).textTheme.titleMedium)
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                body,
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: hero ? null : 3,
                overflow: hero ? null : TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
