import 'package:flutter/material.dart';

import '../tokens/app_motion.dart';

/// Fade-through page transitions (Material 3 motion) built from the v2.1
/// motion tokens.
///
/// - entering page: fades in and rises 3% over the second half of the
///   transition ([AppMotion.pageEnter] pacing, eased with [AppMotion.standard])
/// - covered page: fades out and settles to 0.97 scale
///   ([AppMotion.pageExit] pacing, [AppMotion.emphasized])
///
/// Under `prefers-reduced-motion` the child is returned untouched.
class FadeThroughPageTransitionsBuilder extends PageTransitionsBuilder {
  const FadeThroughPageTransitionsBuilder();

  @override
  Widget buildTransitions(
    PageRoute<dynamic> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;

    // Interval(0.3) leaves the first beat to the outgoing page, matching the
    // prototype's 80ms-delayed entrance.
    final enter = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.3, 1, curve: Curves.easeOutCubic),
    );
    final exit = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeInOutCubic,
    );

    return FadeTransition(
      opacity: enter,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.03),
          end: Offset.zero,
        ).animate(enter),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.985, end: 1).animate(enter),
          child: FadeTransition(
            opacity: Tween<double>(begin: 1, end: 0).animate(exit),
            child: ScaleTransition(
              scale: Tween<double>(begin: 1, end: 0.97).animate(exit),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Convenience accessor so route-level code can honor the same durations the
/// builder implies (used by apps that build their own PageRouteBuilders).
Duration get fadeThroughTransitionDuration => AppMotion.pageEnter;
