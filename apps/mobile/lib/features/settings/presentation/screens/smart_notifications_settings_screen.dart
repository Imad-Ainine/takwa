// Smart Notification Settings Screen
//
// Settings for notification digest, smart silencing, contextual reminders,
// and reminder bundling.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:takwa/l10n/app_localizations.dart';
import 'package:takwa/features/settings/data/user_preferences.dart';
import 'package:takwa/features/settings/providers/user_preferences_provider.dart';
import 'package:takwa/core/theme/app_theme.dart';
import '../../../../core/widgets/takwa_loading_indicator.dart';
import '../../../../core/widgets/takwa_error_state.dart';
import '../../../../core/notifications/notification_digest_service.dart';
import '../../../../core/notifications/smart_silencing_service.dart';
import 'package:takwa/core/notifications/notifications_service.dart';
import 'package:takwa/core/widgets/emoji_text.dart';

/// Screen for configuring smart notification features.
class SmartNotificationsSettingsScreen extends ConsumerStatefulWidget {
  const SmartNotificationsSettingsScreen({super.key});

  @override
  ConsumerState<SmartNotificationsSettingsScreen> createState() =>
      _SmartNotificationsSettingsScreenState();
}

class _SmartNotificationsSettingsScreenState
    extends ConsumerState<SmartNotificationsSettingsScreen>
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
        title: EmojiText(l10n.smartNotificationsTitle),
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
        // Notification Digest
        _SettingsSection(
          title: l10n.notificationDigestTitle,
          children: [
            _SwitchSettingTile(
              icon: '📧',
              title: l10n.notificationDigestTitle,
              subtitle: l10n.notificationDigestDescription,
              value: prefs.digestEnabled,
              onChanged: (value) => _toggleDigest(context, prefs, l10n, value),
            ),
            if (prefs.digestEnabled)
              _TimeSettingTile(
                icon: '⏰',
                title: 'Digest Time',
                subtitle: 'Daily summary will be shown at this time',
                time: prefs.digestTime,
                onTap: () => _selectDigestTime(context, prefs, l10n),
              ),
          ],
        ),
        const Divider(height: 32),
        // Smart Silencing
        _SettingsSection(
          title: l10n.smartSilencingTitle,
          children: [
            _SwitchSettingTile(
              icon: '🔇',
              title: l10n.smartSilencingTitle,
              subtitle: l10n.smartSilencingDescription,
              value: prefs.smartSilencingEnabled,
              onChanged: (value) => _toggleSmartSilencing(
                context,
                prefs,
                l10n,
                value,
              ),
            ),
            if (prefs.smartSilencingEnabled)
              _InfoTile(
                icon: '💡',
                title: l10n.smartSilencingDescription,
                subtitle:
                    'Notifications automatically silenced 10 min before and 5 min after each prayer',
              ),
          ],
        ),
        const Divider(height: 32),
        // Contextual Reminders
        _SettingsSection(
          title: l10n.contextualRemindersTitle,
          children: [
            _SwitchSettingTile(
              icon: '📍',
              title: l10n.contextualRemindersTitle,
              subtitle: l10n.contextualRemindersDescription,
              value: prefs.contextualRemindersEnabled,
              onChanged: (value) => _toggleContextualReminders(
                context,
                prefs,
                l10n,
                value,
              ),
            ),
            if (prefs.contextualRemindersEnabled)
              _InfoTile(
                icon: '💡',
                title: l10n.contextualRemindersDescription,
                subtitle: 'Uses GPS to trigger reminders based on your location',
              ),
          ],
        ),
        const Divider(height: 32),
        // Reminder Bundling
        _SettingsSection(
          title: l10n.reminderBundlingTitle,
          children: [
            _SwitchSettingTile(
              icon: '📦',
              title: l10n.reminderBundlingTitle,
              subtitle: l10n.reminderBundlingDescription,
              value: prefs.reminderBundlingEnabled,
              onChanged: (value) => _toggleReminderBundling(
                context,
                prefs,
                l10n,
                value,
              ),
            ),
            if (prefs.reminderBundlingEnabled) ...[
              _DropdownSettingTile(
                title: l10n.reminderBundlingWindow,
                subtitle: l10n.reminderBundlingWindowHint,
                value: prefs.bundleWindowMinutes,
                options: const [
                  ('5 minutes', 5),
                  ('10 minutes', 10),
                  ('15 minutes', 15),
                  ('30 minutes', 30),
                ],
                onChanged: (value) =>
                    _setBundleWindow(context, prefs, l10n, value),
              ),
              _InfoTile(
                icon: '💡',
                title: l10n.reminderBundlingDescription,
                subtitle:
                    'Related reminders within the selected time window will be grouped',
              ),
            ],
          ],
        ),
        const Divider(height: 32),
        // Summary
        _SettingsSection(
          title: l10n.smartNotificationsSummaryTitle,
          children: [
            _InfoTile(
              icon: '📊',
              title: l10n.smartNotificationsSummaryTitle,
              subtitle: l10n.smartNotificationsSummaryDescription,
            ),
            _SummaryListTile(
              title: l10n.notificationDigestTitle,
              status: prefs.digestEnabled ? 'Enabled' : 'Disabled',
              icon: '📧',
            ),
            _SummaryListTile(
              title: l10n.smartSilencingTitle,
              status: prefs.smartSilencingEnabled ? 'Enabled' : 'Disabled',
              icon: '🔇',
            ),
            _SummaryListTile(
              title: l10n.contextualRemindersTitle,
              status: prefs.contextualRemindersEnabled ? 'Enabled' : 'Disabled',
              icon: '📍',
            ),
            _SummaryListTile(
              title: l10n.reminderBundlingTitle,
              status: prefs.reminderBundlingEnabled ? 'Enabled' : 'Disabled',
              icon: '📦',
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _toggleDigest(
    BuildContext context,
    UserPreferences prefs,
    AppLocalizations l10n,
    bool value,
  ) async {
    await ref.read(userPreferencesProvider.notifier).updatePref(
          'digest_enabled',
          value,
          category: NotificationCategory.reminders,
        );
    if (!context.mounted) return;
    if (value) {
      await NotificationDigestService.showDigest(context);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: EmojiText(l10n.notificationDigestTitle)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: EmojiText(l10n.smartSilencingDisabled)),
      );
    }
  }

  Future<void> _selectDigestTime(
    BuildContext context,
    UserPreferences prefs,
    AppLocalizations l10n,
  ) async {
    final time = await showTimePicker(
      context: context,
      initialTime: prefs.digestTime,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme,
        ),
        child: child!,
      ),
    );
    if (time != null) {
      await ref.read(userPreferencesProvider.notifier).updatePref(
            'digest_time',
            '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
            category: NotificationCategory.reminders,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: EmojiText(
              l10n.notificationDigestDigestScheduled(
                '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
              ),
            ),
          ),
        );
      }
    }
  }

  Future<void> _toggleSmartSilencing(
    BuildContext context,
    UserPreferences prefs,
    AppLocalizations l10n,
    bool value,
  ) async {
    await ref.read(userPreferencesProvider.notifier).updatePref(
          'smart_silencing_enabled',
          value,
          category: NotificationCategory.prayer,
        );
    if (!context.mounted) return;
    if (value) {
      SmartSilencingService.enable();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: EmojiText(l10n.smartSilencingEnabled)),
      );
    } else {
      SmartSilencingService.disable();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: EmojiText(l10n.smartSilencingDisabled)),
      );
    }
  }

  Future<void> _toggleContextualReminders(
    BuildContext context,
    UserPreferences prefs,
    AppLocalizations l10n,
    bool value,
  ) async {
    await ref.read(userPreferencesProvider.notifier).updatePref(
          'contextual_reminders_enabled',
          value,
          category: NotificationCategory.reminders,
        );
    if (!context.mounted) return;
    if (value) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: EmojiText(l10n.contextualRemindersTitle)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: EmojiText(l10n.smartSilencingDisabled)),
      );
    }
  }

  Future<void> _toggleReminderBundling(
    BuildContext context,
    UserPreferences prefs,
    AppLocalizations l10n,
    bool value,
  ) async {
    await ref.read(userPreferencesProvider.notifier).updatePref(
          'reminder_bundling_enabled',
          value,
          category: NotificationCategory.reminders,
        );
    if (!context.mounted) return;
    if (value) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: EmojiText(l10n.reminderBundlingEnabled)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: EmojiText(l10n.reminderBundlingDisabled)),
      );
    }
  }

  Future<void> _setBundleWindow(
    BuildContext context,
    UserPreferences prefs,
    AppLocalizations l10n,
    int value,
  ) async {
    await ref.read(userPreferencesProvider.notifier).updatePref(
          'bundle_window_minutes',
          value,
          category: NotificationCategory.reminders,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: EmojiText(
            '${l10n.reminderBundlingWindow}: $value min',
          ),
        ),
      );
    }
  }
}

// Widget classes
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
          child: Icon(Icons.percent, size: 20, color: colorScheme.primary),
        ),
      ),
      title: EmojiText(title, style: theme.textTheme.bodyLarge),
      subtitle: EmojiText(subtitle, style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.7),
          )),
      trailing: DropdownButton<int>(
        value: value,
        underline: const SizedBox(),
        items: options.map((option) {
          return DropdownMenuItem(
            value: option.$2,
            child: EmojiText(option.$1),
          );
        }).toList(),
        onChanged: (v) {
          if (v != null) {
            onChanged(v);
          }
        },
      ),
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

class _SummaryListTile extends StatelessWidget {
  final String title;
  final String status;
  final String icon;
  const _SummaryListTile({
    required this.title,
    required this.status,
    required this.icon,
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
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: status == 'Enabled'
              ? colorScheme.primary.withValues(alpha: 0.2)
              : colorScheme.surface.withValues(alpha: 0.8),
        ),
        child: EmojiText(
          status,
          style: theme.textTheme.labelSmall?.copyWith(
            color: status == 'Enabled' ? colorScheme.primary : colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
