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
    required this.fromRight,
  });

  final ui.Image frame;
  final Animation<double> progress;
  final Color lineColor;

  
  final bool fromRight;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _SweepPainter(
          frame: frame,
          progress: progress,
          lineColor: lineColor,
          fromRight: fromRight,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _SweepPainter extends CustomPainter {
  _SweepPainter({
    required this.frame,
    required this.progress,
    required this.lineColor,
    required this.fromRight,
  }) : super(repaint: progress);

  final ui.Image frame;
  final Animation<double> progress;
  final Color lineColor;
  final bool fromRight;

  static const _skew = 22.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = NothingMotion.enter.transform(progress.value.clamp(0.0, 1.0));
    if (t <= 0 || t >= 1) return;
    final edge = size.width * (fromRight ? 1 - t : t);
    final top = (edge + _skew).clamp(0.0, size.width);
    final bottom = (edge - _skew).clamp(0.0, size.width);
    final path = Path();
    if (fromRight) {
      path
        ..moveTo(0, 0)
        ..lineTo(top, 0)
        ..lineTo(bottom, size.height)
        ..lineTo(0, size.height)
        ..close();
    } else {
      path
        ..moveTo(top, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width, size.height)
        ..lineTo(bottom, size.height)
        ..close();
    }
    
    
    
    final push = (fromRight ? -1 : 1) * 28 * t;
    final scale = 1 - 0.045 * t;
    canvas.save();
    canvas.clipPath(path);
    canvas.translate(size.width / 2 + push, size.height / 2);
    canvas.scale(scale);
    canvas.translate(-size.width / 2, -size.height / 2);
    canvas.drawImageRect(
      frame,
      Rect.fromLTWH(0, 0, frame.width.toDouble(), frame.height.toDouble()),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.low,
    );
    canvas.restore();

    final band = Path()
      ..moveTo(top, 0)
      ..lineTo(
        fromRight ? math.max(0, top - 28) : math.min(size.width, top + 28),
        0,
      )
      ..lineTo(
        fromRight
            ? math.max(0, bottom - 28)
            : math.min(size.width, bottom + 28),
        size.height,
      )
      ..lineTo(bottom, size.height)
      ..close();
    canvas.drawPath(
      band,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(fromRight ? top : bottom, 0),
          Offset(fromRight ? bottom : top, size.height),
          [
            lineColor.withValues(alpha: 0),
            lineColor.withValues(alpha: 0.16),
            lineColor.withValues(alpha: 0.42),
          ],
          [0, 0.55, 1],
        ),
    );

    final seam = Path()
      ..moveTo(top, 0)
      ..lineTo(bottom, size.height);
    canvas.drawPath(
      seam,
      Paint()
        ..color = lineColor.withValues(alpha: 0.95)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.square,
    );

    final dot = Paint()..color = lineColor.withValues(alpha: 0.92);
    const gap = 8.0;
    for (var y = gap * 0.5; y < size.height; y += gap) {
      final along = size.height <= 0 ? 0.0 : y / size.height;
      final x = top + (bottom - top) * along;
      final side = (y / gap).round().isEven ? 2.2 : 1.4;
      canvas.drawRect(
        Rect.fromCenter(center: Offset(x, y), width: side, height: side),
        dot,
      );
    }
  }

  @override
  bool shouldRepaint(_SweepPainter oldDelegate) =>
      oldDelegate.frame != frame ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.fromRight != fromRight ||
      oldDelegate.progress != progress;
}
