import 'package:flutter/material.dart';

import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/icon3d.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../services/quran_themes_service.dart';
import '../widgets/feature_header.dart';
import 'quran_theme_detail_screen.dart';
import 'quran_search_screen.dart' show ThemeTile;

/// Browse the Qur'an by topic (patience, gratitude, mercy…): a searchable
/// list of curated themes, each opening its verse collection.
class QuranThemesScreen extends StatefulWidget {
  const QuranThemesScreen({super.key});

  @override
  State<QuranThemesScreen> createState() => _QuranThemesScreenState();
}

class _QuranThemesScreenState extends State<QuranThemesScreen> {
  final _service = const QuranThemesService();
  final _queryController = TextEditingController();

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final themes = _service.searchThemes(_queryController.text);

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
                  title: l10n.quranThemesTitle,
                  subtitle: l10n.quranThemesSubtitle,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: TextField(
                    controller: _queryController,
                    decoration: InputDecoration(
                      hintText: l10n.quranThemesSearchHint,
                      prefixIcon: const Icon3D(Icons.search_rounded, size: 20),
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
                  child: themes.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.xl),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon3D(Icons.search_off_rounded,
                                  size: 48,
                                  color: context.colors.goldText,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  l10n.quranThemesNoResults,
                                  textAlign: TextAlign.center,
                                  style:
                                      Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          itemCount: themes.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.md),
                          itemBuilder: (context, i) => ThemeTile(
                            theme: themes[i],
                            isArabic: isArabic,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    QuranThemeDetailScreen(theme: themes[i]),
                              ),
                            ),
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
}
