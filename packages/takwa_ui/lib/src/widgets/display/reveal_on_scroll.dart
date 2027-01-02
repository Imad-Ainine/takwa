import 'dart:async';

import 'package:flutter/material.dart';

import '../../tokens/app_motion.dart';

/// Fades and rises its [child] the first time it scrolls into view.
///
/// The scroll-reveal half of the v2.1 motion vocabulary: 24px rise + fade over
/// [AppMotion.reveal], staggered [AppMotion.stagger] per [index]. Under
/// `prefers-reduced-motion` the child is shown immediately, fully opaque.
///
/// ```dart
/// ListView(children: [
///   for (final (i, item) in items.indexed)
///     RevealOnScroll(index: i, child: Card(child: item)),
/// ])
/// ```
class RevealOnScroll extends StatefulWidget {
  const RevealOnScroll({
    super.key,
    required this.child,
    this.index = 0,
    this.offset = 24,
  });

  final Widget child;

  /// Position among revealed siblings; the delay is `index * AppMotion.stagger`.
  final int index;

  /// Rise distance in logical pixels.
  final double offset;

  @override
  State<RevealOnScroll> createState() => _RevealOnScrollState();
}

class _RevealOnScrollState extends State<RevealOnScroll> {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.reveal,
  );

  bool _revealed = false;
  bool _reduced = false;
  Timer? _delay;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _reduced = MediaQuery.disableAnimationsOf(context);
      _checkVisibility();
    });
  }

  @override
  void dispose() {
    _delay?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _checkVisibility() {
    if (_revealed || !mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return;

    final viewportHeight = MediaQuery.sizeOf(context).height;
    final topLeft = box.localToGlobal(Offset.zero);
    final visible =
        topLeft.dy < viewportHeight - 8 && topLeft.dy + box.size.height > 8;

    if (!visible) return;
    _revealed = true;
    if (_reduced) {
      _controller.value = 1;
      return;
    }
    _delay?.cancel();
    _delay = Timer(
      Duration(
        milliseconds: widget.index * AppMotion.stagger.inMilliseconds,
      ),
      () {
        if (mounted) _controller.forward();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      // Scroll notifications bubble up from every ancestor scrollable, so a
      // reveal inside a nested list still triggers on the outer scroll.
      onNotification: (_) {
        if (!_revealed) _checkVisibility();
        return false;
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, child) => Opacity(
          opacity: _controller.value,
          child: Transform.translate(
            offset: Offset(0, widget.offset * (1 - _controller.value)),
            child: child,
          ),
        ),
        child: widget.child,
      ),
    );
  }
}
