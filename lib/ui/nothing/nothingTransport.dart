part of 'nothingPlayerSurface.dart';



class _NothingTransport extends StatefulWidget {
  const _NothingTransport({
    required this.scheme,
    required this.disabled,
    this.compact = false,
    this.stacked = false,
    this.showOutput = true,
  });

  final ColorScheme scheme;
  final Color disabled;
  final bool compact;
  final bool stacked;

  
  
  final bool showOutput;

  @override
  State<_NothingTransport> createState() => _NothingTransportState();
}

class _NothingTransportState extends State<_NothingTransport> {
  bool? _pendingPlaying;
  Timer? _pendingTimer;

  bool get _displayPlaying => _pendingPlaying ?? AppState.isPlaying;

  void _toggle() {
    final target = !_displayPlaying;
    setState(() => _pendingPlaying = target);
    _pendingTimer?.cancel();
    _pendingTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _pendingPlaying = null);
    });
    AppState.sendCommand(MediaCommand.togglePlayPause).then((accepted) {
      if (!mounted) return;
      if (!accepted || AppState.isPlaying == target) {
        setState(() => _pendingPlaying = null);
      }
    });
  }

  void _command(MediaCommand command) {
    unawaited(AppState.sendCommand(command));
  }

  @override
  void dispose() {
    _pendingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = widget.scheme;
    final compact = widget.compact;
    final glyphSize = compact ? 18.0 : 22.0;
    final play = compact ? 40.0 : 52.0;
    final gap = compact ? NothingTokens.spaceMd : 22.0;
    final row = Row(
      children: [
        _GlyphAction(
          glyph: _Glyph.previous,
          size: glyphSize,
          color: scheme.onSurface,
          onTap: () => _command(MediaCommand.previous),
        ),
        SizedBox(width: gap),
        _PlayCircle(
          diameter: play,
          playing: _displayPlaying,
          accent: NothingTokens.accent,
          ink: scheme.surface,
          onTap: _toggle,
        ),
        SizedBox(width: gap),
        _GlyphAction(
          glyph: _Glyph.next,
          size: glyphSize,
          color: scheme.onSurface,
          onTap: () => _command(MediaCommand.next),
        ),
        const Spacer(),
        
        
        if (!widget.stacked && widget.showOutput)
          Flexible(child: _nothingOutputLabel(compact: compact)),
      ],
    );
    if (!widget.stacked) return row;
    
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      
      
      
      children: [
        row,
        const SizedBox(height: 24),
        _NothingOutputLabel(scheme: widget.scheme),
      ],
    );
  }

  Widget _nothingOutputLabel({bool compact = false}) =>
      _NothingOutputLabel(scheme: widget.scheme, compact: compact);
}


class _NothingOutputLabel extends StatelessWidget {
  const _NothingOutputLabel({required this.scheme, this.compact = false});

  final ColorScheme scheme;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.audioOutputs,
      builder: (context, _) {
        final name = AppState.currentAudioOutputName;
        
        
        final label = name.isEmpty
            ? 'OUTPUT · AUTO'
            : 'OUTPUT · ${name.toUpperCase()}';
        final text = Text(
          label,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.right,
          style: NothingTokens.mono(
            const TextStyle(),
            fontSize: NothingTokens.labelSize,
            color: scheme.onSurfaceVariant,
          ),
        );
        if (compact) {
          
          
          return FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: text,
          );
        }
        
        
        return SizedBox(
          width: double.infinity,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: text,
          ),
        );
      },
    );
  }
}

enum _Glyph { previous, play, pause, next }



class _PlayCircle extends StatelessWidget {
  const _PlayCircle({
    required this.diameter,
    required this.playing,
    required this.accent,
    required this.ink,
    required this.onTap,
  });

  final double diameter;
  final bool playing;
  final Color accent;
  final Color ink;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: playing ? 'Pause' : 'Play',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: diameter,
          height: diameter,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(NothingTokens.pillRadius),
          ),
          
          
          child: AnimatedSwitcher(
            duration: NothingMotion.scale(
              NothingMotion.quick,
              reduceMotion: MediaQuery.disableAnimationsOf(context),
            ),
            switchInCurve: NothingMotion.enter,
            switchOutCurve: NothingMotion.exit,
            child: SizedBox.expand(
              key: ValueKey<bool>(playing),
              child: CustomPaint(
                painter: _GlyphPainter(
                  glyph: playing ? _Glyph.pause : _Glyph.play,
                  color: ink,
                  optical: 0.34,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlyphAction extends StatelessWidget {
  const _GlyphAction({
    required this.glyph,
    required this.size,
    required this.color,
    required this.onTap,
  });

  final _Glyph glyph;
  final double size;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size + 12,
          height: size + 12,
          child: Center(
            child: CustomPaint(
              size: Size.square(size),
              painter: _GlyphPainter(glyph: glyph, color: color),
            ),
          ),
        ),
      ),
    );
  }
}


class _GlyphPainter extends CustomPainter {
  _GlyphPainter({required this.glyph, required this.color, this.optical = 1});

  final _Glyph glyph;
  final Color color;
  final double optical;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.4, s * 0.075)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final c = size.center(Offset.zero);
    final k = s * optical * 0.5;
    switch (glyph) {
      case _Glyph.previous:
        canvas.drawLine(
          Offset(c.dx - k, c.dy - k),
          Offset(c.dx - k, c.dy + k),
          stroke,
        );
        canvas.drawLine(
          Offset(c.dx + k * 0.7, c.dy - k),
          Offset(c.dx - k * 0.55, c.dy),
          stroke,
        );
        canvas.drawLine(
          Offset(c.dx - k * 0.55, c.dy),
          Offset(c.dx + k * 0.7, c.dy + k),
          stroke,
        );
      case _Glyph.next:
        canvas.drawLine(
          Offset(c.dx + k, c.dy - k),
          Offset(c.dx + k, c.dy + k),
          stroke,
        );
        canvas.drawLine(
          Offset(c.dx - k * 0.7, c.dy - k),
          Offset(c.dx + k * 0.55, c.dy),
          stroke,
        );
        canvas.drawLine(
          Offset(c.dx + k * 0.55, c.dy),
          Offset(c.dx - k * 0.7, c.dy + k),
          stroke,
        );
      case _Glyph.play:
        final path = Path()
          ..moveTo(c.dx - k * 0.6, c.dy - k)
          ..lineTo(c.dx + k * 0.95, c.dy)
          ..lineTo(c.dx - k * 0.6, c.dy + k)
          ..close();
        canvas.drawPath(path, fill);
      case _Glyph.pause:
        final w = k * 0.34;
        canvas.drawRect(
          Rect.fromLTRB(
            c.dx - k * 0.62,
            c.dy - k,
            c.dx - k * 0.62 + w,
            c.dy + k,
          ),
          fill,
        );
        canvas.drawRect(
          Rect.fromLTRB(
            c.dx + k * 0.28,
            c.dy - k,
            c.dx + k * 0.28 + w,
            c.dy + k,
          ),
          fill,
        );
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph ||
      oldDelegate.color != color ||
      oldDelegate.optical != optical;
}
