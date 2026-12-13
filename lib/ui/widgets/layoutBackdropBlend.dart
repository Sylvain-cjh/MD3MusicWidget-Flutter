import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import '../animations/layoutMorphMotion.dart';



class LayoutBackdropBlend extends StatelessWidget {
  final LayoutMorphMotion motion;
  final ui.Image? previous;
  final Size targetSize;
  final Widget child;
  const LayoutBackdropBlend({
    super.key,
    required this.motion,
    required this.previous,
    required this.targetSize,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: motion,
    child: FittedBox(
      
      fit: BoxFit.cover,
      alignment: Alignment.topLeft,
      child: RepaintBoundary(
        child: ClipRect(
          child: SizedBox(
            width: targetSize.width,
            height: targetSize.height,
            child: child,
          ),
        ),
      ),
    ),
    builder: (context, live) {
      final enabled =
          (motion.active || motion.holding) &&
          !MediaQuery.disableAnimationsOf(context);
      final raw = enabled
          ? (motion.holding && motion.freshBackdrop ? 0.0 : motion.progress)
          : 1.0;
      if (!enabled || previous == null || raw >= 1) return live!;
      
      
      
      final hold = ((raw - 0.18) / 0.42).clamp(0.0, 1.0);
      final gone = Curves.easeInOut.transform(hold);
      return Stack(
        fit: StackFit.expand,
        children: [
          live!,
          IgnorePointer(
            child: Opacity(
              opacity: 1 - gone,
              child: RawImage(
                image: previous,
                fit: BoxFit.cover,
                alignment: Alignment.topLeft,
                filterQuality: FilterQuality.low,
              ),
            ),
          ),
        ],
      );
    },
  );
}
