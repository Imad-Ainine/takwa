// Notification Status Screen
//
// Displays all scheduled notifications with their next fire times
// and allows users to verify/reschedule notifications.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:takwa/core/notifications/notifications_service.dart';
import 'package:takwa/l10n/app_localizations.dart';
import 'package:takwa/features/settings/data/user_preferences.dart';
import 'package:takwa/features/settings/providers/user_preferences_provider.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/takwa_loading_indicator.dart';
import 'package:takwa/core/widgets/takwa_error_state.dart';
import 'package:takwa/core/widgets/emoji_text.dart';

/// Screen showing all scheduled notifications and their status.
class NotificationStatusScreen extends ConsumerStatefulWidget {
  const NotificationStatusScreen({super.key});

  @override
  ConsumerState<NotificationStatusScreen> createState() =>
      _NotificationStatusScreenState();
}

class _NotificationStatusScreenState extends ConsumerState<NotificationStatusScreen>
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
        title: EmojiText(l10n.notificationStatusTitle),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: prefsAsync.when(
        loading: () => const TakwaLoadingIndicator(),
        error: (e, _) => TakwaErrorState(
          message: l10n.notificationStatusError,
          onRetry: () => ref.invalidate(userPreferencesProvider),
        ),
        data: (prefs) => _buildNotificationList(context, prefs, l10n),
      ),
    );
  }

  Widget _buildNotificationList(
    BuildContext context,
    UserPreferences prefs,
    AppLocalizations l10n,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionHeader(title: l10n.prayerRemindersTitle),
        _NotificationStatusTile(
          icon: '🕌',
          title: l10n.fajrNotificationTitle,
          subtitle: l10n.fajrNotificationSubtitle,
          enabled: prefs.prayerReminder,
          onToggle: () => _togglePrayerReminder(context, prefs, l10n),
        ),
        _NotificationStatusTile(
          icon: '⏰',
          title: l10n.preAdhanNotificationTitle,
          subtitle: l10n.preAdhanNotificationSubtitle,
          enabled: prefs.preAdhanNotif,
          onToggle: () => _togglePreAdhan(context, prefs, l10n),
        ),
        _NotificationStatusTile(
          icon: '🔔',
          title: l10n.iqamaNotificationTitle,
          subtitle: l10n.iqamaNotificationSubtitle,
          enabled: prefs.iqamaNotif,
          onToggle: () => _toggleIqama(context, prefs, l10n),
        ),
        const Divider(height: 32),
        _SectionHeader(title: l10n.fridayRemindersTitle),
        _NotificationStatusTile(
          icon: '📖',
          title: l10n.fridayKahfReminderTitle,
          subtitle: l10n.fridayKahfReminderSubtitle,
          enabled: prefs.specialRemindersOn,
          time: prefs.fridayKahfReminderTime,
          onToggle: () => _toggleFridayReminders(context, prefs, l10n),
        ),
        _NotificationStatusTile(
          icon: '💛',
          title: l10n.fridaySalawatReminderTitle,
          subtitle: l10n.fridaySalawatReminderSubtitle,
          enabled: prefs.specialRemindersOn,
          time: prefs.fridaySalawatReminderTime,
          onToggle: () => _toggleFridayReminders(context, prefs, l10n),
        ),
        const Divider(height: 32),
        _SectionHeader(title: l10n.fastingRemindersTitle),
        _NotificationStatusTile(
          icon: '🥘',
          title: l10n.mondayFastingReminderTitle,
          subtitle: l10n.mondayFastingReminderSubtitle,
          enabled: prefs.fastingRemindersOn,
          onToggle: () => _toggleFastingReminders(context, prefs, l10n),
        ),
        _NotificationStatusTile(
          icon: '🥘',
          title: l10n.thursdayFastingReminderTitle,
          subtitle: l10n.thursdayFastingReminderSubtitle,
          enabled: prefs.fastingRemindersOn,
          onToggle: () => _toggleFastingReminders(context, prefs, l10n),
        ),
        const Divider(height: 32),
        _SectionHeader(title: l10n.adhkarRemindersTitle),
        _NotificationStatusTile(
          icon: '🌅',
          title: l10n.morningAdhkarReminderTitle,
          subtitle: l10n.morningAdhkarReminderSubtitle,
          enabled: prefs.morningAdhkarReminder,
          time: prefs.morningAdhkarTime,
          onToggle: () => _toggleMorningAdhkar(context, prefs, l10n),
        ),
        _NotificationStatusTile(
          icon: '🌙',
          title: l10n.eveningAdhkarReminderTitle,
          subtitle: l10n.eveningAdhkarReminderSubtitle,
          enabled: prefs.eveningAdhkarReminder,
          time: prefs.eveningAdhkarTime,
          onToggle: () => _toggleEveningAdhkar(context, prefs, l10n),
        ),
        const Divider(height: 32),
        _SectionHeader(title: l10n.otherRemindersTitle),
        _NotificationStatusTile(
          icon: '📝',
          title: l10n.muhasabaReminderTitle,
          subtitle: l10n.muhasabaReminderSubtitle,
          enabled: prefs.muhasabaReminder,
          time: prefs.muhasabaTime,
          onToggle: () => _toggleMuhasaba(context, prefs, l10n),
        ),
        _NotificationStatusTile(
          icon: '🤲',
          title: l10n.dailyDuaReminderTitle,
          subtitle: l10n.dailyDuaReminderSubtitle,
          enabled: prefs.dailyDuasOn,
          time: prefs.duaReminderTime,
          onToggle: () => _toggleDailyDuas(context, prefs, l10n),
        ),
      ],
    );
  }

  Future<void> _togglePrayerReminder(
    BuildContext context,
    UserPreferences prefs,
    AppLocalizations l10n,
  ) async {
    final newValue = !prefs.prayerReminder;
    await ref.read(userPreferencesProvider.notifier).updatePref(
          'prayer_reminder',
          newValue,
          category: NotificationCategory.prayer,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: EmojiText(newValue ? l10n.notificationEnabled : l10n.notificationDisabled)),
      );
    }
  }

  Future<void> _togglePreAdhan(
    BuildContext context,
    UserPreferences prefs,
    AppLocalizations l10n,
  ) async {
    final newValue = !prefs.preAdhanNotif;
    await ref.read(userPreferencesProvider.notifier).updatePref(
          'pre_adhan_notif',
          newValue,
          category: NotificationCategory.prayer,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: EmojiText(newValue ? l10n.notificationEnabled : l10n.notificationDisabled)),
      );
    }
  }

  Future<void> _toggleIqama(
    BuildContext context,
    UserPreferences prefs,
    AppLocalizations l10n,
  ) async {
    final newValue = !prefs.iqamaNotif;
    await ref.read(userPreferencesProvider.notifier).updatePref(
          'iqama_notif',
          newValue,
          category: NotificationCategory.prayer,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: EmojiText(newValue ? l10n.notificationEnabled : l10n.notificationDisabled)),
      );
    }
  }

  Future<void> _toggleFridayReminders(
    BuildContext context,
    UserPreferences prefs,
    AppLocalizations l10n,
  ) async {
    final newValue = !prefs.specialRemindersOn;
    await ref.read(userPreferencesProvider.notifier).updatePref(
          'special_reminders_on',
          newValue,
          category: NotificationCategory.reminders,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: EmojiText(newValue ? l10n.notificationEnabled : l10n.notificationDisabled)),
      );
    }
  }

  Future<void> _toggleFastingReminders(
    BuildContext context,
    UserPreferences prefs,
    AppLocalizations l10n,
  ) async {
    final newValue = !prefs.fastingRemindersOn;
    await ref.read(userPreferencesProvider.notifier).updatePref(
          'fasting_reminders_on',
          newValue,
          category: NotificationCategory.reminders,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: EmojiText(newValue ? l10n.notificationEnabled : l10n.notificationDisabled)),
      );
    }
  }

  Future<void> _toggleMorningAdhkar(
    BuildContext context,
    UserPreferences prefs,
    AppLocalizations l10n,
  ) async {
    final newValue = !prefs.morningAdhkarReminder;
    await ref.read(userPreferencesProvider.notifier).updatePref(
          'morning_adhkar_reminder',
          newValue,
          category: NotificationCategory.adhkar,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: EmojiText(newValue ? l10n.notificationEnabled : l10n.notificationDisabled)),
      );
    }
  }

  Future<void> _toggleEveningAdhkar(
    BuildContext context,
    UserPreferences prefs,
    AppLocalizations l10n,
  ) async {
    final newValue = !prefs.eveningAdhkarReminder;
    await ref.read(userPreferencesProvider.notifier).updatePref(
          'evening_adhkar_reminder',
          newValue,
          category: NotificationCategory.adhkar,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: EmojiText(newValue ? l10n.notificationEnabled : l10n.notificationDisabled)),
      );
    }
  }

  Future<void> _toggleMuhasaba(
    BuildContext context,
    UserPreferences prefs,
    AppLocalizations l10n,
  ) async {
    final newValue = !prefs.muhasabaReminder;
    await ref.read(userPreferencesProvider.notifier).updatePref(
          'muhasaba_reminder',
          newValue,
          category: NotificationCategory.reminders,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: EmojiText(newValue ? l10n.notificationEnabled : l10n.notificationDisabled)),
      );
    }
  }

  Future<void> _toggleDailyDuas(
    BuildContext context,
    UserPreferences prefs,
    AppLocalizations l10n,
  ) async {
    final newValue = !prefs.dailyDuasOn;
    await ref.read(userPreferencesProvider.notifier).updatePref(
          'daily_duas_on',
          newValue,
          category: NotificationCategory.reminders,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: EmojiText(newValue ? l10n.notificationEnabled : l10n.notificationDisabled)),
      );
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: EmojiText(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.secondary,
            ),
      ),
    );
  }
}

class _NotificationStatusTile extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final bool enabled;
  final TimeOfDay? time;
  final VoidCallback onToggle;

  const _NotificationStatusTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.enabled,
    this.time,
    required this.onToggle,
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
          color: enabled
              ? colorScheme.primary.withValues(alpha: 0.2)
              : colorScheme.surface.withValues(alpha: 0.2),
        ),
        child: Center(
          child: EmojiText(icon, style: const TextStyle(fontSize: 20)),
        ),
      ),
      title: EmojiText(
        title,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: enabled ? colorScheme.onSurface : colorScheme.onSurface.withValues(alpha: 0.6),
        ),
      ),
      subtitle: EmojiText(
        subtitle,
        style: theme.textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurface.withValues(alpha: 0.7),
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (time != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: colorScheme.surface.withValues(alpha: 0.9),
              ),
              child: EmojiText(
                '${time!.hour.toString().padLeft(2, '0')}:${time!.minute.toString().padLeft(2, '0')}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Switch(
            value: enabled,
            onChanged: (_) => onToggle(),
            activeThumbColor: colorScheme.primary,
          ),
        ],
      ),
    );
  }
}
