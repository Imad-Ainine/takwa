// Verse-by-Verse Memorization Screen
//
// Step-by-step Quran memorization aid.

import 'package:flutter/material.dart';
import 'package:takwa/l10n/app_localizations.dart';
import 'package:takwa/features/quran_memorization/services/verse_by_verse_service.dart';
import 'package:takwa/core/theme/app_theme.dart';

/// Screen for verse-by-verse Quran memorization.
class VerseByVerseScreen extends StatefulWidget {
  const VerseByVerseScreen({super.key});

  @override
  State<VerseByVerseScreen> createState() => _VerseByVerseScreenState();
}

class _VerseByVerseScreenState extends State<VerseByVerseScreen> {
  String? _currentSurah;
  int _currentAyah = 1;
  bool _isMemorizing = false;
  int _level = 0; // 0 = Beginner, 1 = Intermediate, 2 = Advanced

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        title: Text(l10n.verseByVerseTitle),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        actions: [
          // Level selector
          PopupMenuButton<int>(
            onSelected: (value) => setState(() => _level = value),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 0, child: Text('Beginner')),
              const PopupMenuItem(value: 1, child: Text('Intermediate')),
              const PopupMenuItem(value: 2, child: Text('Advanced')),
            ],
            tooltip: 'Select Level',
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              // Would show history
            },
            tooltip: 'History',
          ),
        ],
      ),
      body: _isMemorizing
          ? _MemorizationActiveView(context, l10n)
          : _MemorizationSetupView(context, l10n),
    );
  }

  Widget _MemorizationSetupView(BuildContext context, AppLocalizations l10n) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Select Surah
        _SectionTitle(title: l10n.selectSurah),
        _SurahSelection(
          surahs: VerseByVerseService.getRecommendedSurahs(
            VerseByVerseService.levels[_level].id,
          ),
          selectedSurah: _currentSurah,
          onSurahSelected: (surah) {
            setState(() => _currentSurah = surah);
          },
        ),
        const Divider(height: 32),

        // Select Ayahs
        if (_currentSurah != null) ...[
          _SectionTitle(title: l10n.selectAyahs),
          _AyahSelection(
            surah: _currentSurah!,
            onAyahsSelected: (start, end) {
              setState(() {
                _currentAyah = start;
              });
            },
          ),
          const Divider(height: 32),
        ],

        // Start Memorization
        if (_currentSurah != null) ...[
          _SectionTitle(title: l10n.startMemorization),
          _StartMemorizationButton(
            surah: _currentSurah!,
            startAyah: _currentAyah,
            endAyah: _currentAyah + 2, // Default 3 verses
            onStart: () {
              setState(() => _isMemorizing = true);
            },
          ),
        ],

        // Tips
        _SectionTitle(title: l10n.memorizationTips),
        _MemorizationTips(),
      ],
    );
  }

  Widget _MemorizationActiveView(BuildContext context, AppLocalizations l10n) {
    return Column(
      children: [
        // Top bar
        _MemorizationTopBar(
          surah: _currentSurah!,
          currentVerse: _currentAyah,
          onBack: () {
            setState(() => _isMemorizing = false);
          },
        ),

        // Main content
        Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Surah name
                Text(
                  _currentSurah!,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Ayah $_currentAyah',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 32),

                // Ayah display
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Verse $_currentAyah content would be displayed here',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontFamily: 'Arabic',
                          fontSize: 24,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 32),

                // Action buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Mark as needs review
                    ElevatedButton.icon(
                      icon: const Icon(Icons.refresh),
                      label: Text(l10n.needsReview),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.tertiary,
                      ),
                      onPressed: () {
                        // Would mark for review
                      },
                    ),
                    const SizedBox(width: 16),
                    // Mark as memorized
                    ElevatedButton.icon(
                      icon: const Icon(Icons.check),
                      label: Text(l10n.memorized),
                      onPressed: () {
                        // Would mark as memorized and move to next
                        setState(() {
                          _currentAyah++;
                          if (_currentAyah > 10) { // Example limit
                            setState(() => _isMemorizing = false);
                          }
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Navigation buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.skip_previous),
                      onPressed: () {
                        if (_currentAyah > 1) {
                          setState(() => _currentAyah--);
                        }
                      },
                      tooltip: 'Previous',
                    ),
                    const SizedBox(width: 24),
                    FloatingActionButton(
                      heroTag: 'play',
                      child: const Icon(Icons.play_arrow),
                      onPressed: () {
                        // Would play audio
                      },
                    ),
                    const SizedBox(width: 24),
                    IconButton(
                      icon: const Icon(Icons.skip_next),
                      onPressed: () {
                        if (_currentAyah < 10) {
                          setState(() => _currentAyah++);
                        }
                      },
                      tooltip: 'Next',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.secondary,
            ),
      ),
    );
  }
}

class _SurahSelection extends StatelessWidget {
  final List<String> surahs;
  final String? selectedSurah;
  final ValueChanged<String> onSurahSelected;

  const _SurahSelection({
    required this.surahs,
    required this.selectedSurah,
    required this.onSurahSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: surahs.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final surah = surahs[index];
          final isSelected = surah == selectedSurah;

          return ListTile(
            leading: isSelected
                ? const Icon(Icons.check, color: Colors.green)
                : null,
            title: Text(surah),
            onTap: () => onSurahSelected(surah),
          );
        },
      ),
    );
  }
}

class _AyahSelection extends StatelessWidget {
  final String surah;
  final Function(int, int) onAyahsSelected;

  const _AyahSelection({
    required this.surah,
    required this.onAyahsSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Surah: $surah'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ListTile(
                    title: const Text('From'),
                    subtitle: const Text('Starting ayah'),
                    trailing: const Icon(Icons.arrow_forward),
                    onTap: () {
                      // Would open ayah picker
                      onAyahsSelected(1, 3);
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ListTile(
                    title: const Text('To'),
                    subtitle: const Text('Ending ayah'),
                    trailing: const Icon(Icons.arrow_back),
                    onTap: () {
                      // Would open ayah picker
                      onAyahsSelected(1, 3);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StartMemorizationButton extends StatelessWidget {
  final String surah;
  final int startAyah;
  final int endAyah;
  final VoidCallback onStart;

  const _StartMemorizationButton({
    required this.surah,
    required this.startAyah,
    required this.endAyah,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.all(16),
        minimumSize: const Size(double.infinity, 50),
      ),
      onPressed: onStart,
      child: Column(
        children: [
          const Icon(Icons.play_arrow, size: 32),
          const SizedBox(height: 8),
          Text('Start Memorizing'),
          const SizedBox(height: 4),
          Text(
            '$surah: Ayah $startAyah - $endAyah',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _MemorizationTopBar extends StatelessWidget {
  final String surah;
  final int currentVerse;
  final VoidCallback onBack;

  const _MemorizationTopBar({
    required this.surah,
    required this.currentVerse,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: onBack,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(surah),
                Text('Ayah $currentVerse'),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.pause),
            onPressed: () {
              VerseByVerseService.stopMemorization();
            },
            tooltip: 'Pause',
          ),
        ],
      ),
    );
  }
}

class _MemorizationTips extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final tips = [
      'Listen to the verse multiple times before memorizing',
      'Understand the meaning to help memorization',
      'Break long verses into smaller parts',
      'Repeat each verse 10-20 times',
      'Recite from memory without looking',
      'Have someone listen and correct you',
      'Review previously memorized verses regularly',
      'Be consistent - memorize a little every day',
    ];

    return Card(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb, color: Colors.amber),
                const SizedBox(width: 8),
                Text(
                  'Memorization Tips',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...tips.map((tip) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• '),
                      Expanded(child: Text(tip)),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
