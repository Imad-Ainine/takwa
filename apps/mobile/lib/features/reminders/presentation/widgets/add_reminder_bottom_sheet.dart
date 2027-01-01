import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:takwa/core/providers/database_providers.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/primary_button.dart';
import 'package:takwa/core/supabase/sync_manager.dart';
import 'package:takwa/core/notifications/notifications_service.dart';
import 'package:takwa/features/reminders/domain/reminder_time.dart';
import 'package:takwa/core/database/app_database.dart';
import 'package:takwa/core/widgets/custom_time_picker.dart';
import 'package:takwa/l10n/app_localizations.dart';
import 'package:takwa/core/widgets/salah3d_icon.dart';

/// Map from the stored icon key to a SalahIcons 3D asset id.
/// The keys are persisted, so they must not change.
const Map<String, String> kReminderIcons = {
  'favorite_rounded': 'dua',
  'mosque_rounded': 'mosque',
  'book_rounded': 'mushaf',
  'water_drop_rounded': 'wudu',
  'volunteer_activism_rounded': 'sadaqah',
  'wb_sunny_rounded': 'duha-prayer',
  'nightlight_round': 'tahajjud',
  'self_improvement_rounded': 'salah',
};

class AddReminderBottomSheet extends ConsumerStatefulWidget {
  /// Pre-fills the title field — used by the Islamic Occasions screen's
  /// "add reminder" shortcut so the user doesn't have to retype the
  /// occasion's name (see docs/specs/islamic-occasions.md).
  final String? initialTitle;

  /// Pre-selects a weekly recurrence on this Dart weekday (Mon=1 …
  /// Sun=7); null (the default) means the reminder repeats every day.
  /// Used by the Sadaqah tracker's weekly-reminder shortcut.
  final int? initialWeekday;

  /// Pre-selects the icon by its persisted key (see [kReminderIcons]);
  /// defaults to the heart icon when null.
  final String? initialIconKey;

  const AddReminderBottomSheet({
    super.key,
    this.initialTitle,
    this.initialWeekday,
    this.initialIconKey,
  });

  @override
  ConsumerState<AddReminderBottomSheet> createState() =>
      _AddReminderBottomSheetState();
}

class _AddReminderBottomSheetState
    extends ConsumerState<AddReminderBottomSheet> {
  late final _titleController = TextEditingController(
    text: widget.initialTitle ?? '',
  );
  final _formKey = GlobalKey<FormState>();
  TimeOfDay _selectedTime = TimeOfDay.now();
  late String _selectedIconKey;
  int? _selectedWeekday;

  @override
  void initState() {
    super.initState();
    _selectedIconKey = widget.initialIconKey ?? 'favorite_rounded';
    _selectedWeekday = widget.initialWeekday;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showCustomTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && mounted) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final title = _titleController.text.trim();
    final timeStr = ReminderTime(
      hour: _selectedTime.hour,
      minute: _selectedTime.minute,
      weekday: _selectedWeekday,
    ).format();

    try {
      final id = await ref
          .read(remindersDaoProvider)
          .addReminder(title: title, iconName: _selectedIconKey, time: timeStr);

      // Fetch the created reminder and sync
      final reminder = Reminder(
        id: id,
        title: title,
        iconName: _selectedIconKey,
        time: timeStr,
        isEnabled: true,
        createdAt: DateTime.now(),
      );
      await ref.read(syncManagerProvider).syncReminder(reminder);

      // Program (or reprogram) the actual alarm. Best-effort: the row
      // above is already saved and synced, and the startup reschedule
      // applies it on the next launch even if this call fails.
      try {
        await ref
            .read(notificationsManagerProvider)
            .rescheduleCustomReminders();
      } catch (e) {
        debugPrint('Failed to schedule reminder notification: $e');
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.addReminderSaveError('$e'))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: context.colors.border)),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: context.colors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Title
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: context.colors.tealGoldGradient,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.notifications_active_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Text(
                      l10n.addReminderTitle,
                      style: context.typography.headingMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // ── عنوان التذكير ──
                Text(
                  l10n.addReminderTitleLabel,
                  style: context.typography.labelLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _titleController,
                  style: context.typography.bodyMedium,
                  textDirection: TextDirection.rtl,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return l10n.addReminderTitleRequired;
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    hintText: l10n.addReminderTitleHint,
                    hintStyle: context.typography.bodyMedium.copyWith(
                      color: context.colors.textDim,
                    ),
                    prefixIcon: Icon(
                      Icons.edit_rounded,
                      size: 18,
                      color: context.colors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),

                // ── وقت التذكير ──
                Text(
                  l10n.addReminderTimeLabel,
                  style: context.typography.labelLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                InkWell(
                  onTap: () => _selectTime(context),
                  borderRadius: AppRadius.input,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: context.colors.card2,
                      borderRadius: AppRadius.input,
                      border: Border.all(color: context.colors.border),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          color: context.colors.gold,
                          size: 20,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Text(
                          _selectedTime.format(context),
                          style: context.typography.bodyLarge.copyWith(
                            color: context.colors.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Directionality.of(context) == TextDirection.rtl
                              ? Icons.chevron_left_rounded
                              : Icons.chevron_right_rounded,
                          color: context.colors.textDim,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),

                // ── تكرار التذكير ──
                Text(
                  l10n.addReminderRepeatLabel,
                  style: context.typography.labelLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    ChoiceChip(
                      label: Text(l10n.addReminderRepeatDaily),
                      selected: _selectedWeekday == null,
                      onSelected: (_) => setState(() {
                        _selectedWeekday = null;
                      }),
                    ),
                    ChoiceChip(
                      label: Text(l10n.addReminderRepeatWeekly),
                      selected: _selectedWeekday != null,
                      onSelected: (_) => setState(() {
                        _selectedWeekday ??= DateTime.now().weekday;
                      }),
                    ),
                  ],
                ),
                if (_selectedWeekday != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (
                        var day = DateTime.monday;
                        day <= DateTime.sunday;
                        day++
                      )
                        ChoiceChip(
                          label: Text(reminderWeekdayName(l10n, day)),
                          selected: _selectedWeekday == day,
                          onSelected: (_) => setState(() {
                            _selectedWeekday = day;
                          }),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.xxl),

                // ── اختر الأيقونة ──
                Text(
                  l10n.addReminderIconLabel,
                  style: context.typography.labelLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: kReminderIcons.entries.map((entry) {
                    final isSelected = _selectedIconKey == entry.key;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedIconKey = entry.key),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: isSelected ? null : context.colors.card2,
                          gradient: isSelected
                              ? context.colors.tealGoldGradient
                              : null,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: isSelected
                              ? null
                              : Border.all(color: context.colors.border),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: context.colors.teal.withValues(alpha: 0.3),
                                    blurRadius: 12,
                                    spreadRadius: 0,
                                  ),
                                ]
                              : null,
                        ),
                        child: Center(
                          child: Salah3DIcon(entry.value, size: 24),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 36),

                // ── Buttons ──
                Row(
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        label: l10n.commonCancel,
                        isOutline: true,
                        onTap: () async => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: PrimaryButton(
                        label: l10n.addReminderAddButton,
                        onTap: _save,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
