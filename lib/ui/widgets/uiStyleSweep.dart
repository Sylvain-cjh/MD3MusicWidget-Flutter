import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/appUiStyle.dart';








class UiStyleSweep extends StatelessWidget {
  const UiStyleSweep({
    super.key,
    required this.frame,
    required this.progress,
    required this.lineColor,
  });

  
  final ui.Image frame;

  
  final Animation<double> progress;

  
  
  final Color lineColor;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: progress,
        builder: (context, _) {
          final t = NothingMotion.enter.transform(
            progress.value.clamp(0.0, 1.0),
          );
          return LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;
              if (width <= 0 || height <= 0) return const SizedBox.shrink();
              if (t >= 1) return const SizedBox.shrink();
              final edge = width * t;
              const double skew = 0;
              return ClipRect(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned.fill(
                      child: ClipPath(
                        clipper: _SweepClipper(edge: edge, skew: skew),
                        child: RawImage(
                          image: frame,
                          fit: BoxFit.fill,
                          filterQuality: FilterQuality.low,
                        ),
                      ),
                    ),
                    if (t > 0)
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _ScanLinePainter(
                            edge: edge,
                            skew: skew,
                            color: lineColor,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}



class _SweepClipper extends CustomClipper<Path> {
  _SweepClipper({required this.edge, required this.skew});

  final double edge;
  final double skew;

  @override
  Path getClip(Size size) {
    final path = Path();
    if (edge >= size.width) return path;
    final top = math.min(size.width, edge + skew);
    final bottom = math.max(0.0, edge - skew);
    path
      ..moveTo(top, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(bottom, size.height)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(_SweepClipper oldClipper) =>
      oldClipper.edge != edge || oldClipper.skew != skew;
}

class _ScanLinePainter extends CustomPainter {
  _ScanLinePainter({
    required this.edge,
    required this.skew,
    required this.color,
  });

  final double edge;
  final double skew;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (edge <= 0 || edge >= size.width) return;
    
    
    
    final dot = Paint()..color = color.withValues(alpha: 0.85);
    final faint = Paint()..color = color.withValues(alpha: 0.25);
    const gap = 6.0;
    final x = edge;
    for (var y = gap * 0.5; y < size.height; y += gap) {
      canvas.drawRect(
        Rect.fromCenter(center: Offset(x, y), width: 2, height: 2),
        dot,
      );
      
      if (x - 4 > 0) {
        canvas.drawRect(
          Rect.fromCenter(center: Offset(x - 4, y), width: 1.4, height: 1.4),
          faint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_ScanLinePainter oldPainter) =>
      oldPainter.edge != edge ||
      oldPainter.skew != skew ||
      oldPainter.color != color;
}
