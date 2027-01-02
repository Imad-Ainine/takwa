import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import '../../theme/context_extensions.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_radii.dart';

/// Which icon-derived tint an [IconWell] uses.
///
/// The tints are sampled from the SalahIcons 3D renders (see the icon-derived
/// ramp in `AppPalette`), so an icon always rests on a surface
/// from its own color family:
///
/// - [sage] — prayer / time
/// - [sand] — Quran / recitation
/// - [mint] — dhikr / charity
/// - [ivory] — qibla / utility
enum IconWellTint { sage, sand, mint, ivory }

/// Well side lengths. The size picks the corner radius too: chip sizes use
/// [AppRadius.md], feature/hero sizes [AppRadius.xl].
enum IconWellSize {
  s40(40, AppRadius.md),
  s48(48, AppRadius.md),
  s56(56, AppRadius.md),
  s64(64, AppRadius.xl),
  s72(72, AppRadius.xl);

  const IconWellSize(this.value, this.radius);
  final double value;
  final double radius;
}

/// The icon container of the Takwa Design System (v2.1).
///
/// Every generated 3D icon sits in one of these: a tinted gradient well with
/// a hairline border and an ambient glow, plus a tactile press (scale .94).
/// Usage:
///
/// ```dart
/// IconWell(
///   icon: IslamicGlyph('assets/salah3d/mosque.png', size: 32),
///   tint: IconWellTint.sage,
///   size: IconWellSize.s56,
///   onTap: () => goToPrayer(),
/// )
/// ```
class IconWell extends StatefulWidget {
  const IconWell({
    super.key,
    required this.icon,
    this.tint = IconWellTint.sage,
    this.size = IconWellSize.s48,
    this.onTap,
    this.semanticLabel,
  });

  /// The icon artwork (typically an [IslamicGlyph] / raster of the 3D set).
  final Widget icon;

  final IconWellTint tint;

  final IconWellSize size;

  /// When null the well is display-only and never scales on press.
  final VoidCallback? onTap;

  /// Required when [onTap] is set — the well becomes a button for screen
  /// readers.
  final String? semanticLabel;

  @override
  State<IconWell> createState() => _IconWellState();
}

class _IconWellState extends State<IconWell> {
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: AppMotion.fast,
    lowerBound: 0,
    upperBound: 1,
  );

  static const _pressedScale = 0.94;

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  void _setPressed(bool pressed) {
    if (widget.onTap == null || prefersReducedMotion(context)) return;
    pressed ? _press.forward() : _press.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shadows = context.shadows;
    final gradient = switch (widget.tint) {
      IconWellTint.sage => colors.iconWellSage,
      IconWellTint.sand => colors.iconWellSand,
      IconWellTint.mint => colors.iconWellMint,
      IconWellTint.ivory => colors.iconWellIvory,
    };
    final border = switch (widget.tint) {
      IconWellTint.sage => colors.iconWellBorderSage,
      IconWellTint.sand => colors.iconWellBorderSand,
      IconWellTint.mint => colors.iconWellBorderMint,
      IconWellTint.ivory => colors.iconWellBorderIvory,
    };
    final glow = switch (widget.tint) {
      IconWellTint.sage => shadows.iconWellGlowSage,
      IconWellTint.sand => shadows.iconWellGlowSand,
      IconWellTint.mint => shadows.iconWellGlowMint,
      IconWellTint.ivory => shadows.iconWellGlowIvory,
    };

    final well = DecoratedBox(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(widget.size.radius),
        border: Border.all(color: border, width: 1),
        boxShadow: glow,
      ),
      child: Padding(
        padding: EdgeInsets.all(widget.size.value * 0.22),
        child: FittedBox(
          fit: BoxFit.contain,
          child: widget.icon,
        ),
      ),
    );

    final scaled = AnimatedBuilder(
      animation: _press,
      builder: (_, child) => Transform.scale(
        scale: 1 - (1 - _pressedScale) * _press.value,
        child: child,
      ),
      child: well,
    );

    final size = SizedBox(
      width: widget.size.value,
      height: widget.size.value,
      child: Center(child: scaled),
    );

    if (widget.onTap == null) return size;

    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onTap,
        child: size,
      ),
    );
  }
}
