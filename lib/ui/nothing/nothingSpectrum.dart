part of 'nothingPlayerSurface.dart';







class _NothingDotSpectrum extends StatefulWidget {
  const _NothingDotSpectrum({
    required this.color,
    required this.muted,
    this.rows = 6,
  });

  final Color color;
  final Color muted;
  final int rows;

  @override
  State<_NothingDotSpectrum> createState() => _NothingDotSpectrumState();
}

class _NothingDotSpectrumState extends State<_NothingDotSpectrum>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<double> _display = List<double>.filled(
    AppState.spectrumBandCount,
    0,
  );
  late final List<double> _start = List<double>.filled(
    AppState.spectrumBandCount,
    0,
  );
  late final List<double> _target = List<double>.filled(
    AppState.spectrumBandCount,
    0,
  );

  
  
  int _revision = 0;

  @override
  void initState() {
    super.initState();
    for (var i = 0; i < _display.length; i++) {
      _display[i] = AppState.spectrumLevels[i].clamp(0.0, 1.0);
      _start[i] = _display[i];
      _target[i] = _display[i];
    }
    _controller = AnimationController(
      vsync: this,
      duration: NothingMotion.spectrum,
    )..addListener(_advance);
    AppState.spectrumRevision.addListener(_onSpectrumChanged);
  }

  void _onSpectrumChanged() {
    for (var i = 0; i < _display.length; i++) {
      _start[i] = _display[i];
      _target[i] = AppState.spectrumLevels[i].clamp(0.0, 1.0);
    }
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _display.setAll(0, _target);
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
    _revision++;
  }

  void _advance() {
    final progress = NothingMotion.curve.transform(_controller.value);
    for (var i = 0; i < _display.length; i++) {
      _display[i] = _start[i] + (_target[i] - _start[i]) * progress;
      if (_display[i] < 0.002) _display[i] = 0;
    }
  }

  @override
  void dispose() {
    AppState.spectrumRevision.removeListener(_onSpectrumChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      key: const ValueKey('nothing_spectrum'),
      painter: _DotSpectrumPainter(
        levels: _display,
        color: widget.color,
        muted: widget.muted,
        rows: widget.rows,
        revision: _revision,
        repaint: _controller,
      ),
    );
  }
}

class _DotSpectrumPainter extends CustomPainter {
  _DotSpectrumPainter({
    required this.levels,
    required this.color,
    required this.muted,
    this.rows = 6,
    this.revision = 0,
    super.repaint,
  });

  final List<double> levels;
  final Color color;
  final Color muted;
  final int rows;
  final int revision;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    
    
    final columns = levels.isEmpty ? 32 : levels.length;
    final cellW = size.width / columns;
    final cellH = size.height / rows;
    final dot = math.min(cellW, cellH) * 0.62;
    final lit = Paint()..color = color;
    final off = Paint()..color = muted;
    for (var col = 0; col < columns; col++) {
      final value = levels.isEmpty ? 0.0 : levels[col].clamp(0.0, 1.0);
      final litRows = (value * rows * 1.35).round().clamp(0, rows);
      for (var row = 0; row < rows; row++) {
        final fromBottom = rows - 1 - row;
        final paint = fromBottom < litRows ? lit : off;
        canvas.drawCircle(
          Offset(cellW * (col + 0.5), cellH * (row + 0.5)),
          dot * 0.5,
          paint,
        );
      }
    }
  }

  
  
  
  @override
  bool shouldRepaint(_DotSpectrumPainter oldDelegate) =>
      oldDelegate.revision != revision ||
      oldDelegate.color != color ||
      oldDelegate.muted != muted ||
      oldDelegate.rows != rows;
}
