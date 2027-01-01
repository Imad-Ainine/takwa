import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sound_mode/sound_mode.dart';
import 'package:sound_mode/utils/ringer_mode_statuses.dart';
import 'package:takwa/core/notifications/overlay_background_service.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/app_bar_widget.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/core/widgets/custom_leading_button.dart';
import 'package:takwa/core/widgets/takwa_loading_indicator.dart';
import 'package:takwa/features/settings/providers/user_preferences_provider.dart';
import 'package:takwa/core/supabase/sync_manager.dart';
import '../widgets/settings_widgets.dart';
import 'package:takwa/l10n/app_localizations.dart';
import 'package:takwa/core/widgets/emoji_text.dart';

/// Minutes options offered for "how long to silence the phone after each
/// prayer time starts" — read by OverlayBackgroundService's
/// `_checkAndApplySilentMode` (`silent_duration_mins`).
const _silentDurationOptions = [10, 15, 20, 30, 45, 60];

class SilentModeSettingsScreen extends ConsumerWidget {
  const SilentModeSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final prefsAsync = ref.watch(userPreferencesProvider);
    final isSyncing = ref.watch(isSyncingProvider);
    final syncError = ref.watch(lastSyncErrorProvider);
    final pendingSyncCount = ref.watch(pendingSyncCountProvider).value ?? 0;

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBarWidget(
        leading: const CustomLeadingButton(),
        title: l10n.silentModeSettingsTitle,
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 16),
              child: SyncStatusIndicator(
                isSyncing: isSyncing,
                syncError: syncError,
                pendingCount: pendingSyncCount,
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          const Positioned.fill(
            child: CustomPatternBackground(pattern: BackgroundPattern.adhkar),
          ),
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    prefsAsync.when(
                      loading: () =>
                          const Center(child: TakwaLoadingIndicator(size: 40)),
                      error: (err, _) =>
                          Center(child: EmojiText(l10n.checklistErrorPrefix('$err'))),
                      data: (prefs) => Column(
                        children: [
                          SettingsCard(
                            children: [
                              // Silent Mode Toggle - NOW APPLIES IMMEDIATELY
                              ToggleSetting(
                                icon: '🔇',
                                label: l10n.silentModeEnableLabel,
                                sublabel: l10n.silentModeEnableSublabel,
                                value: prefs.silentModeEnabled,
                                onChanged: (v) async {
                                  // Update preference
                                  await ref
                                      .read(userPreferencesProvider.notifier)
                                      .updatePref('silent_mode_enabled', v);
                                  // Push to background service
                                  OverlayBackgroundService.updateSettings(
                                    silentModeEnabled: v,
                                  );
                                  // Apply sound mode immediately
                                  if (v) {
                                    try {
                                      // Check current mode and only change if needed
                                      final currentMode = await SoundMode.ringerModeStatus;
                                      if (currentMode != RingerModeStatus.silent) {
                                        await SoundMode.setSoundMode(RingerModeStatus.silent);
                                        debugPrint('Silent mode enabled - phone set to silent');
                                      }
                                    } catch (e) {
                                      debugPrint('Failed to set silent mode: $e');
                                      // Don't show error to user - just log it
                                    }
                                  } else {
                                    try {
                                      // Restore to previous mode based on user's other settings
                                      final currentMode = await SoundMode.ringerModeStatus;
                                      if (currentMode == RingerModeStatus.silent) {
                                        // If vibration was enabled, set to vibrate, otherwise normal
                                        if (prefs.silentVibrationEnabled) {
                                          await SoundMode.setSoundMode(RingerModeStatus.vibrate);
                                        } else {
                                          await SoundMode.setSoundMode(RingerModeStatus.normal);
                                        }
                                        debugPrint('Silent mode disabled - phone sound restored');
                                      }
                                    } catch (e) {
                                      debugPrint('Failed to restore sound mode: $e');
                                    }
                                  }
                                },
                              ),
                              const SettingsDivider(),
                              ToggleSetting(
                                icon: '📳',
                                label: l10n.silentModeVibrationLabel,
                                sublabel: l10n.silentModeVibrationSublabel,
                                value: prefs.silentVibrationEnabled,
                                onChanged: (v) async {
                                  await ref
                                      .read(userPreferencesProvider.notifier)
                                      .updatePref('silent_vibration_enabled', v);
                                  // If silent mode is enabled and we're changing vibration,
                                  // update the sound mode
                                  if (prefs.silentModeEnabled) {
                                    try {
                                      final newMode = v ? RingerModeStatus.vibrate : RingerModeStatus.silent;
                                      await SoundMode.setSoundMode(newMode);
                                      debugPrint('Vibration setting changed - mode updated');
                                    } catch (e) {
                                      debugPrint('Failed to update vibration mode: $e');
                                    }
                                  }
                                },
                              ),
                              const SettingsDivider(),
                              SelectSetting(
                                icon: '🔔',
                                label: l10n.silentModeAlertStyleLabel,
                                value: prefs.silentModeAlertStyle,
                                options: {
                                  'none': l10n.silentModeAlertNone,
                                  'vibrate': l10n.silentModeAlertVibrateOnly,
                                  'tone': l10n.silentModeAlertToneOnly,
                                  'toneVibrate': l10n.silentModeAlertToneVibrate,
                                },
                                onChanged: (v) => ref
                                    .read(userPreferencesProvider.notifier)
                                    .updatePref('silent_mode_alert_style', v),
                              ),
                              if (prefs.silentModeEnabled) ...[
                                const SettingsDivider(),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: AppSpacing.sm,
                                  ),
                                  child: _SilentDurationSelector(
                                    value: prefs.silentDurationMins,
                                    onChanged: (v) {
                                      ref
                                          .read(
                                            userPreferencesProvider.notifier,
                                          )
                                          .updatePref(
                                            'silent_duration_mins',
                                            v,
                                          );
                                      OverlayBackgroundService.updateSettings(
                                        silentDurationMins: v,
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SilentDurationSelector extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const _SilentDurationSelector({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EmojiText(
          l10n.silentModeDurationLabel,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        Row(
          children: _silentDurationOptions.map((mins) {
            final isSelected = value == mins;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: EmojiText('$mins ${l10n.commonMinutes}'),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) onChanged(mins);
                },
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
