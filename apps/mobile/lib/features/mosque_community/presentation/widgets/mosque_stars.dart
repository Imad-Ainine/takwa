import 'package:flutter/material.dart';

import 'package:takwa/core/widgets/icon3d.dart';
import 'package:takwa/core/theme/app_theme.dart';

/// Read-only 5-star row used for mosque average ratings and reviews.
class MosqueStarsRow extends StatelessWidget {
  const MosqueStarsRow({
    super.key,
    required this.rating,
    this.size = 16,
  });

  /// Average rating (0–5); filled stars = rating rounded.
  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    final filled = rating.round().clamp(0, 5);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon3D(
            i <= filled ? Icons.star_rounded : Icons.star_border_rounded,
            size: size,
            color: i <= filled
                ? context.colors.goldText
                : Theme.of(context).hintColor,
          ),
      ],
    );
  }
}
