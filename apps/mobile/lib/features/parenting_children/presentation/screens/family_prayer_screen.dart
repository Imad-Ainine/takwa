import 'dart:async';

import 'package:flutter/material.dart';

import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/core/widgets/takwa_loading_indicator.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../data/family_prayer_models.dart';
import '../../services/family_prayer_service.dart';
import '../../services/kids_rewards_service.dart';
import '../widgets/feature_header.dart';

/// Family Prayer Tracker: add family members and check off each
/// person's five daily prayers together, day by day. Completing all
/// five for a member earns the Prayer Champion badge (once).
class FamilyPrayerScreen extends StatefulWidget {
  const FamilyPrayerScreen({super.key});

  @override
  State<FamilyPrayerScreen> createState() => _FamilyPrayerScreenState();
}

class _FamilyPrayerScreenState extends State<FamilyPrayerScreen> {
  FamilyPrayerService? _service;
  FamilyPrayerData? _data;
  String? _selectedMemberId;
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final service = await FamilyPrayerService.create();
    if (!mounted) return;
    final data = service.load();
    setState(() {
      _service = service;
      _data = data;
      _selectedMemberId ??= data.members.isEmpty ? null : data.members.first.id;
    });
  }

  String get _dateKey => familyPrayerDayKey(_date);

  String _prayerName(String key, AppLocalizations l10n) {
    return switch (key) {
      'fajr' => l10n.prayerFajr,
      'dhuhr' => l10n.prayerDhuhr,
      'asr' => l10n.prayerAsr,
      'maghrib' => l10n.prayerMaghrib,
      _ => l10n.prayerIsha,
    };
  }

  String _weekdayLabel(AppLocalizations l10n, int weekday) {
    return switch (weekday) {
      1 => l10n.weekdayFullMonday,
      2 => l10n.weekdayFullTuesday,
      3 => l10n.weekdayFullWednesday,
      4 => l10n.weekdayFullThursday,
      5 => l10n.weekdayFullFriday,
      6 => l10n.weekdayFullSaturday,
      _ => l10n.weekdayFullSunday,
    };
  }

  Future<void> _toggle(String prayerKey) async {
    final service = _service;
    final memberId = _selectedMemberId;
    if (service == null || memberId == null) return;
    final updated = await service.toggle(
      memberId: memberId,
      prayerKey: prayerKey,
      dateKey: _dateKey,
    );
    if (!mounted) return;
    setState(() => _data = updated);

    // Celebrate a perfect day for this member (badge granted once).
    if (updated.countFor(_dateKey, memberId) == kFamilyPrayerKeys.length) {
      final rewards = await KidsRewardsService.create();
      final grant = await rewards.recordFamilyPrayerComplete();
      if (!mounted) return;
      if (grant.starsGranted > 0) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.storyFinishedStars)));
      }
    }
  }

  Future<void> _addMember() async {
    final service = _service;
    if (service == null) return;
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.familyAddMemberButton),
        content: TextField(
          controller: nameController,
          autofocus: true,
          decoration: InputDecoration(labelText: l10n.familyMemberNameHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, nameController.text),
            child: Text(l10n.familyAddMemberButton),
          ),
        ],
      ),
    );
    nameController.dispose();
    if (name == null || name.trim().isEmpty || !mounted) return;
    final updated = await service.addMember(name);
    if (!mounted) return;
    setState(() {
      _data = updated;
      _selectedMemberId = updated.members.last.id;
    });
  }

  Future<void> _removeSelected() async {
    final service = _service;
    final memberId = _selectedMemberId;
    if (service == null || memberId == null) return;
    final updated = await service.removeMember(memberId);
    if (!mounted) return;
    setState(() {
      _data = updated;
      _selectedMemberId = updated.members.isEmpty
          ? null
          : updated.members.first.id;
    });
  }

  void _shiftDay(int days) {
    setState(() => _date = _date.add(Duration(days: days)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = _data;

    return Scaffold(
      backgroundColor: context.colors.background,
      body: Stack(
        children: [
          const Positioned.fill(
            child: CustomPatternBackground(
              pattern: BackgroundPattern.adhkar,
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KidsFeatureHeader(
                  title: l10n.familyPrayerTitle,
                  subtitle: l10n.familyPrayerSubtitle,
                ),
                Expanded(
                  child: data == null
                      ? const Center(child: TakwaLoadingIndicator())
                      : ListView(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () => _shiftDay(-1),
                                  icon: const Icon(
                                    Icons.arrow_back_ios_rounded,
                                  ),
                                  tooltip: l10n.storyPrevButton,
                                ),
                                Expanded(
                                  child: Text(
                                    '${_weekdayLabel(l10n, _date.weekday)} ${_date.day}/${_date.month}/${_date.year}',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: context.colors.goldText,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => _shiftDay(1),
                                  icon: const Icon(
                                    Icons.arrow_forward_ios_rounded,
                                  ),
                                  tooltip: l10n.storyNextButton,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            if (data.members.isEmpty) ...[
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.xl,
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.family_restroom_rounded,
                                      size: 56,
                                      color: context.colors.goldText,
                                    ),
                                    const SizedBox(height: AppSpacing.md),
                                    Text(
                                      l10n.familyMembersEmpty,
                                      textAlign: TextAlign.center,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyMedium,
                                    ),
                                    const SizedBox(height: AppSpacing.lg),
                                    FilledButton.icon(
                                      onPressed: _addMember,
                                      icon: const Icon(Icons.person_add_rounded),
                                      label: Text(l10n.familyAddMemberButton),
                                    ),
                                  ],
                                ),
                              ),
                            ] else ...[
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    for (final member in data.members) ...[
                                      ChoiceChip(
                                        label: Text(
                                          '${member.name} · ${data.countFor(_dateKey, member.id)}/5',
                                        ),
                                        selected:
                                            _selectedMemberId == member.id,
                                        onSelected: (_) => setState(
                                          () =>
                                              _selectedMemberId = member.id,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                    ],
                                    IconButton(
                                      onPressed: _addMember,
                                      icon: const Icon(
                                        Icons.person_add_rounded,
                                      ),
                                      tooltip: l10n.familyAddMemberButton,
                                    ),
                                    if (_selectedMemberId != null)
                                      IconButton(
                                        onPressed: _removeSelected,
                                        icon: const Icon(
                                          Icons.person_remove_rounded,
                                        ),
                                        tooltip: l10n.challengeLeaveButton,
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              for (final key in kFamilyPrayerKeys)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.md,
                                  ),
                                  child: _PrayerRow(
                                    label: _prayerName(key, l10n),
                                    checked: data.isChecked(
                                      _dateKey,
                                      _selectedMemberId ?? '',
                                      key,
                                    ),
                                    onTap: () => unawaited(_toggle(key)),
                                  ),
                                ),
                            ],
                          ],
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({
    required this.label,
    required this.checked,
    required this.onTap,
  });

  final String label;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: checked
                  ? context.colors.goldText
                  : context.colors.gold.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              Icon(
                checked
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 34,
                color: checked
                    ? context.colors.goldText
                    : Theme.of(context).hintColor,
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                label,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: checked ? context.colors.goldText : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
