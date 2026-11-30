import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:liquid_swipe/Provider/LiquidProvider.dart';
import 'package:liquid_swipe/liquid_swipe.dart';
import 'package:provider/provider.dart';

/// How far a page's layers are from their resting position, from -1 to 1.
///
/// The active page moves from 0 towards the swipe direction. The incoming page
/// starts on the opposite side and reaches 0 when the swipe is complete.
double swipeShift({
  required int pageIndex,
  required int activeIndex,
  required int nextIndex,
  required SlideDirection direction,
  required double progress,
}) {
  final side = switch (direction) {
    SlideDirection.rightToLeft => 1.0,
    SlideDirection.leftToRight => -1.0,
    SlideDirection.none => 0.0,
  };

  // Check the active page first. When a swipe is cancelled, LiquidSwipe sets
  // the next page to the active page, and both copies have to move together.
  if (pageIndex == activeIndex) return -side * progress;
  if (pageIndex == nextIndex) return side * (1 - progress);
  return 0;
}

/// Moves [child] sideways as the user swipes between pages.
///
/// Layers with a higher [depth] move further, so they look closer. This must
/// be used on a page inside [LiquidSwipe]. It reads LiquidSwipe's own state
/// because `slidePercentCallback` doesn't report the swipe direction.
class ParallaxLayer extends StatelessWidget {
  /// The widest screen used to work out how far layers move.
  static const double maxWidth = 600;

  final int pageIndex;

  /// The furthest this layer moves, as a fraction of the screen width.
  final double depth;
  final Widget child;

  const ParallaxLayer({
    super.key,
    required this.pageIndex,
    required this.depth,
    required this.child,
  });

  /// The furthest a layer with this [depth] moves, in logical pixels.
  static double maxOffset(BuildContext context, double depth) =>
      math.min(MediaQuery.sizeOf(context).width, maxWidth) * depth;

  @override
  Widget build(BuildContext context) {
    final swipe = context.read<LiquidProvider>();
    final distance = MediaQuery.disableAnimationsOf(context)
        ? 0.0
        : maxOffset(context, depth);

    return ListenableBuilder(
      listenable: swipe,
      builder: (context, child) {
        final shift = swipeShift(
          pageIndex: pageIndex,
          activeIndex: swipe.activePageIndex,
          nextIndex: swipe.nextPageIndex,
          direction: swipe.slideDirection,
          progress: swipe.slidePercentHor,
        );
        return Transform.translate(
          offset: Offset(shift * distance, 0),
          child: child,
        );
      },
      child: child,
    );
  }
}
