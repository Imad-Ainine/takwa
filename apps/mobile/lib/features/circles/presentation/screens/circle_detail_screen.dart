import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:takwa/core/providers/auth_providers.dart';
import 'package:takwa/core/providers/database_providers.dart';
import 'package:takwa/core/supabase/supabase_config.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/utils/app_logger.dart';
import 'package:takwa/core/widgets/custom_leading_button.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/core/widgets/islamic_glyph.dart';
import 'package:takwa/core/widgets/primary_switch.dart';
import 'package:takwa/core/widgets/takwa_error_state.dart';
import 'package:takwa/core/widgets/takwa_loading_indicator.dart';
import 'package:takwa/features/circles/domain/circle_models.dart';
import 'package:takwa/features/circles/providers/circles_providers.dart';
import 'package:takwa/l10n/app_localizations.dart';
import 'package:takwa/core/widgets/emoji_text.dart';

class CircleDetailScreen extends ConsumerStatefulWidget {
  final CircleSummary circle;
  const CircleDetailScreen({super.key, required this.circle});

  @override
  ConsumerState<CircleDetailScreen> createState() => _CircleDetailScreenState();
}

class _CircleDetailScreenState extends ConsumerState<CircleDetailScreen> {
  @override
  void initState() {
    super.initState();
    // Persist the current timestamp as last-visited and clear the unread
    // badge — see R5.3 in home-feature-completeness spec.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(settingsDaoProvider)
          .setCircleLastVisited(widget.circle.id, DateTime.now());
      ref.invalidate(circleUnreadCountProvider(widget.circle.id));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final myUserId = ref.watch(supabaseUserProvider).value?.id;
    final isOwner = myUserId != null && myUserId == widget.circle.ownerId;

    return Scaffold(
      backgroundColor: context.colors.background,
      body: Stack(
        children: [
          const Positioned.fill(
            child: CustomPatternBackground(pattern: BackgroundPattern.adhkar),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(context, l10n, isOwner),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _InviteCodeCard(circle: widget.circle, l10n: l10n),
                        const SizedBox(height: AppSpacing.lg),
                        if (myUserId != null)
                          _SharingSettingsCard(
                            circleId: widget.circle.id,
                            myUserId: myUserId,
                            l10n: l10n,
                          ),
                        if (myUserId != null) ...[
                          const SizedBox(height: AppSpacing.lg),
                          _ReceivedReactions(
                            circleId: widget.circle.id,
                            myUserId: myUserId,
                            l10n: l10n,
                          ),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                        EmojiText(
                          l10n.circleLeaderboardTitle,
                          style: context.typography.headingMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _Leaderboard(
                          circleId: widget.circle.id,
                          myUserId: myUserId,
                          isOwner: isOwner,
                          l10n: l10n,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        _LeaveButton(circle: widget.circle, l10n: l10n),
                        const SizedBox(height: AppSpacing.xxl),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(
    BuildContext context,
    AppLocalizations l10n,
    bool isOwner,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          CustomLeadingButton(onPressed: () => Navigator.pop(context)),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: EmojiText(
              widget.circle.name,
              style: context.typography.headingMedium,
            ),
          ),
          if (isOwner)
            PopupMenuButton<_OwnerAction>(
              icon: const Icon(Icons.more_vert),
              onSelected: (action) {
                switch (action) {
                  case _OwnerAction.rename:
                    _showRenameDialog(context, l10n);
                  case _OwnerAction.delete:
                    _showDeleteDialog(context, l10n);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: _OwnerAction.rename,
                  child: EmojiText(l10n.circleRenameButton),
                ),
                PopupMenuItem(
                  value: _OwnerAction.delete,
                  child: EmojiText(
                    l10n.circleDeleteButton,
                    style: TextStyle(color: context.colors.danger),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _showRenameDialog(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final controller = TextEditingController(text: widget.circle.name);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          String? errorText;

          return AlertDialog(
            title: EmojiText(l10n.circleRenameDialogTitle),
            content: TextField(
              controller: controller,
              autofocus: true,
              maxLength: 50,
              decoration: InputDecoration(
                labelText: l10n.circleRenameNameLabel,
                errorText: errorText,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: EmojiText(l10n.commonCancel),
              ),
              TextButton(
                onPressed: () async {
                  final newName = controller.text.trim();
                  if (newName.isEmpty || newName.length > 50) {
                    setDialogState(() {
                      errorText = l10n.circleRenameValidationError;
                    });
                    return;
                  }
                  Navigator.pop(dialogContext);
                  try {
                    await ref
                        .read(myCirclesProvider.notifier)
                        .rename(widget.circle.id, newName);
                    ref.invalidate(myCirclesProvider);
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: EmojiText(l10n.circleErrorGeneric)),
                      );
                    }
                  }
                },
                child: EmojiText(l10n.circleRenameConfirm),
              ),
            ],
          );
        },
      ),
    );
    controller.dispose();
  }

  Future<void> _showDeleteDialog(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: EmojiText(l10n.circleDeleteConfirmTitle),
        content: EmojiText(l10n.circleDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: EmojiText(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: context.colors.danger),
            child: EmojiText(l10n.circleDeleteConfirm),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        await ref.read(myCirclesProvider.notifier).delete(widget.circle.id);
        if (context.mounted) Navigator.pop(context);
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: EmojiText(l10n.circleErrorGeneric)));
        }
      }
    }
  }
}

class _InviteCodeCard extends StatelessWidget {
  final CircleSummary circle;
  final AppLocalizations l10n;
  const _InviteCodeCard({required this.circle, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.colors.goldDim,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: context.colors.gold.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EmojiText(
                  l10n.circlesInviteCodeLabel,
                  style: context.typography.caption,
                ),
                const SizedBox(height: 2),
                EmojiText(
                  circle.inviteCode,
                  style: context.typography.headingLarge.copyWith(
                    color: context.colors.goldText,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.share_rounded, color: context.colors.gold),
            tooltip: l10n.circlesShareInviteButton,
            onPressed: () {
              HapticFeedback.lightImpact();
              SharePlus.instance.share(ShareParams(text: circle.inviteCode));
            },
          ),
        ],
      ),
    );
  }
}

class _SharingSettingsCard extends ConsumerWidget {
  final String circleId;
  final String myUserId;
  final AppLocalizations l10n;
  const _SharingSettingsCard({
    required this.circleId,
    required this.myUserId,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myRow = ref.watch(
      myCircleMembershipProvider((circleId: circleId, myUserId: myUserId)),
    );

    final shareStreak = myRow?.shareStreak ?? false;
    final sharePoints = myRow?.sharePoints ?? false;
    final shareChecklist = myRow?.shareChecklistDone ?? false;
    final shareQuran = myRow?.shareQuranPages ?? false;
    final shareFasting = myRow?.shareFasting ?? false;

    Future<void> update({
      bool? streak,
      bool? points,
      bool? checklist,
      bool? quran,
      bool? fasting,
    }) async {
      try {
        await ref
            .read(supabaseServiceProvider)
            .updateCircleSharing(
              circleId: circleId,
              shareStreak: streak ?? shareStreak,
              sharePoints: points ?? sharePoints,
              shareChecklistDone: checklist ?? shareChecklist,
              shareQuranPages: quran ?? shareQuran,
              shareFasting: fasting ?? shareFasting,
            );
        ref.invalidate(circleLeaderboardProvider(circleId));
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: EmojiText(l10n.circleErrorGeneric)));
        }
      }
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.colors.card,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EmojiText(
            l10n.circleSharingSectionTitle,
            style: context.typography.labelLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          _toggleRow(
            context,
            l10n.circleShareStreakLabel,
            shareStreak,
            (v) => update(streak: v),
          ),
          _toggleRow(
            context,
            l10n.circleSharePointsLabel,
            sharePoints,
            (v) => update(points: v),
          ),
          _toggleRow(
            context,
            l10n.circleShareChecklistLabel,
            shareChecklist,
            (v) => update(checklist: v),
          ),
          _toggleRow(
            context,
            l10n.circleShareQuranLabel,
            shareQuran,
            (v) => update(quran: v),
          ),
          _toggleRow(
            context,
            l10n.circleShareFastingLabel,
            shareFasting,
            (v) => update(fasting: v),
          ),
        ],
      ),
    );
  }

  Widget _toggleRow(
    BuildContext context,
    String label,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: EmojiText(label, style: context.typography.bodyMedium)),
          PrimarySwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _ReceivedReactions extends ConsumerWidget {
  final String circleId;
  final String myUserId;
  final AppLocalizations l10n;
  const _ReceivedReactions({
    required this.circleId,
    required this.myUserId,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reactionsAsync = ref.watch(
      circleReactionsReceivedProvider((circleId: circleId, myUserId: myUserId)),
    );
    // Reuses the leaderboard's already-fetched rows to resolve a sender's
    // display name instead of a second query — see the provider's own doc
    // comment on circleReactionsReceivedProvider.
    final members = ref.watch(circleLeaderboardProvider(circleId)).valueOrNull;

    return reactionsAsync.maybeWhen(
      data: (reactions) {
        if (reactions.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EmojiText(
              l10n.circleReactionsReceivedTitle,
              style: context.typography.labelLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            ...reactions.map((r) {
              final phrase = ReactionPhrase.fromKey(r.phraseKey);
              final sender = members
                  ?.where((m) => m.userId == r.fromUserId)
                  .firstOrNull;
              return Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: context.colors.successDim,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Row(
                  children: [
                    IslamicGlyph(phrase?.emoji ?? '💌', size: 18),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: EmojiText(
                        phrase != null
                            ? '${sender?.username ?? ''} — ${reactionPhraseLabel(l10n, phrase)}'
                            : sender?.username ?? '',
                        style: context.typography.bodyMedium,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}

enum _SortMetric { points, streak }

enum _OwnerAction { rename, delete }

/// Which metric a circle's member list is currently sorted by. `family`
/// scopes it per-circle rather than app-wide — StateProvider.family caches
/// one value per circleId, defaulting to points.
final _leaderboardSortProvider = StateProvider.family<_SortMetric, String>(
  (ref, circleId) => _SortMetric.points,
);

class _Leaderboard extends ConsumerWidget {
  final String circleId;
  final String? myUserId;
  final bool isOwner;
  final AppLocalizations l10n;
  const _Leaderboard({
    required this.circleId,
    required this.myUserId,
    required this.isOwner,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rowsAsync = ref.watch(circleLeaderboardProvider(circleId));
    final sortMetric = ref.watch(_leaderboardSortProvider(circleId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SortSelector(circleId: circleId, l10n: l10n),
        const SizedBox(height: AppSpacing.sm),
        rowsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: Center(child: TakwaLoadingIndicator()),
          ),
          error: (_, _) => TakwaErrorState(
            onRetry: () => ref.invalidate(circleLeaderboardProvider(circleId)),
            message: l10n.circleErrorGeneric,
            compact: true,
          ),
          data: (rows) {
            final sorted = [...rows]
              ..sort((a, b) {
              final aVal = sortMetric == _SortMetric.streak
                  ? a.currentStreak
                  : a.totalPoints;
              final bVal = sortMetric == _SortMetric.streak
                  ? b.currentStreak
                  : b.totalPoints;
              return (bVal ?? -1).compareTo(aVal ?? -1);
            });
            return Column(
              children: sorted
                  .map(
                    (row) => _MemberTile(
                      row: row,
                      isMe: row.userId == myUserId,
                      isOwner: isOwner,
                      circleId: circleId,
                      l10n: l10n,
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class _SortSelector extends ConsumerWidget {
  final String circleId;
  final AppLocalizations l10n;
  const _SortSelector({required this.circleId, required this.l10n});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(_leaderboardSortProvider(circleId));
    return Row(
      children: [
        Expanded(
          child: _option(
            context,
            ref,
            l10n.circleSortByPoints,
            _SortMetric.points,
            current,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _option(
            context,
            ref,
            l10n.circleSortByStreak,
            _SortMetric.streak,
            current,
          ),
        ),
      ],
    );
  }

  Widget _option(
    BuildContext context,
    WidgetRef ref,
    String label,
    _SortMetric metric,
    _SortMetric current,
  ) {
    final selected = metric == current;
    return GestureDetector(
      onTap: () =>
          ref.read(_leaderboardSortProvider(circleId).notifier).state = metric,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? context.colors.tealDim : context.colors.card,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: selected ? context.colors.teal : context.colors.border,
          ),
        ),
        child: EmojiText(
          label,
          style: context.typography.labelMedium.copyWith(
            color: selected
                ? context.colors.tealText
                : context.colors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _MemberTile extends ConsumerWidget {
  final CircleMemberRow row;
  final bool isMe;
  final bool isOwner;
  final String circleId;
  final AppLocalizations l10n;
  const _MemberTile({
    required this.row,
    required this.isMe,
    required this.isOwner,
    required this.circleId,
    required this.l10n,
  });

  static const _hidden = '—';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colors.card,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: context.colors.border),
      ),
      child: Row(
        children: [
          EmojiText(row.avatarEmoji ?? '🙂', style: const TextStyle(fontSize: 28)),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EmojiText(row.username ?? '—', style: context.typography.labelLarge),
                const SizedBox(height: 2),
                Row(
                  children: [
                    _stat(
                      context,
                      '🔥',
                      row.currentStreak?.toString() ?? _hidden,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    _stat(context, '⭐', row.totalPoints?.toString() ?? _hidden),
                    const SizedBox(width: AppSpacing.md),
                    _stat(context, '📖', row.quranPages?.toString() ?? _hidden),
                    const SizedBox(width: AppSpacing.md),
                    _stat(
                      context,
                      row.checklistDoneToday == null
                          ? '✅'
                          : (row.checklistDoneToday! ? '✅' : '⬜'),
                      row.checklistDoneToday == null ? _hidden : '',
                    ),
                    const SizedBox(width: AppSpacing.md),
                    _stat(
                      context,
                      row.fastedToday == null
                          ? '🌙'
                          : (row.fastedToday! ? '✅' : '⬜'),
                      row.fastedToday == null ? _hidden : '',
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (!isMe)
            IconButton(
              icon: const Icon(Icons.favorite_border_rounded),
              tooltip: l10n.circleSendReactionTooltip,
              color: context.colors.gold,
              onPressed: () => _showReactionSheet(context, ref),
            ),
          if (isOwner && !isMe)
            IconButton(
              icon: const Icon(Icons.person_remove_outlined),
              tooltip: l10n.circleRemoveMemberConfirm,
              color: context.colors.danger,
              onPressed: () => _showRemoveMemberDialog(context, ref),
            ),
        ],
      ),
    );
  }

  Widget _stat(BuildContext context, String emoji, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IslamicGlyph(emoji, size: 12),
        const SizedBox(width: 2),
        EmojiText(value, style: context.typography.caption),
      ],
    );
  }

  Future<void> _showReactionSheet(BuildContext context, WidgetRef ref) async {
    final phrase = await showModalBottomSheet<ReactionPhrase>(
      context: context,
      builder: (context) => _ReactionPicker(l10n: l10n),
    );
    if (phrase == null || !context.mounted) return;
    try {
      await ref
          .read(supabaseServiceProvider)
          .sendCircleReaction(
            circleId: circleId,
            toUserId: row.userId,
            phraseKey: phrase.key,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: EmojiText(l10n.circleReactionSentMessage)));
      }
    } catch (e, st) {
      AppLogger.error(
        'sendCircleReaction failed for $circleId/${row.userId}',
        e,
        st,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: EmojiText(l10n.circleErrorGeneric)));
      }
    }
  }

  Future<void> _showRemoveMemberDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final memberName = row.username ?? '—';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: EmojiText(l10n.circleRemoveMemberConfirmTitle),
        content: EmojiText(l10n.circleRemoveMemberConfirmBody(memberName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: EmojiText(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: context.colors.danger),
            child: EmojiText(l10n.circleRemoveMemberConfirm),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        await ref
            .read(circleLeaderboardProvider(circleId).notifier)
            .removeMember(circleId, row.userId);
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: EmojiText(l10n.circleErrorGeneric)));
        }
      }
    }
  }
}

String reactionPhraseLabel(AppLocalizations l10n, ReactionPhrase p) =>
    switch (p) {
  ReactionPhrase.duaForYou => l10n.reactionPhraseDuaForYou,
  ReactionPhrase.keepGoing => l10n.reactionPhraseKeepGoing,
  ReactionPhrase.proudOfYou => l10n.reactionPhraseProudOfYou,
  ReactionPhrase.youCanDoIt => l10n.reactionPhraseYouCanDoIt,
  ReactionPhrase.mashallah => l10n.reactionPhraseMashallah,
};

class _ReactionPicker extends StatelessWidget {
  final AppLocalizations l10n;
  const _ReactionPicker({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EmojiText(
              l10n.circleReactionSheetTitle,
              style: context.typography.headingMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            ...ReactionPhrase.values.map(
              (p) => ListTile(
                leading: IslamicGlyph(p.emoji, size: 22),
                title: EmojiText(reactionPhraseLabel(l10n, p)),
                onTap: () => Navigator.pop(context, p),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LeaveButton extends ConsumerWidget {
  final CircleSummary circle;
  final AppLocalizations l10n;
  const _LeaveButton({required this.circle, required this.l10n});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextButton(
      onPressed: () async {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: EmojiText(l10n.circlesLeaveConfirmTitle),
            content: EmojiText(l10n.circlesLeaveConfirmBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: EmojiText(l10n.commonCancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: EmojiText(l10n.circlesLeaveButton),
              ),
            ],
          ),
        );
        if (confirmed == true) {
          await ref.read(myCirclesProvider.notifier).leave(circle.id);
          if (context.mounted) Navigator.pop(context);
        }
      },
      child: EmojiText(
        l10n.circlesLeaveButton,
        style: TextStyle(color: context.colors.danger),
      ),
    );
  }
}
