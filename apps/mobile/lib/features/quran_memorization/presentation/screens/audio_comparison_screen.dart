// Audio Comparison Screen
//
// Screen for recording recitation and comparing with Qari audio.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:takwa/l10n/app_localizations.dart';
import 'package:takwa/features/quran_memorization/services/audio_comparison_service.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/takwa_loading_indicator.dart';

/// Screen for recording and comparing Quran recitation.
class AudioComparisonScreen extends StatefulWidget {
  const AudioComparisonScreen({super.key});

  @override
  State<AudioComparisonScreen> createState() => _AudioComparisonScreenState();
}

class _AudioComparisonScreenState extends State<AudioComparisonScreen> {
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    unawaited(_initialize());
  }

  Future<void> _initialize() async {
    await AudioComparisonService.initialize();
    if (!mounted) return;
    setState(() => _isInitialized = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        title: Text(l10n.audioComparisonTitle),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: _isInitialized
          ? _buildContent(context, l10n)
          : const TakwaLoadingIndicator(),
    );
  }

  Widget _buildContent(BuildContext context, AppLocalizations l10n) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Select Qari
        _SectionTitle(title: l10n.selectQari),
        _QariSelector(
          currentQari: AudioComparisonService.currentQari,
          onQariSelected: (qari) {
            setState(() {});
          },
        ),
        const Divider(height: 32),

        // Select Surah and Ayahs
        _SectionTitle(title: l10n.selectSurah),
        _SurahSelector(
          onSurahSelected: (surah, startAyah, endAyah) {
            // Set for comparison
          },
        ),
        const Divider(height: 32),

        // Record Button
        _SectionTitle(title: l10n.recordRecitation),
        _RecordButton(
          isRecording: AudioComparisonService.isRecording,
          onStart: () async {
            final path = await AudioComparisonService.startRecording();
            if (!context.mounted) return;
            if (path != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.recordingStarted)),
              );
            }
          },
          onStop: () async {
            final path = await AudioComparisonService.stopRecording();
            if (!context.mounted) return;
            if (path != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.recordingSaved)),
              );
            }
          },
          onCancel: () async {
            await AudioComparisonService.cancelRecording();
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.recordingCancelled)),
            );
          },
        ),
        const Divider(height: 32),

        // Playback Section
        _SectionTitle(title: l10n.compareRecitation),
        _PlaybackSection(
          isComparing: AudioComparisonService.isComparing,
          onPlayQari: () {
            // Play Qari audio
          },
          onPlayRecording: () {
            // Play recording
          },
          onStopAll: () {
            unawaited(AudioComparisonService.stopQariAudio());
            unawaited(AudioComparisonService.stopRecordingPlayback());
          },
        ),
        const Divider(height: 32),

        // Tips
        _SectionTitle(title: l10n.tips),
        _TipsList(),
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

class _QariSelector extends StatelessWidget {
  final String currentQari;
  final ValueChanged<String> onQariSelected;

  const _QariSelector({
    required this.currentQari,
    required this.onQariSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: AudioComparisonService.availableQaris.map((qari) {
        final isSelected = qari == currentQari;
        return ChoiceChip(
          label: Text(qari),
          selected: isSelected,
          onSelected: (selected) {
            if (selected) onQariSelected(qari);
          },
        );
      }).toList(),
    );
  }
}

class _SurahSelector extends StatelessWidget {
  final Function(String, int, int) onSurahSelected;

  const _SurahSelector({required this.onSurahSelected});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
              title: const Text('Surah'),
              subtitle: const Text('Select surah to practice'),
              trailing: const Icon(Icons.arrow_drop_down),
              onTap: () {
                // Would open surah picker
              },
            ),
            const Divider(height: 16),
            ListTile(
              title: const Text('From Ayah'),
              subtitle: const Text('Starting ayah number'),
              trailing: const Icon(Icons.arrow_drop_down),
              onTap: () {
                // Would open ayah picker
              },
            ),
            const Divider(height: 16),
            ListTile(
              title: const Text('To Ayah'),
              subtitle: const Text('Ending ayah number'),
              trailing: const Icon(Icons.arrow_drop_down),
              onTap: () {
                // Would open ayah picker
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _RecordButton extends StatelessWidget {
  final bool isRecording;
  final Future<void> Function() onStart;
  final Future<void> Function() onStop;
  final Future<void> Function() onCancel;

  const _RecordButton({
    required this.isRecording,
    required this.onStart,
    required this.onStop,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: isRecording
          ? Theme.of(context).colorScheme.error.withValues(alpha: 0.2)
          : Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(
              width: 80,
              height: 80,
              child: FloatingActionButton(
                heroTag: 'record',
                backgroundColor: isRecording
                    ? Theme.of(context).colorScheme.error
                    : Theme.of(context).colorScheme.primary,
                onPressed: isRecording ? onStop : onStart,
                child: Icon(
                  isRecording ? Icons.stop : Icons.mic,
                  size: 40,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (isRecording)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: onStop,
                    child: const Text('Stop'),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: onCancel,
                    child: const Text('Cancel'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _PlaybackSection extends StatelessWidget {
  final bool isComparing;
  final VoidCallback onPlayQari;
  final VoidCallback onPlayRecording;
  final VoidCallback onStopAll;

  const _PlaybackSection({
    required this.isComparing,
    required this.onPlayQari,
    required this.onPlayRecording,
    required this.onStopAll,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.music_note),
              title: const Text('Play Qari Audio'),
              subtitle: const Text('Listen to the correct recitation'),
              trailing: ElevatedButton(
                onPressed: onPlayQari,
                child: const Text('Play'),
              ),
            ),
            const Divider(height: 16),
            ListTile(
              leading: const Icon(Icons.volume_up),
              title: const Text('Play Your Recording'),
              subtitle: const Text('Listen to your recitation'),
              trailing: ElevatedButton(
                onPressed: onPlayRecording,
                child: const Text('Play'),
              ),
            ),
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.stop),
                  onPressed: onStopAll,
                  tooltip: 'Stop all',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TipsList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final tips = [
      'Listen to the Qari audio several times before recording',
      'Pay attention to makharij (exit points) of each letter',
      'Focus on tajweed rules like ghunnah, qalqalah, madd',
      'Record multiple times and compare each one',
      'Ask a teacher to verify your recitation',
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
                const Icon(Icons.lightbulb, color: Colors.amber),
                const SizedBox(width: 8),
                Text(
                  'Tips for Better Memorization',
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
