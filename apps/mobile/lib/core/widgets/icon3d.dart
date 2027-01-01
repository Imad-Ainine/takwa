import 'package:flutter/material.dart';

/// Maps a Material [IconData] to its 3D artwork in `assets/icons3d/`.
///
/// Add an entry here when an icon gets generated art. An icon with no entry
/// falls back to the plain Material [Icon], so a missing entry is never a
/// blank space.
const Map<IconData, String> kIcon3dAssets = {
  Icons.arrow_forward_ios_rounded: 'assets/icons3d/arrow_forward_ios_rounded.png',
  Icons.delete_outline_rounded: 'assets/icons3d/delete_outline_rounded.png',
  Icons.info_outline_rounded: 'assets/icons3d/info_outline_rounded.png',
  Icons.wb_sunny_outlined: 'assets/icons3d/wb_sunny_outlined.png',
  Icons.check_circle_outline_rounded: 'assets/icons3d/check_circle_outline_rounded.png',
  Icons.chevron_right_rounded: 'assets/icons3d/chevron_right_rounded.png',
  Icons.event_busy_rounded: 'assets/icons3d/event_busy_rounded.png',
};

/// A 3D icon for a Material [IconData]. Drop-in for [Icon] at call sites:
/// [size] falls back to the ambient [IconTheme] size, as [Icon] does. [color]
/// is ignored for art that has its own colours.
class Icon3D extends StatelessWidget {
  const Icon3D(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  final IconData icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final asset = kIcon3dAssets[icon];
    final iconSize = size ?? IconTheme.of(context).size ?? 24;
    if (asset == null) {
      return Icon(icon, size: iconSize, color: color, semanticLabel: semanticLabel);
    }
    return Image.asset(
      asset,
      width: iconSize,
      height: iconSize,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
