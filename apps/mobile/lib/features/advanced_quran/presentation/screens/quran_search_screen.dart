import 'package:flutter/material.dart';

import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../data/quran_corpus.dart';
import '../../data/quran_themes.dart';
import '../../services/quran_search_service.dart';
import '../widgets/feature_header.dart';
import '../widgets/verse_card.dart';
import 'quran_theme_detail_screen.dart';
import 'package:takwa/core/widgets/salah3d_icon.dart';

/// Qur'an search across three modes — verse text/reference, surah names,
/// and topics — switched with filter chips above the results.
class QuranSearchScreen extends StatefulWidget {
  const QuranSearchScreen({super.key});

  @override
  State<QuranSearchScreen> createState() => _QuranSearchScreenState();
}

class _QuranSearchScreenState extends State<QuranSearchScreen> {
  final _queryController = TextEditingController();
  QuranSearchMode _mode = QuranSearchMode.verses;
  late final QuranSearchService _search;

  @override
  void initState() {
    super.initState();
    // The corpus builds synchronously from the already-loaded library;
    // a single service instance keeps its normalized-text cache alive
    // across keystrokes.
    _search = QuranSearchService(corpus: QuranCorpus.all());
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  bool get _corpusReady => QuranCorpus.all().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final query = _queryController.text;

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
                AdvancedQuranHeader(title: l10n.quranSearchTitle),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: TextField(
                    controller: _queryController,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: l10n.quranSearchHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: query.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.clear_rounded),
                              onPressed: () {
                                _queryController.clear();
                                setState(() {});
                              },
                            ),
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
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      for (final mode in QuranSearchMode.values)
                        ChoiceChip(
                          label: Text(_modeLabel(l10n, mode)),
                          selected: _mode == mode,
                          onSelected: (_) => setState(() => _mode = mode),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(child: _buildResults(context, l10n, isArabic, query)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _modeLabel(AppLocalizations l10n, QuranSearchMode mode) =>
      switch (mode) {
        QuranSearchMode.verses => l10n.quranSearchModeVerses,
        QuranSearchMode.surahs => l10n.quranSearchModeSurahs,
        QuranSearchMode.themes => l10n.quranSearchModeThemes,
      };

  Widget _buildResults(
    BuildContext context,
    AppLocalizations l10n,
    bool isArabic,
    String query,
  ) {
    if (!_corpusReady && _mode == QuranSearchMode.verses) {
      return _CenterMessage(
        icon: Icon(
          Icons.hourglass_top_rounded,
          size: 48,
          color: context.colors.goldText,
        ),
        message: l10n.quranSearchLoading,
      );
    }
    if (query.trim().isEmpty) {
      return _CenterMessage(
        icon: const Salah3DIcon('search-ayah', size: 48),
        message: l10n.quranSearchEmpty,
      );
    }

    return switch (_mode) {
      QuranSearchMode.verses => _verseResults(context, l10n, query),
      QuranSearchMode.surahs => _surahResults(context, l10n, isArabic, query),
      QuranSearchMode.themes => _themeResults(context, l10n, isArabic, query),
    };
  }

  Widget _verseResults(BuildContext context, AppLocalizations l10n, String q) {
    final hits = _search.searchVerses(q);
    if (hits.isEmpty) {
      return _CenterMessage(
        icon: const Salah3DIcon('search-ayah', size: 48),
        message: l10n.quranSearchNoResults,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ResultsHeader(label: '${l10n.quranSearchResultsLabel}: ${hits.length}'),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: hits.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, i) => VerseCard(
              verse: hits[i],
              highlightQuery: q,
              maxLines: 4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _surahResults(
    BuildContext context,
    AppLocalizations l10n,
    bool isArabic,
    String q,
  ) {
    final hits = _search.searchSurahs(q);
    if (hits.isEmpty) {
      return _CenterMessage(
        icon: const Salah3DIcon('search-ayah', size: 48),
        message: l10n.quranSearchNoResults,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ResultsHeader(label: '${l10n.quranSearchResultsLabel}: ${hits.length}'),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: hits.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, i) {
              final meta = hits[i];
              return Material(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: InkWell(
                  onTap: () => openSurahInReader(context, meta.number),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: context.colors.gold.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: context.colors.goldDim,
                          child: Text(
                            '${meta.number}',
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
                                isArabic ? meta.nameAr : meta.nameEn,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                '${meta.ayahCount} ${l10n.quranSearchModeVerses} • '
                                '${meta.type == 'meccan' ? 'Makki' : 'Madani'}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          isArabic ? meta.nameEn : meta.nameAr,
                          style: const TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 16,
                          ),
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
    );
  }

  Widget _themeResults(
    BuildContext context,
    AppLocalizations l10n,
    bool isArabic,
    String q,
  ) {
    final hits = _search.searchThemes(q);
    if (hits.isEmpty) {
      return _CenterMessage(
        icon: const Salah3DIcon('search-ayah', size: 48),
        message: l10n.quranSearchNoResults,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ResultsHeader(label: '${l10n.quranSearchResultsLabel}: ${hits.length}'),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: hits.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, i) => _ThemeTile(
              theme: hits[i],
              isArabic: isArabic,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => QuranThemeDetailScreen(theme: hits[i]),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ResultsHeader extends StatelessWidget {
  const _ResultsHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Text(
        label,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: context.colors.goldText,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _CenterMessage extends StatelessWidget {
  const _CenterMessage({required this.icon, required this.message});

  final Widget icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

/// Theme row used by both search results and the themes browse screen.
class ThemeTile extends StatelessWidget {
  const ThemeTile({
    super.key,
    required this.theme,
    required this.isArabic,
    required this.onTap,
  });

  final QuranTheme theme;
  final bool isArabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _ThemeTile(theme: theme, isArabic: isArabic, onTap: onTap);
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
    required this.theme,
    required this.isArabic,
    required this.onTap,
  });

  final QuranTheme theme;
  final bool isArabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = isArabic ? theme.titleAr : theme.titleEn;
    final description = isArabic ? theme.descriptionAr : theme.descriptionEn;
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
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: context.colors.goldDim,
                  shape: BoxShape.circle,
                ),
                child: const Salah3DIcon('translation'),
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
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '${AppLocalizations.of(context)!.quranSearchModeVerses}: ${theme.refs.length}',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: context.colors.goldText,
                        fontWeight: FontWeight.bold,
                      ),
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
