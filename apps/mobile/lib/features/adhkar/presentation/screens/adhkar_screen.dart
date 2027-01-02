import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:takwa/core/notifications/notification_category.dart';
import 'package:takwa/core/providers/adhkar_providers.dart';
import 'package:takwa/core/widgets/icon3d.dart';
import 'package:takwa/core/providers/database_providers.dart';
import 'package:takwa/features/settings/providers/user_preferences_provider.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/theme/ramadan_theme.dart';
import 'package:takwa/core/widgets/custom_leading_button.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/core/widgets/custom_time_picker.dart';
import 'package:takwa/core/widgets/islamic_glyph.dart';
import 'package:takwa/core/widgets/takwa_tappable.dart';
import 'package:takwa/features/adhkar/presentation/adhkar_labels.dart';
import 'package:takwa/features/adhkar/presentation/screens/_user_community_adhkar_views.dart';
import 'package:takwa/core/providers/favorites_providers.dart';
import 'package:takwa/core/routes/app_routes.dart';
import 'package:takwa/l10n/app_localizations.dart';
import 'package:takwa/core/widgets/emoji_text.dart';

class AdhkarScreen extends ConsumerStatefulWidget {
  final int initialCategoryIndex;

  const AdhkarScreen({super.key, this.initialCategoryIndex = 0});
  @override
  ConsumerState<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends ConsumerState<AdhkarScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entryCtrl;
  late final TabController _tabCtrl;
  static final _tabCount =
      AdhkarCategory.values.length + 2; // + mine + community

  List<(String, String)> _tabs(AppLocalizations l10n) => [
    ...adhkarTabs(l10n),
    ('✨', l10n.adhkarTabMine),
    ('🌍', l10n.adhkarTabCommunity),
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(
      initialIndex: widget.initialCategoryIndex,
      length: _tabCount,

      vsync: this,
    );
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();

    _tabCtrl.addListener(() {
      if (!_tabCtrl.indexIsChanging) {
        _entryCtrl.forward(from: 0);
      }
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _entryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isRamadan = ref.watch(ramadanModeProvider).value ?? false;
    final style = AdaptiveStyle(context, isRamadan);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: style.bg,
      body: Stack(
        children: [
          const Positioned.fill(
            child: CustomPatternBackground(pattern: BackgroundPattern.adhkar),
          ),
          Column(
            children: [
              _AdhkarTopBar(tabCtrl: _tabCtrl, tabs: _tabs(l10n)),
              Expanded(
                child: TabBarView(
                  controller: _tabCtrl,
                  children: [
                    ...AdhkarCategory.values.map(
                      (cat) => _AdhkarCategoryView(
                        category: cat,
                        entryCtrl: _entryCtrl,
                      ),
                    ),
                    _UserAdhkarTabView(entryCtrl: _entryCtrl),
                    _CommunityAdhkarTabView(entryCtrl: _entryCtrl),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
//  TOP BAR + TABS
// ─────────────────────────────────────────
class _AdhkarTopBar extends StatelessWidget {
  final TabController tabCtrl;
  final List<(String, String)> tabs;

  const _AdhkarTopBar({required this.tabCtrl, required this.tabs});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            context.colors.gold.withValues(alpha: 0.1),
            Colors.transparent,
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(
                children: [
                  const CustomLeadingButton(),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        EmojiText(
                          l10n.adhkarScreenTitle,
                          style: context.typography.headingMedium.copyWith(
                            fontSize: 22,
                            color: context.colors.gold,
                            fontWeight: FontWeight.w700,
                            shadows: [
                              Shadow(
                                color: context.colors.gold.withValues(
                                  alpha: 0.3,
                                ),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                        ),
                        EmojiText(
                          l10n.adhkarScreenSubtitle,
                          style: context.typography.caption.copyWith(
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          Navigator.of(
                            context,
                          ).pushNamed(Routes.favoriteAdhkar);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: context.colors.card,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(color: context.colors.border),
                          ),
                          child: const Center(
                            child: IslamicGlyph('❤️', size: 18),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Consumer(
                        builder: (context, ref, _) => _NotifSettingsButton(),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Tabs
            TabBar(
              // 1. Removes the ink ripple on click
              splashFactory: NoSplash.splashFactory,
              // 2. Removes the grey circle highlight on long press
              overlayColor: WidgetStateProperty.all(Colors.transparent),
              // 3. Optional: Remove indicator padding if it causes overflow
              controller: tabCtrl,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              dividerColor: Colors.transparent,
              indicator: BoxDecoration(
                gradient: LinearGradient(
                  colors: [context.colors.gold, context.colors.teal],
                ),
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorPadding: const EdgeInsets.symmetric(
                vertical: 6,
                horizontal: 0,
              ),
              labelStyle: context.typography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: context.typography.bodySmall,
              labelColor: context.colors.night,
              unselectedLabelColor: context.colors.textSecondary,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              tabs: tabs
                  .map((t) => Tab(text: '${t.$1} ${t.$2}', height: 36))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
//  CATEGORY VIEW
// ─────────────────────────────────────────
class _AdhkarCategoryView extends ConsumerStatefulWidget {
  final AdhkarCategory category;
  final AnimationController entryCtrl;

  const _AdhkarCategoryView({required this.category, required this.entryCtrl});

  @override
  ConsumerState<_AdhkarCategoryView> createState() =>
      _AdhkarCategoryViewState();
}

class _AdhkarCategoryViewState extends ConsumerState<_AdhkarCategoryView>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final items = kAdhkarData[widget.category] ?? [];
    final progress = ref.watch(adhkarProgressProvider(widget.category));
    final doneCount = progress.values.where((v) => v >= 1).length;

    return Column(
      children: [
        // Progress header
        _CategoryProgressBar(
          total: items.length,
          done: doneCount,
          category: widget.category,
          onReset: () => ref
              .read(adhkarProgressProvider(widget.category).notifier)
              .reset(),
        ),

        // List
        Expanded(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final delay = (i * 0.05).clamp(0.0, 0.5);
              return FadeTransition(
                opacity: Tween<double>(begin: 0, end: 1).animate(
                  CurvedAnimation(
                    parent: widget.entryCtrl,
                    curve: Interval(
                      delay,
                      (delay + 0.4).clamp(0, 1),
                      curve: Curves.easeOut,
                    ),
                  ),
                ),
                child: SlideTransition(
                  position:
                      Tween<Offset>(
                        begin: const Offset(0, 0.08),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(
                          parent: widget.entryCtrl,
                          curve: Interval(
                            delay,
                            (delay + 0.4).clamp(0, 1),
                            curve: Curves.easeOutCubic,
                          ),
                        ),
                      ),
                  child: _DhikrCard(
                    dhikr: items[i],
                    category: widget.category,
                    index: i,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────
//  PROGRESS HEADER
// ─────────────────────────────────────────
class _CategoryProgressBar extends StatelessWidget {
  final int total, done;
  final AdhkarCategory category;
  final VoidCallback onReset;

  const _CategoryProgressBar({
    required this.total,
    required this.done,
    required this.category,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pct = total > 0 ? done / total : 0.0;
    final isDone = done >= total;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDone
            ? context.colors.success.withValues(alpha: 0.1)
            : context.colors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDone
              ? context.colors.success.withValues(alpha: 0.3)
              : context.colors.border,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              EmojiText(
                isDone
                    ? l10n.adhkarProgressComplete
                    : l10n.adhkarProgressCount(
                        done.toString(),
                        total.toString(),
                      ),
                style: context.typography.bodySmall.copyWith(
                  color: isDone
                      ? context.colors.success
                      : context.colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (done > 0)
                TakwaTappable(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onReset();
                  },
                  // A text link inline with the count label above via
                  // Spacer(), not a boxed control — keep its current
                  // footprint rather than forcing the 48dp floor.
                  minTapSize: null,
                  child: EmojiText(
                    l10n.adhkarResetButton,
                    style: context.typography.caption.copyWith(
                      color: context.colors.textDim,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Stack(
              children: [
                Container(height: 5, color: context.colors.border),
                AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 400),
                  widthFactor: pct,
                  child: Container(
                    height: 5,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDone
                            ? [context.colors.success, context.colors.teal]
                            : [context.colors.gold, context.colors.teal],
                      ),
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [
                        BoxShadow(
                          color:
                              (isDone
                                      ? context.colors.success
                                      : context.colors.gold)
                                  .withValues(alpha: 0.4),
                          blurRadius: 6,
                        ),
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
}

// ─────────────────────────────────────────
//  DHIKR CARD
// ─────────────────────────────────────────
class _DhikrCard extends ConsumerStatefulWidget {
  final DhikrItem dhikr;
  final AdhkarCategory category;
  final int index;

  const _DhikrCard({
    required this.dhikr,
    required this.category,
    required this.index,
  });

  @override
  ConsumerState<_DhikrCard> createState() => _DhikrCardState();
}

class _DhikrCardState extends ConsumerState<_DhikrCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _tapCtrl;
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _tapCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
  }

  @override
  void dispose() {
    _tapCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final progress = ref.watch(adhkarProgressProvider(widget.category));
    final count = progress[widget.index] ?? 0;
    final isDone = count >= widget.dhikr.count;
    final remaining = (widget.dhikr.count - count).clamp(0, widget.dhikr.count);

    return GestureDetector(
      onTap: () {
        if (isDone) return;
        HapticFeedback.selectionClick();
        _tapCtrl.forward(from: 0).then((_) => _tapCtrl.reverse());
        ref
            .read(adhkarProgressProvider(widget.category).notifier)
            .increment(widget.index, widget.dhikr.count);
      },
      onLongPress: () {
        HapticFeedback.mediumImpact();
        setState(() => _expanded = !_expanded);
      },
      child: ScaleTransition(
        scale: Tween<double>(
          begin: 1,
          end: 0.96,
        ).animate(CurvedAnimation(parent: _tapCtrl, curve: Curves.easeOut)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            gradient: isDone
                ? LinearGradient(
                    colors: [
                      context.colors.success.withValues(alpha: 0.08),
                      context.colors.teal.withValues(alpha: 0.05),
                    ],
                  )
                : null,
            color: isDone ? null : context.colors.card,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: isDone
                  ? context.colors.success.withValues(alpha: 0.3)
                  : context.colors.border,
              width: isDone ? 1.5 : 1,
            ),
            boxShadow: isDone
                ? [
                    BoxShadow(
                      color: context.colors.success.withValues(alpha: 0.1),
                      blurRadius: 10,
                    ),
                  ]
                : null,
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // النص العربي
                    EmojiText(
                      widget.dhikr.arabic,
                      textAlign: TextAlign.center,
                      style: context.typography.headingMedium.copyWith(
                        fontSize: 20,
                        color: isDone
                            ? context.colors.success.withValues(alpha: 0.8)
                            : context.colors.textPrimary,
                        height: 2.0,
                      ),
                    ),

                    // الفضل (عند التوسع)
                    AnimatedCrossFade(
                      duration: const Duration(milliseconds: 250),
                      crossFadeState: _expanded
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      firstChild: const SizedBox.shrink(),
                      secondChild: Column(
                        children: [
                          if (widget.dhikr.transliteration != null) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Container(
                              height: 1,
                              color: context.colors.border,
                              margin: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            EmojiText(
                              widget.dhikr.transliteration!,
                              textAlign: TextAlign.center,
                              style: context.typography.caption.copyWith(
                                color: context.colors.textSecondary,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                          if (widget.dhikr.fadl != null) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: context.colors.gold.withValues(
                                  alpha: 0.1,
                                ),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: context.colors.gold.withValues(
                                    alpha: 0.15,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const IslamicGlyph('✨', size: 12),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: EmojiText(
                                      widget.dhikr.fadl!,
                                      style: context.typography.caption
                                          .copyWith(color: context.colors.gold),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (widget.dhikr.source != null) ...[
                            const SizedBox(height: 6),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: EmojiText(
                                '— ${widget.dhikr.source}',
                                style: context.typography.caption.copyWith(
                                  color: context.colors.textDim,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    // الشريط السفلي
                    Row(
                      children: [
                        // عداد
                        if (!isDone) ...[
                          _CounterBubble(
                            current: count,
                            total: widget.dhikr.count,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          EmojiText(
                            l10n.adhkarRemainingCount(remaining.toString()),
                            style: context.typography.caption.copyWith(
                              color: context.colors.textDim,
                            ),
                          ),
                        ] else ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: context.colors.success.withValues(
                                alpha: 0.15,
                              ),
                              borderRadius: BorderRadius.circular(AppRadius.xl),
                              border: Border.all(
                                color: context.colors.success.withValues(
                                  alpha: 0.3,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon3D(Icons.check_rounded,
                                  size: 14,
                                  color: context.colors.success,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                EmojiText(
                                  l10n.adhkarCompletedCount(
                                    widget.dhikr.count.toString(),
                                  ),
                                  style: context.typography.bodySmall.copyWith(
                                    color: context.colors.success,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const Spacer(),

                        Consumer(
                          builder: (context, ref, _) {
                            final favs = ref.watch(favoriteAdhkarProvider);
                            final isFav = favs.contains(widget.dhikr.id);
                            return GestureDetector(
                              onTap: () {
                                HapticFeedback.lightImpact();
                                ref
                                    .read(favoriteAdhkarProvider.notifier)
                                    .toggle(widget.dhikr.id);
                              },
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 200),
                                child: Icon3D(
                                  isFav
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  key: ValueKey(isFav),
                                  color: isFav
                                      ? Colors.red.shade400
                                      : context.colors.textSecondary,
                                  size: 20,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: AppSpacing.md),

                        // expand hint
                        EmojiText(
                          _expanded ? l10n.adhkarHideFadl : l10n.adhkarShowFadl,
                          style: context.typography.caption.copyWith(
                            color: context.colors.textDim,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        AnimatedRotation(
                          turns: _expanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 250),
                          child: const Icon3D(Icons.expand_more_rounded,
                            size: 16,
                            color: context.colors.textDim,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // شريط تقدم أسفل البطاقة
              if (!isDone)
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(15),
                  ),
                  child: AnimatedFractionallySizedBox(
                    duration: const Duration(milliseconds: 300),
                    alignment: AlignmentDirectional.centerEnd,
                    widthFactor: widget.dhikr.count > 0
                        ? count / widget.dhikr.count
                        : 0,
                    child: Container(
                      height: 3,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [context.colors.gold, context.colors.teal],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── فقاعة العداد ──
class _CounterBubble extends StatelessWidget {
  final int current, total;
  const _CounterBubble({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: context.colors.gold.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: context.colors.gold.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          EmojiText(
            '$current',
            style: context.typography.bodyMedium.copyWith(
              color: context.colors.gold,
              fontWeight: FontWeight.w700,
            ),
          ),
          EmojiText(
            ' / $total',
            style: context.typography.caption.copyWith(
              color: context.colors.textDim,
            ),
          ),
        ],
      ),
    );
  }
}

// ── زر إعدادات الإشعارات ──
class _NotifSettingsButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsAsync = ref.watch(userPreferencesProvider);
    final enabled = prefsAsync.valueOrNull?.adhkarNotifEnabled ?? true;
    return GestureDetector(
      onTap: () => _showNotifSettings(context, ref),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: enabled
              ? context.colors.gold.withValues(alpha: 0.1)
              : context.colors.card,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: enabled
                ? context.colors.gold.withValues(alpha: 0.3)
                : context.colors.border,
          ),
        ),
        child: Center(
          child: EmojiText(
            enabled ? '🔔' : '🔕',
            style: const TextStyle(fontSize: 18),
          ),
        ),
      ),
    );
  }

  void _showNotifSettings(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      backgroundColor: context.colors.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _AdhkarNotifSheet(),
    );
  }
}

// ─────────────────────────────────────────
//  NOTIFICATION SETTINGS SHEET
// ─────────────────────────────────────────
class _AdhkarNotifSheet extends ConsumerWidget {
  const _AdhkarNotifSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final prefsAsync = ref.watch(userPreferencesProvider);
    final prefs = prefsAsync.valueOrNull;
    final enabled = prefs?.adhkarNotifEnabled ?? true;
    final morningTime =
        prefs?.morningAdhkarTime ?? const TimeOfDay(hour: 6, minute: 30);
    final eveningTime =
        prefs?.eveningAdhkarTime ?? const TimeOfDay(hour: 17, minute: 0);
    final sleepTime =
        prefs?.sleepAdhkarTime ?? const TimeOfDay(hour: 22, minute: 0);
    final morningOn = prefs?.morningAdhkarReminder ?? true;
    final eveningOn = prefs?.eveningAdhkarReminder ?? true;
    final sleepOn = prefs?.sleepAdhkarReminder ?? true;
    final afterFajr = prefs?.afterFajrAdhkar ?? true;
    final afterAsr = prefs?.afterAsrAdhkar ?? true;
    final delayMins = prefs?.adhkarAfterPrayerMinutes ?? 15;

    return Container(
      decoration: BoxDecoration(
        color: context.colors.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                color: context.colors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                EmojiText(
                  l10n.adhkarNotifSettingsTitle,
                  style: context.typography.headingMedium.copyWith(
                    fontSize: 18,
                    color: context.colors.gold,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Switch(
                  value: enabled,
                  onChanged: (v) {
                    ref
                        .read(userPreferencesProvider.notifier)
                        .updatePref('adhkar_notif_enabled', v);
                    // Immediately cancel all adhkar notifications when disabled
                    if (!v) AdhkarNotificationService.cancelAll();
                  },
                  activeThumbColor: context.colors.gold,
                  activeTrackColor: context.colors.gold.withValues(alpha: 0.3),
                  inactiveTrackColor: context.colors.border,
                  inactiveThumbColor: context.colors.textDim,
                ),
              ],
            ),
          ),
          const Divider(height: 20),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 250),
            crossFadeState: enabled
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Row(
                children: [
                  const IslamicGlyph('🔕', size: 20),
                  const SizedBox(width: 10),
                  EmojiText(
                    l10n.adhkarNotifDisabled,
                    style: context.typography.bodyMedium.copyWith(
                      color: context.colors.textDim,
                    ),
                  ),
                ],
              ),
            ),
            secondChild: ListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              children: [
                _NotifSectionLabel(l10n.adhkarNotifDailySection),
                _AdhkarReminderRow(
                  icon: '🌅',
                  label: l10n.adhkarNotifMorningLabel,
                  on: morningOn,
                  onToggle: (v) => _update(ref, 'morning_adhkar_reminder', v),
                  time: afterFajr ? null : morningTime,
                  anchoredHint: afterFajr
                      ? l10n.adhkarNotifAfterPrayerHint(delayMins)
                      : null,
                  onTimeTap: () => _pickTimeAndSave(
                    context,
                    ref,
                    'morning_adhkar_time',
                    morningTime,
                  ),
                ),
                _AdhkarReminderRow(
                  icon: '🌆',
                  label: l10n.adhkarNotifEveningLabel,
                  on: eveningOn,
                  onToggle: (v) => _update(ref, 'evening_adhkar_reminder', v),
                  time: afterAsr ? null : eveningTime,
                  anchoredHint: afterAsr
                      ? l10n.adhkarNotifAfterPrayerHint(delayMins)
                      : null,
                  onTimeTap: () => _pickTimeAndSave(
                    context,
                    ref,
                    'evening_adhkar_time',
                    eveningTime,
                  ),
                ),
                _AdhkarReminderRow(
                  icon: '🌙',
                  label: l10n.adhkarNotifSleepLabel,
                  on: sleepOn,
                  onToggle: (v) => _update(ref, 'sleep_adhkar_reminder', v),
                  time: sleepTime,
                  onTimeTap: () => _pickTimeAndSave(
                    context,
                    ref,
                    'sleep_adhkar_time',
                    sleepTime,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _NotifSectionLabel(l10n.adhkarNotifPrayerSection),
                _ToggleRow(
                  icon: '🕌',
                  label: l10n.adhkarNotifAfterFajrLabel,
                  value: afterFajr,
                  onChanged: (v) => _update(ref, 'after_fajr_adhkar', v),
                ),
                _ToggleRow(
                  icon: '🕌',
                  label: l10n.adhkarNotifAfterAsrLabel,
                  value: afterAsr,
                  onChanged: (v) => _update(ref, 'after_asr_adhkar', v),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      const IslamicGlyph('⏱', size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: EmojiText(
                          l10n.adhkarNotifDelayLabel,
                          style: context.typography.bodyMedium.copyWith(
                            color: context.colors.textPrimary,
                          ),
                        ),
                      ),
                      _TimeChip(
                        text: l10n.adhkarNotifDelayMinutes(delayMins),
                        onTap: () => _pickDelay(context, ref, delayMins),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: EmojiText(
                    l10n.adhkarNotifAnchorNote,
                    style: context.typography.bodySmall.copyWith(
                      color: context.colors.textDim,
                      height: 1.5,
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

  /// Adhkar pref writes reschedule the adhkar alarms only — `all` would tear
  /// down and rebuild the prayer horizon on every toggle.
  void _update(WidgetRef ref, String key, dynamic value) => ref
      .read(userPreferencesProvider.notifier)
      .updatePref(key, value, category: NotificationCategory.adhkar);

  Future<void> _pickTimeAndSave(
    BuildContext context,
    WidgetRef ref,
    String key,
    TimeOfDay current,
  ) async {
    final t = await showCustomTimePicker(
      context: context,
      initialTime: current,
    );
    if (t == null) return;
    _update(
      ref,
      key,
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}',
    );
  }

  Future<void> _pickDelay(
    BuildContext context,
    WidgetRef ref,
    int current,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final chosen = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: EmojiText(l10n.adhkarNotifDelayLabel),
        children: [
          for (final mins in const [5, 10, 15, 20, 30])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, mins),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: EmojiText(
                  l10n.adhkarNotifDelayMinutes(mins),
                  style: TextStyle(
                    fontWeight: mins == current
                        ? FontWeight.w700
                        : FontWeight.w400,
                    color: mins == current ? ctx.colors.gold : null,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    if (chosen != null) _update(ref, 'adhkar_after_prayer_minutes', chosen);
  }
}

class _NotifSectionLabel extends StatelessWidget {
  final String text;
  const _NotifSectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: EmojiText(
      text,
      style: context.typography.bodySmall.copyWith(
        color: context.colors.gold,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _TimeChip extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const _TimeChip({required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: context.colors.gold.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: context.colors.gold.withValues(alpha: 0.25)),
      ),
      child: EmojiText(
        text,
        style: context.typography.bodyLarge.copyWith(
          color: context.colors.gold,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

/// One adhkar reminder: its switch, then either the clock time it fires on or
/// the after-prayer hint that replaced that clock.
class _AdhkarReminderRow extends StatelessWidget {
  final String icon, label;
  final bool on;
  final void Function(bool) onToggle;
  final TimeOfDay? time;
  final String? anchoredHint;
  final VoidCallback onTimeTap;

  const _AdhkarReminderRow({
    required this.icon,
    required this.label,
    required this.on,
    required this.onToggle,
    required this.onTimeTap,
    this.time,
    this.anchoredHint,
  });

  @override
  Widget build(BuildContext context) {
    final trailing = anchoredHint != null
        ? EmojiText(
            anchoredHint!,
            style: context.typography.bodySmall.copyWith(
              color: context.colors.textDim,
            ),
            textAlign: TextAlign.end,
          )
        : time == null
        ? const SizedBox.shrink()
        : _TimeChip(
            text:
                '${time!.hour.toString().padLeft(2, '0')}:${time!.minute.toString().padLeft(2, '0')}',
            onTap: onTimeTap,
          );
    return Opacity(
      // A switched-off reminder still shows where it would fire, dimmed.
      opacity: on ? 1 : 0.45,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            IslamicGlyph(icon, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: EmojiText(
                label,
                style: context.typography.bodyMedium.copyWith(
                  color: context.colors.textPrimary,
                ),
              ),
            ),
            trailing,
            Switch(
              value: on,
              onChanged: onToggle,
              activeThumbColor: context.colors.teal,
              activeTrackColor: context.colors.teal.withValues(alpha: 0.3),
              inactiveTrackColor: context.colors.border,
              inactiveThumbColor: context.colors.textDim,
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String icon, label;
  final bool value;
  final void Function(bool) onChanged;

  const _ToggleRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        IslamicGlyph(icon, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: EmojiText(
            label,
            style: context.typography.bodyMedium.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: context.colors.teal,
          activeTrackColor: context.colors.teal.withValues(alpha: 0.3),
          inactiveTrackColor: context.colors.border,
          inactiveThumbColor: context.colors.textDim,
        ),
      ],
    ),
  );
}

class _UserAdhkarTabView extends StatelessWidget {
  final AnimationController entryCtrl;
  const _UserAdhkarTabView({required this.entryCtrl});

  @override
  Widget build(BuildContext context) => UserAdhkarTabView(entryCtrl: entryCtrl);
}

class _CommunityAdhkarTabView extends StatelessWidget {
  final AnimationController entryCtrl;
  const _CommunityAdhkarTabView({required this.entryCtrl});

  @override
  Widget build(BuildContext context) =>
      CommunityAdhkarTabView(entryCtrl: entryCtrl);
}
