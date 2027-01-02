import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:takwa/core/notifications/notifications_service.dart';
import 'package:takwa/core/notifications/overlay_background_service.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/app_bar_widget.dart';
import 'package:takwa/core/widgets/custom_leading_button.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/core/widgets/islamic_glyph.dart';
import 'package:takwa/core/widgets/takwa_loading_indicator.dart';
import 'package:takwa/core/widgets/takwa_tappable.dart';
import 'package:takwa/features/settings/providers/user_preferences_provider.dart';
import 'package:takwa/core/supabase/sync_manager.dart';
import 'package:takwa/core/providers/database_providers.dart';
import '../widgets/settings_widgets.dart';
import '../widgets/location_picker_sheet.dart';
import 'silent_mode_settings_screen.dart';
import 'adhan_sound_settings_screen.dart';
import 'advanced_sound_settings_screen.dart';
import '../widgets/prayer_selection_sheet.dart';
import 'package:takwa/l10n/app_localizations.dart';
import 'package:takwa/core/widgets/emoji_text.dart';

Map<String, String> adhanOptions(AppLocalizations l10n) => {
  'Adhan-Makkah.mp3': l10n.adhanSoundMakkah,
  'Adhan-Madinah.mp3': l10n.adhanSoundMadinah,
  'Adhan-Alaqsa.mp3': l10n.adhanSoundAlaqsa,
  'Adhan-Egypt.mp3': l10n.adhanSoundEgypt,
  'Abdul-Basit.mp3': l10n.adhanSoundAbdulBasit,
  'Minshawi.mp3': l10n.adhanSoundMinshawi,
  'Naghshbandi.mp3': l10n.adhanSoundNaghshbandi,
  'Saber.mp3': l10n.adhanSoundSaber,
  'Al-Hussaini.mp3': l10n.adhanSoundAlHussaini,
  'Bakir-Bash.mp3': l10n.adhanSoundBakirBash,
  'Hafez.mp3': l10n.adhanSoundHafez,
  'Hafiz-Murad.mp3': l10n.adhanSoundHafizMurad,
  'Sharif-Doman.mp3': l10n.adhanSoundSharifDoman,
  'Yusuf-Islam.mp3': l10n.adhanSoundYusufIslam,
};

final adhanPreviewPlayerProvider = Provider.autoDispose((ref) {
  final player = AudioPlayer();
  ref.onDispose(() => player.dispose());
  return player;
});

final currentlyPlayingAdhanProvider = StateProvider<String?>((ref) => null);

/// Whether the OS notification + exact-alarm permissions are currently
/// granted. `NotificationsManager.scheduleAll()` silently returns doing
/// nothing at all if either is missing (`if (!await NotificationsService.
/// checkPermissions()) return;`) — no prayer-time notification, no
/// full-screen-intent Adhan-screen launch, and nothing in the UI ever
/// said so. Both were previously only ever requested once, during
/// onboarding. Re-read via `ref.invalidate(notificationPermissionsGranted
/// Provider)` after a permission request completes. See
/// docs/specs/adhan-overlay-auto-open.md R6.
final notificationPermissionsGrantedProvider = FutureProvider<bool>((ref) {
  return NotificationsService.checkPermissions();
});

/// Whether Android's battery optimizer is currently exempting the app.
/// Exact alarms do fire during Doze (`exactAllowWhileIdle`), but a
/// restricted app can still have the high-priority adhan notification —
/// and therefore the full-screen-intent launch — deferred while the phone
/// is asleep. Re-read via
/// `ref.invalidate(batteryOptimizationExemptProvider)` after the user
/// returns from the system prompt.
final batteryOptimizationExemptProvider = FutureProvider<bool>((ref) {
  return NotificationsService.isBatteryOptimizationExempt();
});

/// Whether the app may start its own activity from the background service,
/// which is what brings up the Adhan screen after the process has been
/// swiped away (`OverlayBackgroundService._launchForAdhan`). Android refuses
/// background activity starts unless "display over other apps" is granted,
/// and Android 14+ separately revokes the full-screen-intent fallback from
/// apps it does not classify as an alarm — so without this the Adhan screen
/// shows only while Takwa is already open.
final overlayLaunchGrantedProvider = FutureProvider<bool>((ref) {
  if (defaultTargetPlatform != TargetPlatform.android) {
    return Future.value(true);
  }
  return FlutterForegroundTask.canDrawOverlays;
});

/// Whether the OS still honours `fullScreenIntent` on this app. Android 14+
/// withdraws it silently, and it is the only route that opens the Adhan
/// screen when the process was killed rather than swiped away — the case the
/// background service cannot serve. Read passively (no system page opens);
/// re-read via `ref.invalidate(fullScreenIntentGrantedProvider)` after the
/// user returns from `ensureFullScreenIntentPermission()`.
final fullScreenIntentGrantedProvider = FutureProvider<bool>((ref) {
  return NotificationsService.canUseFullScreenIntent();
});

/// Whether Takwa will come back by itself after the phone reboots. Both halves
/// are read from the device rather than from the app's own settings: the armed
/// flag is native's (`TakwaBootReceiver.kt`), and "running" is the actual
/// foreground service — so this row reports what would happen after a reboot,
/// not what the toggles are set to. Re-read via
/// `ref.invalidate(bootAutostartProvider)`.
final bootAutostartProvider = FutureProvider<BootAutostartStatus>((ref) {
  return OverlayBackgroundService.autostartStatus();
});

class AdhanNotificationSettingsScreen extends ConsumerWidget {
  const AdhanNotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsAsync = ref.watch(userPreferencesProvider);
    final isSyncing = ref.watch(isSyncingProvider);
    final syncError = ref.watch(lastSyncErrorProvider);
    final pendingSyncCount = ref.watch(pendingSyncCountProvider).value ?? 0;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: context.colors.background,
      // AppBarWidget instead of a one-off SliverAppBar — consistent with
      // the rest of the app's app bars (audit item 29).
      appBar: AppBarWidget(
        leading: const CustomLeadingButton(),
        title: l10n.settingsAdhanNotificationsLabel,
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
                      error: (err, _) => Center(
                        child: EmojiText(l10n.checklistErrorPrefix(err.toString())),
                      ),
                      data: (prefs) {
                        final permissionGranted = ref
                            .watch(notificationPermissionsGrantedProvider)
                            .valueOrNull;
                        final needsPermission = permissionGranted == false;
                        final autostartSublabel = switch (ref
                            .watch(bootAutostartProvider)
                            .valueOrNull) {
                          null => l10n.bootAutostartStatusChecking,
                          final s when s.armed && s.serviceRunning =>
                            l10n.bootAutostartStatusActive,
                          final s when s.armed =>
                            l10n.bootAutostartStatusArmedIdle,
                          _ => l10n.bootAutostartStatusOff,
                        };

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (needsPermission) ...[
                              _PermissionWarning(
                                title: l10n.notifPermissionWarningTitle,
                                body: l10n.notifPermissionWarningBody,
                                onGrant: () async {
                                  await NotificationsService.requestPermissions();
                                  ref.invalidate(
                                    notificationPermissionsGrantedProvider,
                                  );
                                  ref.invalidate(
                                    batteryOptimizationExemptProvider,
                                  );
                                },
                              ),
                              const SizedBox(height: AppSpacing.xl),
                            ],
                            SectionHeader(
                              icon: '🕌',
                              title: l10n.adhanSettingsAccountSectionTitle,
                            ),
                            SettingsCard(
                              children: [
                                SelectSetting(
                                  icon: '⚖️',
                                  label: l10n.adhanMadhabLabel,
                                  value: prefs.madhab,
                                  options: {
                                    'shafi': l10n.madhabShafi,
                                    'hanafi': l10n.madhabHanafi,
                                  },
                                  onChanged: (v) => ref
                                      .read(userPreferencesProvider.notifier)
                                      .updatePref('madhab', v),
                                ),
                                const SettingsDivider(),
                                SelectSetting(
                                  icon: '🌍',
                                  label: l10n.adhanCalcMethodLabel,
                                  value: prefs.calcMethod,
                                  options: {
                                    'Algeria': l10n.calcMethodAlgeria,
                                    'MWL': l10n.calcMethodMWL,
                                    'Egypt': l10n.calcMethodEgypt,
                                    'Karachi': l10n.calcMethodKarachi,
                                    'UmmAlQura': l10n.calcMethodUmmAlQura,
                                    'ISNA': l10n.calcMethodISNA,
                                  },
                                  onChanged: (v) => ref
                                      .read(userPreferencesProvider.notifier)
                                      .updatePref('calc_method', v),
                                ),
                                const SettingsDivider(),
                                Builder(
                                  builder: (context) {
                                    // `cityName` isn't part of UserPreferences —
                                    // it's written directly via SettingsDao by
                                    // LocationPrayerManager/the background
                                    // isolate — so it's watched separately here,
                                    // same pattern prayer_screen.dart uses.
                                    final cityName = ref
                                        .watch(
                                          settingStreamProvider('cityName'),
                                        )
                                        .value;
                                    return ActionSetting(
                                      icon: '📍',
                                      label: l10n.adhanLocationLabel,
                                      sublabel:
                                          (cityName != null &&
                                              cityName.isNotEmpty)
                                          ? cityName
                                          : l10n.adhanLocationSublabel,
                                      onTap: () =>
                                          LocationPickerSheet.show(context),
                                    );
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            // Manual per-prayer minute offsets + high-latitude
                            // rule — these were previously stored/consumed
                            // (packages/takwa_core's adhan.CalculationParameters
                            // .adjustments, via notifications_service.dart and
                            // location_prayer_update.dart) but had NO settings
                            // UI anywhere, so a user could never actually set
                            // them. See docs/specs/settings-notifications-
                            // improvements.md R5.
                            SectionHeader(
                              icon: '🧭',
                              title: l10n.settingsAdjustmentsSectionTitle,
                            ),
                            SettingsCard(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    14,
                                    10,
                                    14,
                                    4,
                                  ),
                                  child: EmojiText(
                                    l10n.settingsAdjustmentsSectionSublabel,
                                    style: context.typography.caption.copyWith(
                                      fontSize: 12,
                                      color: context.colors.textSecondary,
                                    ),
                                  ),
                                ),
                                const SettingsDivider(),
                                _PrayerOffsetRow(
                                  icon: '🌅',
                                  label: l10n.prayerFajr,
                                  value: prefs.fajrOffset,
                                  onChanged: (v) => ref
                                      .read(userPreferencesProvider.notifier)
                                      .updatePref('fajr_offset', v),
                                ),
                                const SettingsDivider(),
                                _PrayerOffsetRow(
                                  icon: '🌄',
                                  label: l10n.prayerSunrise,
                                  value: prefs.sunriseOffset,
                                  onChanged: (v) => ref
                                      .read(userPreferencesProvider.notifier)
                                      .updatePref('sunrise_offset', v),
                                ),
                                const SettingsDivider(),
                                _PrayerOffsetRow(
                                  icon: '☀️',
                                  label: l10n.prayerDhuhr,
                                  value: prefs.dhuhrOffset,
                                  onChanged: (v) => ref
                                      .read(userPreferencesProvider.notifier)
                                      .updatePref('dhuhr_offset', v),
                                ),
                                const SettingsDivider(),
                                _PrayerOffsetRow(
                                  icon: '🌤',
                                  label: l10n.prayerAsr,
                                  value: prefs.asrOffset,
                                  onChanged: (v) => ref
                                      .read(userPreferencesProvider.notifier)
                                      .updatePref('asr_offset', v),
                                ),
                                const SettingsDivider(),
                                _PrayerOffsetRow(
                                  icon: '🌆',
                                  label: l10n.prayerMaghrib,
                                  value: prefs.maghribOffset,
                                  onChanged: (v) => ref
                                      .read(userPreferencesProvider.notifier)
                                      .updatePref('maghrib_offset', v),
                                ),
                                const SettingsDivider(),
                                _PrayerOffsetRow(
                                  icon: '🌃',
                                  label: l10n.prayerIsha,
                                  value: prefs.ishaOffset,
                                  onChanged: (v) => ref
                                      .read(userPreferencesProvider.notifier)
                                      .updatePref('isha_offset', v),
                                ),
                                const SettingsDivider(),
                                SelectSetting(
                                  icon: '🌐',
                                  label: l10n.highLatitudeRuleLabel,
                                  value: prefs.highLatitudeRule,
                                  options: {
                                    'middle_of_the_night':
                                        l10n.highLatitudeRuleMiddleOfNight,
                                    'seventh_of_the_night':
                                        l10n.highLatitudeRuleSeventhOfNight,
                                    'twilight_angle':
                                        l10n.highLatitudeRuleTwilightAngle,
                                  },
                                  onChanged: (v) => ref
                                      .read(userPreferencesProvider.notifier)
                                      .updatePref('high_latitude_rule', v),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            SectionHeader(
                              icon: '🔊',
                              title: l10n.adhanSoundSectionTitle,
                            ),
                            SettingsCard(
                              children: [
                                SelectSetting(
                                  icon: '🎵',
                                  label: l10n.adhanSoundSectionTitle,
                                  value: prefs.adhanSound,
                                  options: adhanOptions(l10n),
                                  itemTrailingBuilder: (ctx, key, isSelected) =>
                                      AdhanSoundPreviewButton(soundPath: key),
                                  onChanged: (v) => ref
                                      .read(userPreferencesProvider.notifier)
                                      .updatePref('adhan_sound', v),
                                ),
                                const SettingsDivider(),
                                SelectSetting(
                                  icon: '🔈',
                                  label: l10n.adhanModeLabel,
                                  value: prefs.adhanMode,
                                  options: {
                                    'sound': l10n.adhanModeSound,
                                    'vibrate': l10n.adhanModeVibrate,
                                    'silent': l10n.adhanModeSilent,
                                  },
                                  onChanged: (v) {
                                    ref
                                        .read(userPreferencesProvider.notifier)
                                        .updatePref('adhan_mode', v);
                                    // Push the new mode to the background
                                    // foreground-task isolate right away — it
                                    // only reads SharedPreferences on its own
                                    // start, so without this the adhan-time
                                    // sound decision there would keep using
                                    // the old mode until the app/service next
                                    // restarts. See
                                    // docs/specs/settings-notifications-
                                    // improvements.md R6.
                                    OverlayBackgroundService.updateSettings(
                                      adhanMode: v,
                                    );
                                  },
                                ),
                                const SettingsDivider(),
                                SliderSetting(
                                  icon: '🔊',
                                  label: l10n.adhanVolumeLabel,
                                  value: prefs.adhanVolumeLevel,
                                  valueLabelBuilder: (v) =>
                                      '${(v * 100).round()}%',
                                  onChanged: (v) {
                                    ref
                                        .read(userPreferencesProvider.notifier)
                                        .updatePref('adhan_volume_level', v);
                                    // Same reasoning as adhanMode above: push
                                    // the new volume to the background
                                    // isolate right away instead of leaving
                                    // it stuck at whatever it was on last
                                    // service start (R6).
                                    OverlayBackgroundService.updateSettings(
                                      adhanVolumeLevel: v,
                                    );
                                  },
                                ),
                                const SettingsDivider(),
                                ToggleSetting(
                                  icon: '📳',
                                  label: l10n.adhanVibrateTypeLabel,
                                  sublabel: l10n.adhanVibrateTypeSublabel,
                                  value: prefs.vibrateWithAdhan,
                                  onChanged: (v) => ref
                                      .read(userPreferencesProvider.notifier)
                                      .updatePref('vibrate_with_adhan', v),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            SectionHeader(
                              icon: '⚙️',
                              title: l10n.adhanAdvancedSectionTitle,
                            ),
                            SettingsCard(
                              children: [
                                ToggleSetting(
                                  icon: '🔇',
                                  label: l10n.adhanAutoSilentLabel,
                                  sublabel: l10n.adhanAutoSilentSublabel,
                                  value: prefs.autoSilentAfterAdhan,
                                  onChanged: (v) => ref
                                      .read(userPreferencesProvider.notifier)
                                      .updatePref('auto_silent_after_adhan', v),
                                ),
                                const SettingsDivider(),
                                ActionSetting(
                                  icon: '⚙️',
                                  label: l10n.adhanSilentModeSettingsLabel,
                                  sublabel:
                                      l10n.adhanSilentModeSettingsSublabel,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const SilentModeSettingsScreen(),
                                    ),
                                  ),
                                ),
                                const SettingsDivider(),
                                ActionSetting(
                                  icon: '🔊',
                                  label: l10n.adhanSoundSectionTitle,
                                  sublabel: l10n.adhanSoundSettingsSubtitle,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const AdhanSoundSettingsScreen(),
                                    ),
                                  ),
                                ),
                                const SettingsDivider(),
                                ActionSetting(
                                  icon: '🎚️',
                                  label: l10n.advancedSoundSettingsTitle,
                                  sublabel:
                                      l10n.advancedSoundSettingsSubtitle,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const AdvancedSoundSettingsScreen(),
                                    ),
                                  ),
                                ),
                                const SettingsDivider(),
                                ActionSetting(
                                  icon: '🕌',
                                  label: l10n.adhanEnableInSilentLabel,
                                  sublabel: l10n.adhanEnableInSilentSublabel,
                                  onTap: () => PrayerSelectionSheet.show(
                                    context: context,
                                    title: l10n.adhanEnableInSilentLabel,
                                    selectedPrayers: prefs.silentAdhanPrayers
                                        .split(','),
                                    onChanged: (prayers) => ref
                                        .read(userPreferencesProvider.notifier)
                                        .updatePref(
                                          'silent_adhan_prayers',
                                          prayers.join(','),
                                        ),
                                  ),
                                ),
                                const SettingsDivider(),
                                ActionSetting(
                                  icon: '📢',
                                  label: l10n.adhanEnableNotifInSilentLabel,
                                  sublabel:
                                      l10n.adhanEnableNotifInSilentSublabel,
                                  onTap: () => PrayerSelectionSheet.show(
                                    context: context,
                                    title: l10n.adhanNotifSilentSheetTitle,
                                    selectedPrayers: prefs.silentNotifPrayers
                                        .split(','),
                                    includeSunrise: true,
                                    onChanged: (prayers) => ref
                                        .read(userPreferencesProvider.notifier)
                                        .updatePref(
                                          'silent_notif_prayers',
                                          prayers.join(','),
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            SectionHeader(
                              icon: '📱',
                              title: l10n.adhanSystemNotifSectionTitle,
                            ),
                            SettingsCard(
                              children: [
                                CheckboxSetting(
                                  label: l10n.adhanScreenEnabledLabel,
                                  sublabel: l10n.adhanScreenEnabledSublabel,
                                  value: prefs.adhanScreenEnabled,
                                  onChanged: (v) {
                                    ref
                                        .read(userPreferencesProvider.notifier)
                                        .updatePref('adhan_screen_enabled', v);
                                    OverlayBackgroundService.updateSettings(
                                      adhanScreenEnabled: v,
                                    );
                                  },
                                ),
                                const SettingsDivider(),
                                CheckboxSetting(
                                  label: l10n.adhanWakeScreenLabel,
                                  sublabel: l10n.adhanWakeScreenSublabel,
                                  value: prefs.wakeScreenEnabled,
                                  onChanged: (v) => ref
                                      .read(userPreferencesProvider.notifier)
                                      .updatePref('wake_screen_enabled', v),
                                ),
                                const SettingsDivider(),
                                CheckboxSetting(
                                  label: l10n.adhanFlipToSilenceLabel,
                                  sublabel: l10n.adhanFlipToSilenceSublabel,
                                  value: prefs.flipToSilenceEnabled,
                                  onChanged: (v) {
                                    ref
                                        .read(userPreferencesProvider.notifier)
                                        .updatePref(
                                          'flip_to_silence_enabled',
                                          v,
                                        );
                                    // `updateSettings()` already had a
                                    // `flipToSilenceEnabled` parameter — this
                                    // toggle just never called it, so the
                                    // background isolate kept using whatever
                                    // value it loaded on its last start (R6).
                                    OverlayBackgroundService.updateSettings(
                                      flipToSilenceEnabled: v,
                                    );
                                  },
                                ),
                                const SettingsDivider(),
                                CheckboxSetting(
                                  label: l10n.adhanAlarmNotifLabel,
                                  sublabel: l10n.adhanAlarmNotifSublabel,
                                  value: prefs.adhanAlarmEnabled,
                                  onChanged: (v) => ref
                                      .read(userPreferencesProvider.notifier)
                                      .updatePref('adhan_alarm_enabled', v),
                                ),
                                const SettingsDivider(),
                                CheckboxSetting(
                                  label: l10n.adhanOngoingNotifLabel,
                                  sublabel: l10n.adhanOngoingNotifSublabel,
                                  value: prefs.ongoingNotifEnabled,
                                  onChanged: (v) async {
                                    await ref
                                        .read(userPreferencesProvider.notifier)
                                        .updatePref('ongoing_notif_enabled', v);
                                    // The row below reports native's boot
                                    // flag, and the background service's own
                                    // start gate is this pref, so changing it
                                    // has to re-mirror it at once instead of
                                    // waiting for the next app launch.
                                    await OverlayBackgroundService.syncBootAutostart();
                                    ref.invalidate(bootAutostartProvider);
                                  },
                                ),
                                if (defaultTargetPlatform ==
                                    TargetPlatform.android) ...[
                                  const SettingsDivider(),
                                  ActionSetting(
                                    icon: '🔁',
                                    label: l10n.bootAutostartLabel,
                                    sublabel: autostartSublabel,
                                    onTap: () async {
                                      await OverlayBackgroundService.syncBootAutostart();
                                      await OverlayBackgroundService.start();
                                      ref.invalidate(bootAutostartProvider);
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: EmojiText(
                                            l10n.bootAutostartRearmedToast,
                                          ),
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                                // Android 14+ can revoke the adhan's
                                // full-screen intent without any in-app
                                // signal, and the battery optimizer can hold
                                // it back on a sleeping phone — the two
                                // remaining links between "the notification
                                // fired" and "the Adhan screen is on screen".
                                // Both live here, at the end of the system
                                // notifications card.
                                if (defaultTargetPlatform ==
                                    TargetPlatform.android) ...[
                                  const SettingsDivider(),
                                  ActionSetting(
                                    icon: '🪟',
                                    label: l10n.adhanFullScreenIntentLabel,
                                    sublabel:
                                        l10n.adhanFullScreenIntentSublabel,
                                    onTap: () async {
                                      final granted =
                                          await NotificationsService.ensureFullScreenIntentPermission();
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: EmojiText(
                                            granted
                                                ? l10n.adhanFullScreenIntentGranted
                                                : l10n.adhanFullScreenIntentDenied,
                                          ),
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                                if (defaultTargetPlatform ==
                                        TargetPlatform.android &&
                                    prefs.adhanScreenEnabled &&
                                    ref
                                            .watch(
                                              fullScreenIntentGrantedProvider,
                                            )
                                            .valueOrNull ==
                                        false) ...[
                                  const SettingsDivider(),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: AppSpacing.sm,
                                    ),
                                    child: _PermissionWarning(
                                      title: l10n
                                          .adhanFullScreenIntentWarningTitle,
                                      body:
                                          l10n.adhanFullScreenIntentWarningBody,
                                      onGrant: () async {
                                        await NotificationsService.ensureFullScreenIntentPermission();
                                        ref.invalidate(
                                          fullScreenIntentGrantedProvider,
                                        );
                                      },
                                    ),
                                  ),
                                ],
                                if (defaultTargetPlatform ==
                                        TargetPlatform.android &&
                                    ref
                                            .watch(
                                              batteryOptimizationExemptProvider,
                                            )
                                            .valueOrNull ==
                                        false) ...[
                                  const SettingsDivider(),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: AppSpacing.sm,
                                    ),
                                    child: _PermissionWarning(
                                      title:
                                          l10n.batteryOptimizationWarningTitle,
                                      body: l10n.batteryOptimizationWarningBody,
                                      onGrant: () async {
                                        await NotificationsService.requestBackgroundPermission();
                                        ref.invalidate(
                                          batteryOptimizationExemptProvider,
                                        );
                                      },
                                    ),
                                  ),
                                ],
                                if (defaultTargetPlatform ==
                                        TargetPlatform.android &&
                                    prefs.adhanScreenEnabled &&
                                    ref
                                            .watch(overlayLaunchGrantedProvider)
                                            .valueOrNull ==
                                        false) ...[
                                  const SettingsDivider(),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: AppSpacing.sm,
                                    ),
                                    child: _PermissionWarning(
                                      title: l10n.adhanOverlayLaunchTitle,
                                      body: l10n.adhanOverlayLaunchBody,
                                      onGrant: () async {
                                        await FlutterForegroundTask.openSystemAlertWindowSettings();
                                        ref.invalidate(
                                          overlayLaunchGrantedProvider,
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.xxxl),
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

class AdhanSoundPreviewButton extends ConsumerWidget {
  final String soundPath;
  const AdhanSoundPreviewButton({super.key, required this.soundPath});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(adhanPreviewPlayerProvider);
    final playingPath = ref.watch(currentlyPlayingAdhanProvider);
    final isPlaying = playingPath == soundPath;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: IconButton(
        onPressed: () async {
          if (isPlaying) {
            await player.stop();
            ref.read(currentlyPlayingAdhanProvider.notifier).state = null;
          } else {
            await player.stop();
            try {
              await player.setAsset('assets/sounds/$soundPath');
              ref.read(currentlyPlayingAdhanProvider.notifier).state =
                  soundPath;
              await player.play();
              // Reset when finished
              player.processingStateStream.listen((state) {
                if (state == ProcessingState.completed) {
                  if (ref.read(currentlyPlayingAdhanProvider) == soundPath) {
                    ref.read(currentlyPlayingAdhanProvider.notifier).state =
                        null;
                  }
                }
              });
            } catch (e) {
              debugPrint('Error playing adhan preview: $e');
            }
          }
        },
        icon: Icon(
          isPlaying
              ? Icons.stop_circle_rounded
              : Icons.play_circle_fill_rounded,
          color: context.colors.gold,
          size: 32,
        ),
        visualDensity: VisualDensity.compact,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
      ),
    );
  }
}

// ─────────────────────────────────────────
//  PER-PRAYER MINUTE OFFSET ROW
// ─────────────────────────────────────────
/// A single "− N min +" stepper row for one prayer's manual calculation
/// offset (`fajr_offset`, `dhuhr_offset`, …). Kept as a plain +/- stepper
/// rather than a [SliderSetting] since a slider that never shows its
/// current value would just reproduce the "can't tell what it's set to"
/// problem this whole section exists to fix (docs/specs/settings-
/// notifications-improvements.md R7) — a ±1 min-at-a-time stepper needs
/// its value visible to be usable at all.
class _PrayerOffsetRow extends StatelessWidget {
  final String icon;
  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  static const int _min = -30;
  static const int _max = 30;

  const _PrayerOffsetRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final signed = value > 0 ? '+$value' : '$value';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          IslamicGlyph(icon, size: 18),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: EmojiText(
              label,
              style: context.typography.bodyMedium.copyWith(
                fontSize: 15,
                color: context.colors.textPrimary,
              ),
            ),
          ),
          _OffsetStepButton(
            icon: Icons.remove_rounded,
            onTap: value > _min ? () => onChanged(value - 1) : null,
          ),
          SizedBox(
            width: 56,
            child: EmojiText(
              l10n.settingsOffsetMinutesShort(signed),
              textAlign: TextAlign.center,
              style: context.typography.bodyMedium.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: value == 0
                    ? context.colors.textSecondary
                    : context.colors.gold,
              ),
            ),
          ),
          _OffsetStepButton(
            icon: Icons.add_rounded,
            onTap: value < _max ? () => onChanged(value + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _OffsetStepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _OffsetStepButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return TakwaTappable(
      onTap: onTap,
      minTapSize: null,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.colors.card.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: context.colors.border.withValues(alpha: 0.5),
          ),
        ),
        child: Icon(
          icon,
          size: 16,
          color: enabled
              ? context.colors.textPrimary
              : context.colors.textSecondary.withValues(alpha: 0.4),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
//  NOTIFICATION / EXACT-ALARM PERMISSION WARNING
// ─────────────────────────────────────────
/// Same visual pattern as overlay_settings_tile.dart's
/// `_OverlayPermissionWarning` (kept as a separate private widget since
/// that one isn't exported) — a tinted warning card + a "grant
/// permission" action, shown whenever the OS is silently holding back the
/// feature the card sits next to. The copy comes from the call site so the
/// same widget covers the notification/exact-alarm permission and the
/// battery-optimization exemption.
class _PermissionWarning extends StatelessWidget {
  final String title;
  final String body;
  final Future<void> Function() onGrant;

  const _PermissionWarning({
    required this.title,
    required this.body,
    required this.onGrant,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colors.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: context.colors.warning.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EmojiText(
                '⚠️',
                style: TextStyle(
                  fontSize: 16,
                  color: context.colors.warningText,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: EmojiText(
                  title,
                  style: context.typography.bodyMedium.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: context.colors.warningText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          EmojiText(
            body,
            style: context.typography.caption.copyWith(
              fontSize: 12,
              color: context.colors.warningText,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TakwaTappable(
              onTap: onGrant,
              minTapSize: null,
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: context.colors.warning.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: context.colors.warning),
                ),
                child: EmojiText(
                  l10n.overlayPermissionGrantButton,
                  style: context.typography.caption.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: context.colors.warningText,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
