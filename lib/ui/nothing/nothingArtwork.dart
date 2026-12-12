part of 'nothingPlayerSurface.dart';






class _NothingArtwork extends StatefulWidget {
  const _NothingArtwork({
    required this.ink,
    required this.hairline,
    required this.secondary,
    required this.disabled,
  });

  final Color ink;
  final Color hairline;
  final Color secondary;
  final Color disabled;

  @override
  State<_NothingArtwork> createState() => _NothingArtworkState();
}

class _NothingArtworkState extends State<_NothingArtwork>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: NothingMotion.spin,
  );

  bool _settling = false;

  
  
  void _syncSpin({required bool spin, required bool reduceMotion}) {
    if (spin) {
      _settling = false;
      if (!_spin.isAnimating) _spin.repeat();
      return;
    }
    if (reduceMotion) {
      _settling = false;
      _spin.stop();
      _spin.value = 0;
      return;
    }
    if (_spin.value == 0) {
      _settling = false;
      if (_spin.isAnimating) _spin.stop();
      return;
    }
    if (_settling) return;
    _settling = true;
    _spin.stop();
    _spin
        .animateTo(
          0,
          duration: NothingMotion.content,
          curve: NothingMotion.curve,
        )
        .whenCompleteOrCancel(() => _settling = false);
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cover = AppState.coverProvider;
    if (cover == null) {
      _spin.stop();
      return _ArtworkPlaceholder(
        hairline: widget.hairline,
        secondary: widget.secondary,
        disabled: widget.disabled,
      );
    }
    
    
    
    
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final spin =
        AppState.nothingCoverSpin && !reduceMotion && AppState.isPlaying;
    _syncSpin(spin: spin, reduceMotion: reduceMotion);
    final brightness = Theme.of(context).brightness;
    return _NothingArtFrame(
      hairline: widget.hairline,
      child: RepaintBoundary(
        child: RotationTransition(
          turns: _spin,
          
          
          
          child: AnimatedSwitcher(
              duration: NothingMotion.scale(
                NothingMotion.content,
                reduceMotion: reduceMotion,
              ),
              switchInCurve: NothingMotion.enter,
              switchOutCurve: NothingMotion.exit,
              layoutBuilder: (current, previous) => Stack(
                fit: StackFit.expand,
                children: [...previous, ?current],
              ),
              child: DotMatrixCover(
                key: ValueKey<ImageProvider>(cover),
                provider: cover,
                brightness: brightness,
                inkColor: widget.ink,
              ),
            ),
        ),
      ),
    );
  }
}


class _NothingArtFrame extends StatelessWidget {
  const _NothingArtFrame({required this.hairline, required this.child});

  final Color hairline;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SmoothRoundedClip(
      borderRadius: BorderRadius.circular(NothingTokens.windowRadius),
      side: BorderSide(color: hairline),
      child: child,
    );
  }
}

class _ArtworkPlaceholder extends StatelessWidget {
  const _ArtworkPlaceholder({
    required this.hairline,
    required this.secondary,
    required this.disabled,
  });

  final Color hairline;
  final Color secondary;
  final Color disabled;

  @override
  Widget build(BuildContext context) {
    return _NothingArtFrame(
      hairline: hairline,
      child: CustomPaint(
        painter: _PlaceholderPainter(color: disabled),
        child: Center(
          child: Text(
            '[ NO ARTWORK ]',
            style: NothingTokens.mono(
              const TextStyle(),
              fontSize: NothingTokens.labelSize,
              color: secondary,
            ),
          ),
        ),
      ),
    );
  }
}


class _PlaceholderPainter extends CustomPainter {
  _PlaceholderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final dot = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;
    const step = 16.0;
    final centre = Offset(size.width / 2, size.height / 2);
    for (double y = step / 2; y < size.height; y += step) {
      for (double x = step / 2; x < size.width; x += step) {
        canvas.drawCircle(Offset(x, y), 1, dot);
      }
    }
    final axis = Paint()
      ..color = color.withValues(alpha: 0.8)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(centre.dx, 0), Offset(centre.dx, size.height), axis);
  }

  @override
  bool shouldRepaint(_PlaceholderPainter oldDelegate) =>
      oldDelegate.color != color;
}
