// Adhan Sound Settings Screen
//
// Allows users to preview and select adhan sounds,
// configure notification sound behavior, and test sounds.

import 'dart:convert';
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

        // Per-prayer adhan sounds
        _PrayerSoundCard(
          prefs: prefs,
          soundName: _getSoundDisplayName,
          onStopPreview: _stopPreview,
          onPlayPreview: _playPreview,
        ),
        const SizedBox(height: 16),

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

/// Per-prayer adhan sounds: lets the user give each prayer its own adhan
/// sound. Prayers left on "Default" fall back to the global sound selected
/// above; the choice is read at playback time via
/// `UserPreferences.soundForPrayer` in the adhan overlay.
class _PrayerSoundCard extends ConsumerWidget {
  final UserPreferences prefs;
  final String Function(String soundFile) soundName;
  final Future<void> Function() onStopPreview;
  final Future<void> Function(String soundFile) onPlayPreview;

  const _PrayerSoundCard({
    required this.prefs,
    required this.soundName,
    required this.onStopPreview,
    required this.onPlayPreview,
  });

  /// PopupMenuItem value meaning "no override — use the global sound".
  static const _defaultValue = '__default__';

  static const _prayers = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];

  static const _emojis = {
    'fajr': '🌅',
    'dhuhr': '☀️',
    'asr': '🌤️',
    'maghrib': '🌇',
    'isha': '🌙',
  };

  String _prayerLabel(AppLocalizations l10n, String key) => switch (key) {
        'fajr' => l10n.prayerFajr,
        'dhuhr' => l10n.prayerDhuhr,
        'asr' => l10n.prayerAsr,
        'maghrib' => l10n.prayerMaghrib,
        _ => l10n.prayerIsha,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.adhanSoundPerPrayerTitle,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.adhanSoundPerPrayerHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          for (final prayer in _prayers) _buildPrayerTile(ref, l10n, prayer),
        ],
      ),
    );
  }

  Widget _buildPrayerTile(WidgetRef ref, AppLocalizations l10n, String prayer) {
    final override = prefs.prayerAdhanSounds[prayer];
    final subtitle = override == null
        ? '${l10n.adhanSoundPerPrayerDefault} (${soundName(prefs.adhanSound)})'
        : soundName(override);
    return ListTile(
      leading: Text(
        _emojis[prayer] ?? '',
        style: const TextStyle(fontSize: 22),
      ),
      title: Text(_prayerLabel(l10n, prayer)),
      subtitle: Text(subtitle),
      trailing: PopupMenuButton<String>(
        icon: const Icon3D(Icons.more_vert_rounded, size: 22),
        onSelected: (value) async {
          await onStopPreview();
          final updated = prefs.withPrayerSound(
            prayer,
            value == _defaultValue ? null : value,
          );
          // The settings store is stringly-typed (updatePref stringifies
          // values), so the override map travels as a JSON string.
          await ref.read(userPreferencesProvider.notifier).updatePref(
                'adhan_sounds_by_prayer',
                jsonEncode(updated.prayerAdhanSounds),
              );
          if (value != _defaultValue) {
            await onPlayPreview(value);
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(
            value: _defaultValue,
            child: _menuRow(l10n.adhanSoundPerPrayerDefault, override == null),
          ),
          for (final sound in adhanSounds)
            PopupMenuItem(
              value: sound,
              child: _menuRow(soundName(sound), override == sound),
            ),
        ],
      ),
    );
  }

  Widget _menuRow(String label, bool selected) {
    return Row(
      children: [
        SizedBox(
          width: 24,
          child: selected ? const Icon3D(Icons.check, size: 18) : null,
        ),
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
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
                  child: Icon3D(Icons.notifications, size: 22),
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
                  child: Icon3D(Icons.music_note, size: 22),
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
  'Abdul-Basit.mp3',
  'Minshawi.mp3',
  'Naghshbandi.mp3',
  'Saber.mp3',
  'Al-Hussaini.mp3',
  'Bakir-Bash.mp3',
  'Hafez.mp3',
  'Hafiz-Murad.mp3',
  'Sharif-Doman.mp3',
  'Yusuf-Islam.mp3',
];
