import 'package:flutter/material.dart';

/// A full-colour SalahIcons 3D illustration (CC BY 4.0), loaded from
/// `assets/salah3d/<id>.png`.
///
/// Use it where an Islamic icon is meaningful. Unlike [Icon], the artwork is
/// a fixed-colour PNG, so [color] is accepted only so call sites can move over
/// from [Icon] without changes; it is not applied to the image. Pass [size] for
/// the square size, or leave it null to use the ambient [IconTheme] size, as
/// [Icon] does.
///
/// ```dart
/// Salah3DIcon('mosque', size: 24)
/// ```
class Salah3DIcon extends StatelessWidget {
  const Salah3DIcon(
    this.id, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  /// The icon's file name in `assets/salah3d/`, without the `.png` extension.
  final String id;

  final double? size;

  /// Ignored. The 3D artwork keeps its own colours.
  final Color? color;

  final String? semanticLabel;

  static String assetPath(String id) => 'assets/salah3d/$id.png';

  @override
  Widget build(BuildContext context) {
    final iconSize = size ?? IconTheme.of(context).size ?? 24;
    return Image.asset(
      assetPath(id),
      width: iconSize,
      height: iconSize,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
