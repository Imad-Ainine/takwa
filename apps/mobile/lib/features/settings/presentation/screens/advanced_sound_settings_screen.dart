// Advanced Sound Settings Screen
//
// Comprehensive sound settings including quality, DND, accessibility, and more.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:takwa/l10n/app_localizations.dart';
import 'package:takwa/features/settings/data/user_preferences.dart';
import 'package:takwa/features/settings/providers/user_preferences_provider.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/notifications/dnd_integration_service.dart';
import 'package:takwa/core/notifications/scheduled_silence_service.dart';
import 'package:takwa/core/notifications/audio_focus_manager.dart';
import 'package:takwa/core/notifications/custom_sound_service.dart';
import 'package:takwa/core/notifications/sound_queue_service.dart';
import 'package:takwa/core/notifications/accessibility_service.dart';
import 'package:takwa/core/widgets/takwa_loading_indicator.dart';
import 'package:takwa/core/widgets/takwa_error_state.dart';
import 'package:takwa/core/widgets/emoji_text.dart';

/// Advanced sound settings screen with all sound-related options.
class AdvancedSoundSettingsScreen extends ConsumerStatefulWidget {
  const AdvancedSoundSettingsScreen({super.key});

  @override
  ConsumerState<AdvancedSoundSettingsScreen> createState() =>
      _AdvancedSoundSettingsScreenState();
}

class _AdvancedSoundSettingsScreenState
    extends ConsumerState<AdvancedSoundSettingsScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final prefsAsync = ref.watch(userPreferencesProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        title: EmojiText(l10n.advancedSoundSettingsTitle),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              // Reload settings
              ref.invalidate(userPreferencesProvider);
            },
            tooltip: 'Reload settings',
          ),
        ],
      ),
      body: prefsAsync.when(
        loading: () => const TakwaLoadingIndicator(),
        error: (e, _) => TakwaErrorState(
          message: l10n.settingsError,
          onRetry: () => ref.invalidate(userPreferencesProvider),
        ),
        data: (prefs) => _buildSettings(context, prefs, l10n),
      ),
    );
  }

  Widget _buildSettings(
    BuildContext context,
    UserPreferences prefs,
    AppLocalizations l10n,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Sound Quality Section
        _SettingsSection(
          title: l10n.soundQualityTitle,
          children: [
            _SoundQualityCard(
              currentSound: prefs.adhanSound,
              onSoundSelected: (sound) {
                ref.read(userPreferencesProvider.notifier).updatePref(
                      'adhan_sound',
                      sound,
                    );
              },
            ),
            _VolumeControl(
              value: prefs.adhanVolumeLevel,
              onChanged: (value) {
                ref.read(userPreferencesProvider.notifier).updatePref(
                      'adhan_volume_level',
                      value,
                    );
              },
            ),
            _AudioFocusSetting(
              value: prefs.adhanMode == 'sound',
              onChanged: (value) {
                if (value) {
                  // No player is attached in settings; requesting focus is
                  // a no-op until a player exists (see AudioFocusManager).
                  unawaited(AudioFocusManager.requestAudioFocus());
                }
              },
            ),
          ],
        ),
        const Divider(height: 32),

        // DND Integration Section
        _SettingsSection(
          title: l10n.dndIntegrationTitle,
          children: [
            _SwitchSettingTile(
              icon: '🚫',
              title: l10n.dndIntegrationEnableLabel,
              subtitle: l10n.dndIntegrationDescription,
              value: DndIntegrationService.enabled,
              onChanged: (value) {
                DndIntegrationService.setEnabled(value);
              },
            ),
            if (DndIntegrationService.enabled) ...[
              _SwitchSettingTile(
                icon: '🔔',
                title: l10n.dndBypassNotificationsLabel,
                subtitle: l10n.dndBypassNotificationsDescription,
                value: DndIntegrationService.bypassDnd,
                onChanged: (value) {
                  DndIntegrationService.setBypassDnd(value);
                },
              ),
              _SwitchSettingTile(
                icon: '🎵',
                title: l10n.dndBypassAdhanLabel,
                subtitle: l10n.dndBypassAdhanDescription,
                value: DndIntegrationService.bypassDndForAdhan,
                onChanged: (value) {
                  DndIntegrationService.setBypassDndForAdhan(value);
                },
              ),
              _DropdownSettingTile(
                title: l10n.dndModeLabel,
                subtitle: l10n.dndModeDescription,
                value: DndIntegrationService.dndMode.index,
                options: const [
                  ('Auto', 0),
                  ('Allow All', 1),
                  ('Allow Priority', 2),
                  ('Allow None', 3),
                ],
                onChanged: (index) {
                  DndIntegrationService.setDndMode(
                    DndMode.values[index],
                  );
                },
              ),
            ],
          ],
        ),
        const Divider(height: 32),

        // Scheduled Silence Section
        _SettingsSection(
          title: l10n.scheduledSilenceTitle,
          children: [
            _SwitchSettingTile(
              icon: '🔕',
              title: l10n.scheduledSilenceEnableLabel,
              subtitle: l10n.scheduledSilenceDescription,
              value: ScheduledSilenceService.enabled,
              onChanged: (value) {
                ScheduledSilenceService.setEnabled(value);
              },
            ),
            if (ScheduledSilenceService.enabled) ...[
              _SwitchSettingTile(
                icon: '📳',
                title: l10n.scheduledSilenceVibrateLabel,
                subtitle: l10n.scheduledSilenceVibrateDescription,
                value: ScheduledSilenceService.useVibrate,
                onChanged: (value) {
                  ScheduledSilenceService.setUseVibrate(value);
                },
              ),
              _DurationSettingTile(
                title: l10n.scheduledSilenceDurationLabel,
                subtitle: l10n.scheduledSilenceDurationDescription,
                value: ScheduledSilenceService.silentDurationMinutes,
                onChanged: (value) {
                  ScheduledSilenceService.setSilentDuration(value);
                },
              ),
            ],
          ],
        ),
        const Divider(height: 32),

        // Custom Sounds Section
        _SettingsSection(
          title: l10n.customSoundsTitle,
          children: [
            _SwitchSettingTile(
              icon: '📁',
              title: l10n.customSoundsEnableLabel,
              subtitle: l10n.customSoundsDescription,
              value: CustomSoundService.customSounds.isNotEmpty,
              onChanged: (value) {
                if (value) {
                  CustomSoundService.initialize();
                }
              },
            ),
            if (CustomSoundService.customSounds.isNotEmpty) ...[
              _CustomSoundsList(
                sounds: CustomSoundService.getCustomSounds(),
                onDelete: (id) {
                  CustomSoundService.deleteCustomSound(id);
                },
              ),
              _ButtonSettingTile(
                icon: '➕',
                title: l10n.customSoundsAddLabel,
                subtitle: l10n.customSoundsAddDescription,
                onTap: () {
                  // Would open file picker
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: EmojiText(l10n.customSoundsAddComingSoon),
                    ),
                  );
                },
              ),
            ] else ...[
              _InfoTile(
                icon: 'ℹ️',
                title: l10n.customSoundsInfoTitle,
                subtitle: l10n.customSoundsInfoSubtitle,
              ),
              _ButtonSettingTile(
                icon: '➕',
                title: l10n.customSoundsAddLabel,
                subtitle: l10n.customSoundsAddDescription,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: EmojiText(l10n.customSoundsAddComingSoon),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
        const Divider(height: 32),

        // Sound Queue Section
        _SettingsSection(
          title: l10n.soundQueueTitle,
          children: [
            _SwitchSettingTile(
              icon: '📋',
              title: l10n.soundQueueEnableLabel,
              subtitle: l10n.soundQueueDescription,
              value: SoundQueueService.enabled,
              onChanged: (value) {
                SoundQueueService.setEnabled(value);
              },
            ),
            if (SoundQueueService.enabled) ...[
              _SoundQueueList(
                queue: SoundQueueService.queue,
                onClear: () {
                  SoundQueueService.clearQueue();
                },
              ),
              _EventSoundsConfig(
                events: SoundQueueService.eventSounds,
                onSoundChanged: (eventId, soundAsset) {
                  SoundQueueService.setEventSound(
                    eventId: eventId,
                    soundAsset: soundAsset,
                  );
                },
              ),
            ],
          ],
        ),
        const Divider(height: 32),

        // Accessibility Section
        _SettingsSection(
          title: l10n.accessibilityTitle,
          children: [
            _SwitchSettingTile(
              icon: '♿',
              title: l10n.accessibilityEnableLabel,
              subtitle: l10n.accessibilityDescription,
              value: AccessibilityService.isEnabled,
              onChanged: (value) {
                AccessibilityService.setEnabled(value);
              },
            ),
            if (AccessibilityService.isEnabled) ...[
              _DropdownSettingTile(
                title: l10n.visualNotificationModeLabel,
                subtitle: l10n.visualNotificationModeDescription,
                value: AccessibilityService.visualMode.index,
                options: const [
                  ('None', 0),
                  ('Screen Flash', 1),
                  ('Border Glow', 2),
                  ('Combined', 3),
                ],
                onChanged: (index) {
                  AccessibilityService.setVisualMode(
                    VisualNotificationMode.values[index],
                  );
                },
              ),
              _DropdownSettingTile(
                title: l10n.vibrationPatternLabel,
                subtitle: l10n.vibrationPatternDescription,
                value: AccessibilityService.vibrationPattern.index,
                options: const [
                  ('Standard', 0),
                  ('Long', 1),
                  ('Short', 2),
                  ('Repeated', 3),
                  ('Morse Code', 4),
                ],
                onChanged: (index) {
                  AccessibilityService.setVibrationPattern(
                    VibrationPattern.values[index],
                  );
                },
              ),
              _DropdownSettingTile(
                title: l10n.hapticIntensityLabel,
                subtitle: l10n.hapticIntensityDescription,
                value: AccessibilityService.hapticIntensity.index,
                options: const [
                  ('Light', 0),
                  ('Medium', 1),
                  ('Heavy', 2),
                  ('Selection', 3),
                ],
                onChanged: (index) {
                  AccessibilityService.setHapticIntensity(
                    HapticIntensity.values[index],
                  );
                },
              ),
              _SwitchSettingTile(
                icon: '🔤',
                title: l10n.showCaptionsLabel,
                subtitle: l10n.showCaptionsDescription,
                value: AccessibilityService.showCaptions,
                onChanged: (value) {
                  AccessibilityService.setShowCaptions(value);
                },
              ),
              _SwitchSettingTile(
                icon: '💡',
                title: l10n.ledFlashLabel,
                subtitle: l10n.ledFlashDescription,
                value: AccessibilityService.useLedFlash,
                onChanged: (value) {
                  AccessibilityService.setUseLedFlash(value);
                },
              ),
            ],
          ],
        ),
      ],
    );
  }
}

// Widget implementations
class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SettingsSection({required this.title, required this.children});
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: EmojiText(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.secondary,
                ),
          ),
        ),
        ...children,
      ],
    );
  }
}

class _SoundQualityCard extends StatelessWidget {
  final String currentSound;
  final ValueChanged<String> onSoundSelected;
  const _SoundQualityCard({
    required this.currentSound,
    required this.onSoundSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EmojiText(l10n.soundQualityTitle, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            EmojiText(l10n.soundQualityDescription, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            // Sound preview
            _SoundPreview(
              currentSound: currentSound,
              onPlay: () {
                // Play preview
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SoundPreview extends StatelessWidget {
  final String currentSound;
  final VoidCallback onPlay;
  const _SoundPreview({
    required this.currentSound,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.play_arrow),
          onPressed: onPlay,
          tooltip: 'Play preview',
        ),
        const SizedBox(width: 8),
        EmojiText(currentSound.replaceAll('.mp3', ''), style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.stop),
          onPressed: () {
            // Stop preview
          },
          tooltip: 'Stop preview',
        ),
      ],
    );
  }
}

class _VolumeControl extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;
  const _VolumeControl({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.volume_up),
                const SizedBox(width: 8),
                Expanded(
                  child: EmojiText(l10n.adhanVolumeLabel, style: Theme.of(context).textTheme.titleMedium),
                ),
                EmojiText('${value.toStringAsFixed(0)}%', style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
            Slider(
              value: value,
              min: 0,
              max: 1,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}

class _AudioFocusSetting extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const _AudioFocusSetting({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: SwitchListTile(
        title: EmojiText(l10n.audioFocusLabel),
        subtitle: EmojiText(l10n.audioFocusDescription),
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}

class _SwitchSettingTile extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _SwitchSettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      secondary: EmojiText(icon, style: const TextStyle(fontSize: 24)),
      title: EmojiText(title),
      subtitle: EmojiText(subtitle, style: Theme.of(context).textTheme.bodySmall),
      value: value,
      onChanged: onChanged,
    );
  }
}

class _DropdownSettingTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final int value;
  final List<(String, int)> options;
  final ValueChanged<int> onChanged;
  const _DropdownSettingTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: EmojiText(title),
      subtitle: EmojiText(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: DropdownButton<int>(
        value: value,
        items: options.map((opt) => DropdownMenuItem(
          value: opt.$2,
          child: EmojiText(opt.$1),
        )).toList(),
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }
}

class _DurationSettingTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final int value;
  final ValueChanged<int> onChanged;
  const _DurationSettingTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      title: EmojiText(title),
      subtitle: EmojiText(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove),
            onPressed: value > 5 ? () => onChanged(value - 5) : null,
          ),
          EmojiText('$value ${l10n.commonMinutes}'),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: value < 60 ? () => onChanged(value + 5) : null,
          ),
        ],
      ),
    );
  }
}

class _ButtonSettingTile extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _ButtonSettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: EmojiText(icon, style: const TextStyle(fontSize: 24)),
      title: EmojiText(title),
      subtitle: EmojiText(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: EmojiText(icon, style: const TextStyle(fontSize: 24)),
      title: EmojiText(title),
      subtitle: EmojiText(subtitle, style: Theme.of(context).textTheme.bodySmall),
      dense: true,
    );
  }
}

class _CustomSoundsList extends StatelessWidget {
  final List<CustomSound> sounds;
  final ValueChanged<String> onDelete;
  const _CustomSoundsList({
    required this.sounds,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: sounds.map((sound) {
        return ListTile(
          title: EmojiText(sound.name),
          subtitle: EmojiText(sound.filePath.split('/').last),
          trailing: IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => onDelete(sound.id),
          ),
        );
      }).toList(),
    );
  }
}

class _SoundQueueList extends StatelessWidget {
  final List<SoundQueueItem> queue;
  final VoidCallback onClear;
  const _SoundQueueList({
    required this.queue,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    if (queue.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: EmojiText('Sound queue is empty')),
      );
    }

    return Column(
      children: [
        ...queue.map((item) => ListTile(
          title: EmojiText(item.config.name),
          subtitle: EmojiText(item.config.soundAsset),
          trailing: EmojiText(
            '${item.addedAt.hour.toString().padLeft(2, '0')}:'
            '${item.addedAt.minute.toString().padLeft(2, '0')}',
          ),
        )),
        ListTile(
          title: const EmojiText('Clear Queue'),
          trailing: TextButton(
            onPressed: onClear,
            child: const EmojiText('Clear'),
          ),
        ),
      ],
    );
  }
}

class _EventSoundsConfig extends StatelessWidget {
  final Map<String, SoundConfig> events;
  final void Function(String eventId, String soundAsset) onSoundChanged;
  const _EventSoundsConfig({
    required this.events,
    required this.onSoundChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: events.entries.map((entry) {
        return ListTile(
          title: EmojiText(entry.value.name),
          subtitle: EmojiText(entry.value.soundAsset),
          trailing: const Icon(Icons.music_note),
          onTap: () {
            // Would open sound picker
          },
        );
      }).toList(),
    );
  }
}
