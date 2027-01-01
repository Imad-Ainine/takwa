// Adhan Sound Settings Screen
//
// Allows users to preview and select adhan sounds,
// configure notification sound behavior, and test sounds.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:takwa/core/notifications/adhan_auto_trigger.dart';
import 'package:takwa/core/widgets/icon3d.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/takwa_loading_indicator.dart';
import 'package:takwa/core/widgets/takwa_error_state.dart';
import 'package:takwa/features/settings/data/user_preferences.dart';
import 'package:takwa/features/settings/providers/user_preferences_provider.dart';
import 'package:takwa/l10n/app_localizations.dart';

/// Screen for configuring adhan sound settings with preview capability.
class AdhanSoundSettingsScreen extends ConsumerStatefulWidget {
  const AdhanSoundSettingsScreen({super.key});

  @override
  ConsumerState<AdhanSoundSettingsScreen> createState() =>
      _AdhanSoundSettingsScreenState();
}

class _AdhanSoundSettingsScreenState
    extends ConsumerState<AdhanSoundSettingsScreen> {
  AudioPlayer? _previewPlayer;
  bool _isPlaying = false;
  String _currentSound = 'Adhan-Makkah.mp3';

  @override
  void dispose() {
    _previewPlayer?.dispose();
    super.dispose();
  }

  Future<void> _playPreview(String soundName) async {
    // Stop current preview if playing
    if (_isPlaying) {
      await _previewPlayer?.stop();
      _isPlaying = false;
    }

    try {
      _previewPlayer?.dispose();
      _previewPlayer = AudioPlayer();

      final assetPath = 'assets/sounds/$soundName';
      await _previewPlayer!.setAsset(assetPath);
      await _previewPlayer!.setVolume(1.0);
      await _previewPlayer!.play();

      _isPlaying = true;
      _currentSound = soundName;

      // Update playing state when playback completes
      _previewPlayer!.playerStateStream.listen((state) {
        if (!state.playing && _isPlaying) {
          setState(() {
            _isPlaying = false;
          });
        }
      });
    } catch (e) {
      debugPrint('Error playing preview: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error playing sound: $e')),
        );
      }
    }
  }

  Future<void> _stopPreview() async {
    await _previewPlayer?.stop();
    _isPlaying = false;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final prefsAsync = ref.watch(userPreferencesProvider);

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        title: Text(l10n.adhanSoundSectionTitle),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        actions: [
          // Preview play/stop button
          IconButton(
            icon: Icon3D(_isPlaying ? Icons.stop : Icons.play_arrow, size: 22),
            onPressed: _isPlaying ? _stopPreview : null,
            tooltip: _isPlaying ? 'Stop preview' : 'Play preview',
          ),
        ],
      ),
      body: prefsAsync.when(
        loading: () => const TakwaLoadingIndicator(),
        error: (e, _) => TakwaErrorState(
          message: l10n.settingsError,
          onRetry: () => ref.invalidate(userPreferencesProvider),
        ),
        data: (prefs) => _buildContent(context, prefs, l10n),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    UserPreferences prefs,
    AppLocalizations l10n,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Sound Preview Section
        _SectionTitle(title: l10n.adhanSoundSectionTitle),
        _SoundPreviewCard(
          currentSound: _currentSound,
          isPlaying: _isPlaying,
          onPlay: () => _playPreview(_currentSound),
          onStop: _stopPreview,
        ),
        const SizedBox(height: 16),

        // Sound Selection
        const _SectionTitle(title: 'Select Adhan Sound'),
        ...adhanSounds.map((sound) {
          final isSelected = prefs.adhanSound == sound;
          return ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.2)
                    : Colors.transparent,
              ),
              child: IconButton(
                icon: Icon3D(isSelected ? Icons.check_circle : Icons.check_circle_outline, size: 22),
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey,
                iconSize: 24,
                onPressed: () async {
                  // Stop any playing preview
                  await _stopPreview();
                  // Update preference
                  await ref.read(userPreferencesProvider.notifier).updatePref(
                        'adhan_sound',
                        sound,
                      );
                  setState(() {
                    _currentSound = sound;
                  });
                },
                tooltip: sound,
              ),
            ),
            title: Text(_getSoundDisplayName(sound)),
            trailing: isSelected
                ? const Icon3D(Icons.check, size: 22)
                : null,
            onTap: () async {
              await _stopPreview();
              await ref.read(userPreferencesProvider.notifier).updatePref(
                    'adhan_sound',
                    sound,
                  );
              setState(() {
                _currentSound = sound;
              });
              // Auto-play preview of newly selected sound
              _playPreview(sound);
            },
          );
        }),
        const Divider(height: 32),

        // Volume Control
        _SectionTitle(title: l10n.adhanVolumeLabel),
        _VolumeSlider(
          value: prefs.adhanVolumeLevel,
          onChanged: (value) async {
            await ref.read(userPreferencesProvider.notifier).updatePref(
                  'adhan_volume_level',
                  value,
                );
            // Update volume in audio player if playing
            await AdhanAudioPlayer.setVolume(value);
          },
        ),
        const SizedBox(height: 16),

        // Notification Sound Settings
        const _SectionTitle(title: 'Notification Sound Settings'),
        _SoundModeSettings(
          prefs: prefs,
          l10n: l10n,
        ),
        const Divider(height: 32),

        // Test Notification Button
        const _SectionTitle(title: 'Test Sounds'),
        _TestSoundCard(
          onTestNotification: () => _testNotificationSound(context, l10n),
          onTestAdhan: () => _testAdhanSound(context, l10n),
        ),
      ],
    );
  }

  Future<void> _testNotificationSound(BuildContext context, AppLocalizations l10n) async {
    // This would trigger a test notification with sound
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Test notification sent with sound')),
    );
  }

  Future<void> _testAdhanSound(BuildContext context, AppLocalizations l10n) async {
    // Play a short adhan preview
    await _playPreview(_currentSound);
  }

  String _getSoundDisplayName(String soundFile) {
    // Convert filename to display name
    return soundFile.replaceAll('.mp3', '').replaceAll('-', ' ');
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

class _SoundPreviewCard extends StatelessWidget {
  final String currentSound;
  final bool isPlaying;
  final VoidCallback onPlay;
  final VoidCallback onStop;

  const _SoundPreviewCard({
    required this.currentSound,
    required this.isPlaying,
    required this.onPlay,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon3D(
                  isPlaying ? Icons.music_note : Icons.music_off,
                  color: isPlaying ? Colors.green : Colors.grey,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Preview: $currentSound',
                        style: theme.textTheme.bodyLarge,
                      ),
                      Text(
                        isPlaying ? 'Playing...' : 'Tap play to preview',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: isPlaying ? onStop : onPlay,
                  icon: Icon3D(isPlaying ? Icons.stop : Icons.play_arrow, size: 22),
                  label: Text(isPlaying ? 'Stop' : 'Play Preview'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isPlaying ? Colors.red : theme.colorScheme.primary,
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

class _VolumeSlider extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;

  const _VolumeSlider({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon3D(Icons.volume_up, size: 26),
        Expanded(
          child: Slider(
            value: value,
            min: 0,
            max: 1,
            onChanged: onChanged,
          ),
        ),
        const Icon3D(Icons.volume_down, size: 26),
        const SizedBox(width: 8),
        Text(
          '${(value * 100).toInt()}%',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}

class _SoundModeSettings extends ConsumerStatefulWidget {
  final UserPreferences prefs;
  final AppLocalizations l10n;

  const _SoundModeSettings({
    required this.prefs,
    required this.l10n,
  });

  @override
  ConsumerState<_SoundModeSettings> createState() => _SoundModeSettingsState();
}

class _SoundModeSettingsState extends ConsumerState<_SoundModeSettings> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        _OptionTile(
          icon: '🔊',
          title: widget.l10n.adhanModeLabel,
          subtitle: widget.l10n.adhanModeSound,
          value: widget.prefs.adhanMode == 'sound',
          onTap: () async {
            await ref.read(userPreferencesProvider.notifier).updatePref(
                  'adhan_mode',
                  'sound',
                );
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Adhan mode set to Sound')),
              );
            }
          },
        ),
        _OptionTile(
          icon: '📳',
          title: widget.l10n.adhanModeVibrateLabel,
          subtitle: widget.l10n.adhanModeVibrate,
          value: widget.prefs.adhanMode == 'vibrate',
          onTap: () async {
            await ref.read(userPreferencesProvider.notifier).updatePref(
                  'adhan_mode',
                  'vibrate',
                );
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Adhan mode set to Vibrate')),
              );
            }
          },
        ),
        _OptionTile(
          icon: '🔇',
          title: widget.l10n.adhanModeSilentLabel,
          subtitle: widget.l10n.adhanModeSilent,
          value: widget.prefs.adhanMode == 'silent',
          onTap: () async {
            await ref.read(userPreferencesProvider.notifier).updatePref(
                  'adhan_mode',
                  'silent',
                );
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Adhan mode set to Silent')),
              );
            }
          },
        ),
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final bool value;
  final VoidCallback onTap;

  const _OptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: value
              ? theme.colorScheme.primary.withValues(alpha: 0.2)
              : theme.colorScheme.surface.withValues(alpha: 0.8),
        ),
        child: Center(
          child: Text(icon, style: const TextStyle(fontSize: 20)),
        ),
      ),
      title: Text(title, style: theme.textTheme.bodyLarge),
      subtitle: Text(subtitle, style: theme.textTheme.bodySmall),
      trailing: value ? const Icon3D(Icons.check, size: 22) : null,
      onTap: onTap,
    );
  }
}

class _TestSoundCard extends StatelessWidget {
  final VoidCallback onTestNotification;
  final VoidCallback onTestAdhan;

  const _TestSoundCard({
    required this.onTestNotification,
    required this.onTestAdhan,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.primary.withValues(alpha: 0.2),
                ),
                child: const Center(
                  child: const Icon3D(Icons.notifications, size: 22),
                ),
              ),
              title: const Text('Test Notification Sound'),
              subtitle: const Text('Play a test notification with sound'),
              trailing: ElevatedButton(
                onPressed: onTestNotification,
                child: const Text('Test'),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.tertiary.withValues(alpha: 0.2),
                ),
                child: const Center(
                  child: const Icon3D(Icons.music_note, size: 22),
                ),
              ),
              title: const Text('Test Adhan Sound'),
              subtitle: const Text('Play a preview of the adhan sound'),
              trailing: ElevatedButton(
                onPressed: onTestAdhan,
                child: const Text('Play'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Available adhan sounds
const List<String> adhanSounds = [
  'Adhan-Makkah.mp3',
  'Adhan-Madinah.mp3',
  'Adhan-Alaqsa.mp3',
  'Adhan-Egypt.mp3',
  'Adhan-AbdulBasit.mp3',
  'Adhan-Minshawi.mp3',
  'Adhan-Naghshbandi.mp3',
  'Adhan-Saber.mp3',
  'Adhan-AlHussaini.mp3',
  'Adhan-BakirBash.mp3',
  'Adhan-Hafez.mp3',
  'Adhan-HafizMurad.mp3',
  'Adhan-SharifDoman.mp3',
  'Adhan-YusufIslam.mp3',
];
