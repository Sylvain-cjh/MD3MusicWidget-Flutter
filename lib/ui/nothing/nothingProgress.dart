part of 'nothingPlayerSurface.dart';



class _NothingProgressLine extends StatelessWidget {
  const _NothingProgressLine({
    required this.scheme,
    required this.secondary,
    required this.disabled,
    required this.vertical,
  });

  final ColorScheme scheme;
  final Color secondary;
  final Color disabled;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    return _NothingProgressTicker(
      builder: (context, positionMs, durationMs) {
        final known = durationMs > 0;
        final ratio = known ? (positionMs / durationMs).clamp(0.0, 1.0) : 0.0;
        final elapsed = _formatTime(positionMs);
        final total = known ? _formatTime(durationMs) : '--:--';
        final percent = known ? '${(ratio * 100).round()}%' : '--';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (vertical)
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    elapsed,
                    style: NothingTokens.dot(
                      const TextStyle(),
                      fontSize: 28,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: NothingTokens.spaceSm),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Text(
                      '/ $total',
                      style: NothingTokens.mono(
                        const TextStyle(),
                        fontSize: NothingTokens.labelSize,
                        color: secondary,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Text(
                      percent,
                      style: NothingTokens.mono(
                        const TextStyle(),
                        fontSize: NothingTokens.labelSize,
                        color: secondary,
                      ),
                    ),
                  ),
                ],
              )
            else
              Row(
                children: [
                  Text(
                    elapsed,
                    style: NothingTokens.mono(
                      const TextStyle(),
                      fontSize: NothingTokens.captionSize,
                      color: scheme.onSurface,
                    ),
                  ),
                  Text(
                    ' / $total',
                    style: NothingTokens.mono(
                      const TextStyle(),
                      fontSize: NothingTokens.captionSize,
                      color: secondary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    percent,
                    style: NothingTokens.mono(
                      const TextStyle(),
                      fontSize: NothingTokens.captionSize,
                      color: secondary,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: NothingTokens.spaceSm),
            _NothingProgressSegments(
              ratio: ratio,
              active: scheme.onSurface,
              idle: scheme.outlineVariant,
            ),
          ],
        );
      },
    );
  }
}




class _NothingProgressSegments extends StatefulWidget {
  const _NothingProgressSegments({
    required this.ratio,
    required this.active,
    required this.idle,
  });

  final double ratio;
  final Color active;
  final Color idle;

  @override
  State<_NothingProgressSegments> createState() =>
      _NothingProgressSegmentsState();
}

class _NothingProgressSegmentsState extends State<_NothingProgressSegments>
    with SingleTickerProviderStateMixin {
  static const Duration _travel = Duration(milliseconds: 500);

  late final AnimationController _controller;
  late double _from;
  late double _to;

  @override
  void initState() {
    super.initState();
    _from = widget.ratio.clamp(0.0, 1.0);
    _to = _from;
    _controller = AnimationController(vsync: this, duration: _travel, value: 1);
  }

  @override
  void didUpdateWidget(covariant _NothingProgressSegments oldWidget) {
    super.didUpdateWidget(oldWidget);
    final target = widget.ratio.clamp(0.0, 1.0);
    if ((target - _to).abs() < 0.0001) return;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    _from = reduceMotion ? target : _from + (_to - _from) * _controller.value;
    _to = target;
    if (reduceMotion) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 12,
      child: CustomPaint(
        painter: _ProgressSegmentPainter(
          controller: _controller,
          from: _from,
          to: _to,
          active: widget.active,
          idle: widget.idle,
          style: AppState.nothingProgressStyle,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _ProgressSegmentPainter extends CustomPainter {
  _ProgressSegmentPainter({
    required this.controller,
    required this.from,
    required this.to,
    required this.active,
    required this.idle,
    required this.style,
  }) : super(repaint: controller);

  final AnimationController controller;
  final double from;
  final double to;
  final Color active;
  final Color idle;
  final NothingProgressStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final ratio =
        (from + (to - from) * NothingMotion.curve.transform(controller.value))
            .clamp(0.0, 1.0);
    final on = Paint()..color = active;
    final off = Paint()..color = idle;

    switch (style) {
      case NothingProgressStyle.line:
        _track(canvas, size, ratio, on, off, weight: 1, head: 3);
      case NothingProgressStyle.notch:
        _track(canvas, size, ratio, on, off, weight: 1, head: 8);
      case NothingProgressStyle.ruler:
        _ruler(canvas, size, ratio, on, off);
      case NothingProgressStyle.dots:
        _cells(
          canvas,
          size,
          ratio,
          on,
          off,
          count: _fitCount(size.width, 10, 12, 28),
          gap: 3,
          inset: 3,
        );
      case NothingProgressStyle.dashes:
        _cells(
          canvas,
          size,
          ratio,
          on,
          off,
          count: _fitCount(size.width, 8, 8, 16),
          gap: 4,
          inset: 4,
        );
      case NothingProgressStyle.blocks:
        _cells(canvas, size, ratio, on, off, count: 4, gap: 3, inset: 1);
      case NothingProgressStyle.steps:
        _cells(canvas, size, ratio, on, off, count: 8, gap: 2, inset: 2);
      case NothingProgressStyle.segmented:
        _cells(
          canvas,
          size,
          ratio,
          on,
          off,
          count: _fitCount(size.width, 8, 12, 24),
          gap: 2,
          inset: 2,
        );
    }
  }

  int _fitCount(double width, double slot, int min, int max) =>
      math.min(max, math.max(min, (width / slot).floor()));

  void _track(
    Canvas canvas,
    Size size,
    double ratio,
    Paint on,
    Paint off, {
    required double weight,
    required double head,
  }) {
    final y = (size.height - weight) / 2;
    canvas.drawRect(Rect.fromLTWH(0, y, size.width, weight), off);
    canvas.drawRect(Rect.fromLTWH(0, y, size.width * ratio, weight), on);
    final x = (size.width * ratio - head / 2).clamp(0.0, size.width - head);
    canvas.drawRect(Rect.fromLTWH(x, 1, head, size.height - 2), on);
  }

  void _ruler(Canvas canvas, Size size, double ratio, Paint on, Paint off) {
    final count = _fitCount(size.width, 8, 16, 32);
    final step = size.width / count;
    final y = size.height - 1;
    canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), off);
    canvas.drawRect(Rect.fromLTWH(0, y, size.width * ratio, 1), on);
    for (var i = 0; i <= count; i++) {
      final major = i % 4 == 0;
      final height = major ? size.height : size.height * 0.45;
      final x = (i * step).clamp(0.0, size.width - 1);
      canvas.drawRect(
        Rect.fromLTWH(x, size.height - height, 1, height),
        i / count <= ratio + 0.001 ? on : off,
      );
    }
  }

  void _cells(
    Canvas canvas,
    Size size,
    double ratio,
    Paint on,
    Paint off, {
    required int count,
    required double gap,
    required double inset,
  }) {
    if (count <= 0) return;
    final segment = (size.width - gap * (count - 1)) / count;
    if (segment <= 0) return;
    final top = inset.clamp(0.0, size.height / 2);
    final height = math.max(1.0, size.height - top * 2);
    final exact = ratio * count;
    final full = exact.floor();
    final fraction = exact - full;
    for (var i = 0; i < count; i++) {
      final left = i * (segment + gap);
      final cell = Rect.fromLTWH(left, top, segment, height);
      canvas.drawRect(cell, off);
      if (i < full) {
        canvas.drawRect(cell, on);
      } else if (i == full && fraction > 0) {
        canvas.drawRect(
          Rect.fromLTWH(left, top, segment * fraction, height),
          on,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_ProgressSegmentPainter oldDelegate) =>
      oldDelegate.from != from ||
      oldDelegate.to != to ||
      oldDelegate.active != active ||
      oldDelegate.idle != idle ||
      oldDelegate.style != style;
}

String _formatTime(int milliseconds) {
  final total = (milliseconds / 1000).floor().clamp(0, 359999);
  final minutes = total ~/ 60;
  final seconds = total % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}



class _NothingProgressTicker extends StatefulWidget {
  const _NothingProgressTicker({required this.builder});

  final Widget Function(BuildContext, int positionMs, int durationMs) builder;

  @override
  State<_NothingProgressTicker> createState() => _NothingProgressTickerState();
}

class _NothingProgressTickerState extends State<_NothingProgressTicker> {
  Timer? _timer;
  bool _wasPlaying = false;

  @override
  void initState() {
    super.initState();
    
    
    
    _timer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (!mounted) return;
      final playing = AppState.isPlaying;
      if (!playing && !_wasPlaying) return;
      _wasPlaying = playing;
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    AppState.estimatedPlaybackPositionMs.round(),
    AppState.playbackDurationMs.round(),
  );
}
