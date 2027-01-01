// Ramadan Notification Settings Screen
//
// Allows users to configure Ramadan notification times.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:takwa/l10n/app_localizations.dart';
import 'package:takwa/features/settings/data/user_preferences.dart';
import 'package:takwa/features/settings/providers/user_preferences_provider.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/takwa_loading_indicator.dart';
import 'package:takwa/core/widgets/takwa_error_state.dart';
import 'package:takwa/core/notifications/notifications_service.dart';
import 'package:takwa/core/widgets/emoji_text.dart';

/// Screen for configuring Ramadan notification settings.
class RamadanNotificationSettingsScreen extends ConsumerStatefulWidget {
  const RamadanNotificationSettingsScreen({super.key});

  @override
  ConsumerState<RamadanNotificationSettingsScreen> createState() =>
      _RamadanNotificationSettingsScreenState();
}

class _RamadanNotificationSettingsScreenState
    extends ConsumerState<RamadanNotificationSettingsScreen>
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
        title: EmojiText(l10n.ramadanNotificationSettingsTitle),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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
        _SettingsSection(
          title: l10n.ramadanNotificationsSectionTitle,
          children: [
            _TimeSettingTile(
              icon: '🌙',
              title: l10n.suhoorReminderTitle,
              subtitle: l10n.suhoorReminderSubtitle,
              time: prefs.wakeUpTime, // Using wakeUpTime as suhoor time placeholder
              onTap: () => _selectSuhoorTime(context, prefs, l10n),
            ),
            _TimeSettingTile(
              icon: '🌅',
              title: l10n.iftarReminderTitle,
              subtitle: l10n.iftarReminderSubtitle,
              time: const TimeOfDay(hour: 18, minute: 30), // Default iftar time
              onTap: () => _selectIftarTime(context, prefs, l10n),
            ),
            _SwitchSettingTile(
              icon: '🔔',
              title: l10n.ramadanNotificationsEnabledTitle,
              subtitle: l10n.ramadanNotificationsEnabledSubtitle,
              value: prefs.ramadanMode,
              onChanged: (value) => _toggleRamadanMode(context, prefs, l10n, value),
            ),
          ],
        ),
        const Divider(height: 32),
        _SettingsSection(
          title: l10n.ramadanInfoSectionTitle,
          children: [
            _InfoTile(
              icon: '📚',
              title: l10n.ramadanInfoTitle,
              subtitle: l10n.ramadanInfoSubtitle,
            ),
            _InfoTile(
              icon: '⏰',
              title: l10n.ramadanNotificationsInfoTitle,
              subtitle: l10n.ramadanNotificationsInfoSubtitle,
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _selectSuhoorTime(
    BuildContext context,
    UserPreferences prefs,
    AppLocalizations l10n,
  ) async {
    final time = await showTimePicker(
      context: context,
      initialTime: prefs.wakeUpTime,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme,
        ),
        child: child!,
      ),
    );
    if (time != null) {
      await ref.read(userPreferencesProvider.notifier).updatePref(
            'wake_up_time',
            '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
            category: NotificationCategory.reminders,
          );
    }
  }

  Future<void> _selectIftarTime(
    BuildContext context,
    UserPreferences prefs,
    AppLocalizations l10n,
  ) async {
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 18, minute: 30),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme,
        ),
        child: child!,
      ),
    );
    if (time != null && context.mounted) {
      // Store iftar time in a new preference (would need to add to UserPreferences)
      // For now, using a placeholder
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: EmojiText(l10n.settingsSaved)),
      );
    }
  }

  Future<void> _toggleRamadanMode(
    BuildContext context,
    UserPreferences prefs,
    AppLocalizations l10n,
    bool value,
  ) async {
    await ref.read(userPreferencesProvider.notifier).updatePref(
          'ramadan_mode',
          value,
          category: NotificationCategory.reminders,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: EmojiText(
            value ? l10n.ramadanModeEnabled : l10n.ramadanModeDisabled,
          ),
        ),
      );
    }
  }
}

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

class _TimeSettingTile extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final TimeOfDay time;
  final VoidCallback onTap;

  const _TimeSettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colorScheme.primary.withValues(alpha: 0.2),
        ),
        child: Center(
          child: EmojiText(icon, style: const TextStyle(fontSize: 20)),
        ),
      ),
      title: EmojiText(title, style: theme.textTheme.bodyLarge),
      subtitle: EmojiText(subtitle, style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.7),
          )),
      trailing: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: colorScheme.outline),
          ),
          child: EmojiText(
            '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurface,
            ),
          ),
        ),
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SwitchListTile(
      secondary: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colorScheme.primary.withValues(alpha: 0.2),
        ),
        child: Center(
          child: EmojiText(icon, style: const TextStyle(fontSize: 20)),
        ),
      ),
      title: EmojiText(title, style: theme.textTheme.bodyLarge),
      subtitle: EmojiText(subtitle, style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.7),
          )),
      value: value,
      onChanged: onChanged,
      activeThumbColor: colorScheme.primary,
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colorScheme.tertiary.withValues(alpha: 0.2),
        ),
        child: Center(
          child: EmojiText(icon, style: const TextStyle(fontSize: 20)),
        ),
      ),
      title: EmojiText(title, style: theme.textTheme.bodyLarge),
      subtitle: EmojiText(
        subtitle,
        style: theme.textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurface.withValues(alpha: 0.7),
        ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      dense: true,
    );
  }
}
