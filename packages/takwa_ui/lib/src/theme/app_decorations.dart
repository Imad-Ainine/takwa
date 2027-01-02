import 'package:flutter/material.dart';
import '../tokens/app_radii.dart';
import 'app_colors.dart';

/// Semantic shadows for elevation and warm glowing accents.
@immutable
class AppShadowsExtension extends ThemeExtension<AppShadowsExtension> {
  final List<BoxShadow> card;
  final List<BoxShadow> goldGlow;
  final List<BoxShadow> tealGlow;

  /// Ambient glows for the icon-derived [IconWell] tints (v2.1).
  final List<BoxShadow> iconWellGlowSage;
  final List<BoxShadow> iconWellGlowSand;
  final List<BoxShadow> iconWellGlowMint;
  final List<BoxShadow> iconWellGlowIvory;

  const AppShadowsExtension({
    required this.card,
    required this.goldGlow,
    required this.tealGlow,
    this.iconWellGlowSage = const [
      BoxShadow(color: Color(0x6689AF95), blurRadius: 18, spreadRadius: -6, offset: Offset(0, 6)),
    ],
    this.iconWellGlowSand = const [
      BoxShadow(color: Color(0x66E8C79A), blurRadius: 18, spreadRadius: -6, offset: Offset(0, 6)),
    ],
    this.iconWellGlowMint = const [
      BoxShadow(color: Color(0x51C5E5CC), blurRadius: 18, spreadRadius: -6, offset: Offset(0, 6)),
    ],
    this.iconWellGlowIvory = const [
      BoxShadow(color: Color(0x3DF8F6F0), blurRadius: 18, spreadRadius: -6, offset: Offset(0, 6)),
    ],
  });

  @override
  AppShadowsExtension copyWith({
    List<BoxShadow>? card,
    List<BoxShadow>? goldGlow,
    List<BoxShadow>? tealGlow,
    List<BoxShadow>? iconWellGlowSage,
    List<BoxShadow>? iconWellGlowSand,
    List<BoxShadow>? iconWellGlowMint,
    List<BoxShadow>? iconWellGlowIvory,
  }) => AppShadowsExtension(
    card: card ?? this.card,
    goldGlow: goldGlow ?? this.goldGlow,
    tealGlow: tealGlow ?? this.tealGlow,
    iconWellGlowSage: iconWellGlowSage ?? this.iconWellGlowSage,
    iconWellGlowSand: iconWellGlowSand ?? this.iconWellGlowSand,
    iconWellGlowMint: iconWellGlowMint ?? this.iconWellGlowMint,
    iconWellGlowIvory: iconWellGlowIvory ?? this.iconWellGlowIvory,
  );

  @override
  ThemeExtension<AppShadowsExtension> lerp(
    ThemeExtension<AppShadowsExtension>? other,
    double t,
  ) {
    if (other is! AppShadowsExtension) return this;
    return AppShadowsExtension(
      card: _lerpShadowList(card, other.card, t),
      goldGlow: _lerpShadowList(goldGlow, other.goldGlow, t),
      tealGlow: _lerpShadowList(tealGlow, other.tealGlow, t),
      iconWellGlowSage: _lerpShadowList(
        iconWellGlowSage,
        other.iconWellGlowSage,
        t,
      ),
      iconWellGlowSand: _lerpShadowList(
        iconWellGlowSand,
        other.iconWellGlowSand,
        t,
      ),
      iconWellGlowMint: _lerpShadowList(
        iconWellGlowMint,
        other.iconWellGlowMint,
        t,
      ),
      iconWellGlowIvory: _lerpShadowList(
        iconWellGlowIvory,
        other.iconWellGlowIvory,
        t,
      ),
    );
  }

  static List<BoxShadow> _lerpShadowList(
    List<BoxShadow> a,
    List<BoxShadow> b,
    double t,
  ) {
    final len = a.length < b.length ? a.length : b.length;
    return [for (var i = 0; i < len; i++) BoxShadow.lerp(a[i], b[i], t)!];
  }

  static AppShadowsExtension fromColors(AppColorsExtension colors) {
    final isLight = colors.background.computeLuminance() > 0.5;
    return AppShadowsExtension(
      card: [
        BoxShadow(
          color: isLight
              ? Colors.black.withValues(alpha: 0.05)
              : Colors.black.withValues(alpha: 0.3),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ],
      goldGlow: [
        BoxShadow(
          color: colors.gold.withValues(alpha: isLight ? 0.15 : 0.25),
          blurRadius: 20,
          spreadRadius: 0,
        ),
      ],
      tealGlow: [
        BoxShadow(
          color: colors.teal.withValues(alpha: isLight ? 0.1 : 0.2),
          blurRadius: 16,
        ),
      ],
      iconWellGlowSage: [
        BoxShadow(
          color: colors.iconSage.withValues(alpha: isLight ? 0.30 : 0.40),
          blurRadius: 18,
          spreadRadius: -6,
          offset: const Offset(0, 6),
        ),
      ],
      iconWellGlowSand: [
        BoxShadow(
          color: colors.iconSandSoft.withValues(alpha: isLight ? 0.28 : 0.38),
          blurRadius: 18,
          spreadRadius: -6,
          offset: const Offset(0, 6),
        ),
      ],
      iconWellGlowMint: [
        BoxShadow(
          color: colors.iconMint.withValues(alpha: isLight ? 0.22 : 0.32),
          blurRadius: 18,
          spreadRadius: -6,
          offset: const Offset(0, 6),
        ),
      ],
      iconWellGlowIvory: [
        BoxShadow(
          color: colors.iconIvory.withValues(alpha: isLight ? 0.16 : 0.22),
          blurRadius: 18,
          spreadRadius: -6,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }
}

/// Semantic box decorations for cards, rows, and backgrounds.
@immutable
class AppDecorationsExtension extends ThemeExtension<AppDecorationsExtension> {
  final BoxDecoration card;
  final BoxDecoration goldCard;
  final BoxDecoration tealCard;
  final BoxDecoration successRow;
  final BoxDecoration dangerRow;
  final BoxDecoration appBackground;

  const AppDecorationsExtension({
    required this.card,
    required this.goldCard,
    required this.tealCard,
    required this.successRow,
    required this.dangerRow,
    required this.appBackground,
  });

  @override
  AppDecorationsExtension copyWith({
    BoxDecoration? card,
    BoxDecoration? goldCard,
    BoxDecoration? tealCard,
    BoxDecoration? successRow,
    BoxDecoration? dangerRow,
    BoxDecoration? appBackground,
  }) => AppDecorationsExtension(
    card: card ?? this.card,
    goldCard: goldCard ?? this.goldCard,
    tealCard: tealCard ?? this.tealCard,
    successRow: successRow ?? this.successRow,
    dangerRow: dangerRow ?? this.dangerRow,
    appBackground: appBackground ?? this.appBackground,
  );

  @override
  ThemeExtension<AppDecorationsExtension> lerp(
    ThemeExtension<AppDecorationsExtension>? other,
    double t,
  ) {
    if (other is! AppDecorationsExtension) return this;
    return AppDecorationsExtension(
      card: BoxDecoration.lerp(card, other.card, t)!,
      goldCard: BoxDecoration.lerp(goldCard, other.goldCard, t)!,
      tealCard: BoxDecoration.lerp(tealCard, other.tealCard, t)!,
      successRow: BoxDecoration.lerp(successRow, other.successRow, t)!,
      dangerRow: BoxDecoration.lerp(dangerRow, other.dangerRow, t)!,
      appBackground: BoxDecoration.lerp(appBackground, other.appBackground, t)!,
    );
  }

  static AppDecorationsExtension fromColors(
    AppColorsExtension colors,
    AppShadowsExtension shadows,
  ) {
    return AppDecorationsExtension(
      card: BoxDecoration(
        color: colors.card,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.border),
      ),
      goldCard: BoxDecoration(
        gradient: colors.cardGradient,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.gold.withValues(alpha: 0.2)),
        boxShadow: shadows.goldGlow,
      ),
      tealCard: BoxDecoration(
        color: colors.card,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.teal.withValues(alpha: 0.25)),
      ),
      successRow: BoxDecoration(
        color: colors.successDim,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.success.withValues(alpha: 0.25)),
      ),
      dangerRow: BoxDecoration(
        color: colors.dangerDim,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.danger.withValues(alpha: 0.2)),
      ),
      appBackground: BoxDecoration(gradient: colors.backgroundGradient),
    );
  }
}
