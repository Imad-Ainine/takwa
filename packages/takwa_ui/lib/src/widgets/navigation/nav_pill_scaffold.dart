import 'package:flutter/material.dart';

import '../../theme/context_extensions.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_spacing.dart';

/// One destination of a [NavPillScaffold].
class NavPillItem {
  const NavPillItem({required this.icon, required this.label});

  /// Destination artwork — typically an [IconWell] or a 3D glyph.
  final Widget icon;

  /// Short label shown under the icon.
  final String label;
}

/// Bottom navigation with a spring-loaded pill behind the active tab.
///
/// The pill slides between tabs over [AppMotion.navSlide] with the tactile
/// curve, the active icon lifts and scales to 1.18, and labels pick up the
/// icon-matched action color. Under `prefers-reduced-motion` everything snaps
/// instantly.
class NavPillScaffold extends StatelessWidget {
  const NavPillScaffold({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    required this.body,
    this.height = 64,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      0,
      AppSpacing.lg,
      AppSpacing.md,
    ),
  });

  final List<NavPillItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final Widget body;
  final double height;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typography = context.typography;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final radius = BorderRadius.circular(24);

    return Column(
      children: [
        Expanded(child: body),
        SafeArea(
          top: false,
          child: Padding(
            padding: padding,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.card.withValues(alpha: 0.95),
                borderRadius: radius,
                border: Border.all(color: colors.border),
                boxShadow: context.shadows.card,
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final innerWidth = constraints.maxWidth - AppSpacing.lg * 2;
                    final itemWidth = innerWidth / items.length;
                    final pillLeft = AppSpacing.lg + currentIndex * itemWidth;
                    final duration = reduced ? Duration.zero : AppMotion.navSlide;

                    return SizedBox(
                      height: height,
                      child: Stack(
                        children: [
                          AnimatedPositioned(
                            duration: duration,
                            curve: AppMotion.tactile,
                            left: pillLeft,
                            top: 6,
                            width: itemWidth,
                            height: height - 12,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.primaryAction.withValues(
                                  alpha: 0.14,
                                ),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: colors.primaryAction.withValues(
                                    alpha: 0.35,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              for (final (index, item) in items.indexed)
                                Expanded(
                                  child: _NavPillTab(
                                    item: item,
                                    active: index == currentIndex,
                                    reduced: reduced,
                                    labelStyle: typography.caption,
                                    onTap: () => onTap(index),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NavPillTab extends StatelessWidget {
  const _NavPillTab({
    required this.item,
    required this.active,
    required this.reduced,
    required this.labelStyle,
    required this.onTap,
  });

  final NavPillItem item;
  final bool active;
  final bool reduced;
  final TextStyle labelStyle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = active ? colors.primaryAction : colors.textDim;

    return Semantics(
      label: item.label,
      button: true,
      selected: active,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: active ? 1.18 : 1.0,
              duration: reduced ? Duration.zero : AppMotion.base,
              curve: AppMotion.tactile,
              child: IconTheme(
                data: IconThemeData(color: foreground, size: 26),
                child: item.icon,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              item.label,
              style: labelStyle.copyWith(
                color: foreground,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
