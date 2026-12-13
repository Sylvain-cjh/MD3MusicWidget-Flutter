import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/appModels.dart';



















const int dotMatrixGrid = 60;





final List<double> _bayer = _buildBayer();

List<double> _buildBayer() {
  const raw = <int>[
    0, 32, 8, 40, 2, 34, 10, 42, 
    48, 16, 56, 24, 50, 18, 58, 26, 
    12, 44, 4, 36, 14, 46, 6, 38, 
    60, 28, 52, 20, 62, 30, 54, 22, 
    3, 35, 11, 43, 1, 33, 9, 41, 
    51, 19, 59, 27, 49, 17, 57, 25, 
    15, 47, 7, 39, 13, 45, 5, 37, 
    63, 31, 55, 23, 61, 29, 53, 21, 
  ];
  return [for (final v in raw) v / 64.0 - 0.5];
}


double _toLinear(int channel) {
  final v = channel / 255.0;
  return v <= 0.04045
      ? v / 12.92
      : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
}






double perceivedLuma(int r, int g, int b) {
  final y =
      0.2126 * _toLinear(r) + 0.7152 * _toLinear(g) + 0.0722 * _toLinear(b);
  return math.pow(y, 1 / 2.2).toDouble().clamp(0.0, 1.0);
}



double _contrast(double x) {
  final t = ((x - 0.06) / 0.88).clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}








double dotInk(double luma, Brightness brightness) {
  if (brightness == Brightness.dark) return _contrast(luma);
  return math.pow((1 - luma).clamp(0.0, 1.0), 0.55).toDouble();
}






double dotRadiusFraction(double ink, Brightness brightness) {
  final dark = brightness == Brightness.dark;
  
  
  final min = dark ? 0.10 : 0.15;
  final max = dark ? 0.44 : 0.50;
  final shaped = math.pow(ink.clamp(0.0, 1.0), dark ? 0.95 : 1.0).toDouble();
  return min + (max - min) * shaped;
}


double _dither(int x, int y) => _bayer[(y % 8) * 8 + (x % 8)] * 0.12;


List<double> sampleGrid(Uint8List rgba, int width, int height, int grid) {
  final cells = List<double>.filled(grid * grid, 0);
  if (width <= 0 || height <= 0) return cells;
  final counts = List<int>.filled(grid * grid, 0);
  for (var y = 0; y < height; y++) {
    final gy = (y * grid) ~/ height;
    final row = gy * grid;
    for (var x = 0; x < width; x++) {
      final gx = (x * grid) ~/ width;
      final i = (y * width + x) * 4;
      cells[row + gx] += perceivedLuma(rgba[i], rgba[i + 1], rgba[i + 2]);
      counts[row + gx]++;
    }
  }
  for (var i = 0; i < cells.length; i++) {
    if (counts[i] > 0) cells[i] /= counts[i];
  }
  return cells;
}


int _toSrgb(double linear) {
  final v = linear.clamp(0.0, 1.0);
  final s = v <= 0.0031308 ? v * 12.92 : 1.055 * math.pow(v, 1 / 2.4) - 0.055;
  return (s * 255).round().clamp(0, 255);
}






List<Color> sampleColorGrid(Uint8List rgba, int width, int height, int grid) {
  final out = List<Color>.filled(grid * grid, const Color(0xFF000000));
  if (width <= 0 || height <= 0) return out;
  final acc = List<double>.filled(grid * grid * 3, 0);
  final counts = List<int>.filled(grid * grid, 0);
  for (var y = 0; y < height; y++) {
    final gy = (y * grid) ~/ height;
    final row = gy * grid;
    for (var x = 0; x < width; x++) {
      final gx = (x * grid) ~/ width;
      final i = (y * width + x) * 4;
      final c = (row + gx) * 3;
      acc[c] += _toLinear(rgba[i]);
      acc[c + 1] += _toLinear(rgba[i + 1]);
      acc[c + 2] += _toLinear(rgba[i + 2]);
      counts[row + gx]++;
    }
  }
  for (var k = 0; k < counts.length; k++) {
    final n = counts[k];
    if (n == 0) continue;
    out[k] = Color.fromARGB(
      255,
      _toSrgb(acc[k * 3] / n),
      _toSrgb(acc[k * 3 + 1] / n),
      _toSrgb(acc[k * 3 + 2] / n),
    );
  }
  return out;
}







double highlightCeiling(Brightness brightness) =>
    brightness == Brightness.dark ? 0.62 : 0.96;



Color limitHighlight(Color color, Brightness brightness) {
  final r = (color.r * 255).round();
  final g = (color.g * 255).round();
  final b = (color.b * 255).round();
  final luma = perceivedLuma(r, g, b);
  final ceiling = highlightCeiling(brightness);
  if (luma <= ceiling) return color;
  final t = ((luma - ceiling) / (1 - ceiling)).clamp(0.0, 1.0);
  final scale = 1 - 0.58 * t;
  return Color.fromARGB(
    255,
    (r * scale).round().clamp(0, 255),
    (g * scale).round().clamp(0, 255),
    (b * scale).round().clamp(0, 255),
  );
}

class _CoverPixels {
  const _CoverPixels(this.data, this.width, this.height);

  final Uint8List data;
  final int width;
  final int height;
}








List<double> normaliseGrid(List<double> cells) {
  if (cells.isEmpty) return cells;
  final sorted = List<double>.of(cells)..sort();
  final lo = sorted[(sorted.length * 0.02).floor()];
  final hi = sorted[(sorted.length * 0.98).ceil().clamp(0, sorted.length - 1)];
  final span = (hi - lo).clamp(0.18, 1.0);
  return [for (final v in cells) ((v - lo) / span).clamp(0.0, 1.0)];
}


final class DotSample {
  const DotSample(this.cells, this.colors);
  final List<double> cells;
  final List<Color> colors;
}


abstract final class DotCoverStats {
  static int sampleStarts = 0;
  static int sampleBuilds = 0;

  static void reset() {
    sampleStarts = 0;
    sampleBuilds = 0;
  }
}

final Expando<DotSample> _dotSamples = Expando<DotSample>();
final Expando<DotSample> _dotSamplesByBytes = Expando<DotSample>();
final _dotSamplesByFingerprint = <int, DotSample>{};
const _dotSampleBudget = 8;

DotSample? cachedDotSample(ImageProvider provider) => _lookupSample(provider);


Rect coverSampleRect(int width, int height) {
  final side = math.min(width, height).toDouble();
  return Rect.fromLTWH((width - side) / 2, (height - side) / 2, side, side);
}

int _fingerprint(Uint8List bytes) {
  var hash = bytes.length;
  for (var i = 0; i < bytes.length; i++) {
    hash = 0x1fffffff & (hash * 31 + bytes[i]);
  }
  return hash;
}

DotSample? _lookupSample(ImageProvider provider) {
  final direct = _dotSamples[provider];
  if (direct != null) return direct;
  if (provider is! MemoryImage) return null;
  final byBytes = _dotSamplesByBytes[provider.bytes];
  if (byBytes != null) {
    _dotSamples[provider] = byBytes;
    return byBytes;
  }
  final byHash = _dotSamplesByFingerprint[_fingerprint(provider.bytes)];
  if (byHash != null) {
    _dotSamples[provider] = byHash;
    _dotSamplesByBytes[provider.bytes] = byHash;
    return byHash;
  }
  return null;
}

void _rememberSample(ImageProvider provider, DotSample sample) {
  _dotSamples[provider] = sample;
  if (provider is! MemoryImage) return;
  _dotSamplesByBytes[provider.bytes] = sample;
  _dotSamplesByFingerprint[_fingerprint(provider.bytes)] = sample;
  while (_dotSamplesByFingerprint.length > _dotSampleBudget) {
    _dotSamplesByFingerprint.remove(_dotSamplesByFingerprint.keys.first);
  }
}



Future<_CoverPixels?> _rgbaOf(ImageProvider provider) {
  final completer = Completer<_CoverPixels?>();
  final stream = provider.resolve(ImageConfiguration.empty);
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (info, synchronousCall) {
      () async {
        ui.Image? scaled;
        ui.Picture? picture;
        try {
          var image = info.image;
          final crop = image.width != image.height ||
              image.width > 120 ||
              image.height > 120;
          if (crop) {
            final source = coverSampleRect(image.width, image.height);
            final destSide = math.min(120.0, source.width);
            final recorder = ui.PictureRecorder();
            Canvas(recorder).drawImageRect(
              image,
              source,
              Rect.fromLTWH(0, 0, destSide, destSide),
              Paint()..filterQuality = FilterQuality.low,
            );
            picture = recorder.endRecording();
            scaled = await picture.toImage(destSide.round(), destSide.round());
            image = scaled;
          }
          final data = await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          if (completer.isCompleted) return;
          completer.complete(
            data == null
                ? null
                : _CoverPixels(
                    data.buffer.asUint8List(),
                    image.width,
                    image.height,
                  ),
          );
        } catch (_) {
          if (!completer.isCompleted) completer.complete(null);
        } finally {
          picture?.dispose();
          scaled?.dispose();
          info.dispose();
          stream.removeListener(listener);
        }
      }();
    },
    onError: (Object error, StackTrace? stack) {
      if (!completer.isCompleted) completer.complete(null);
      stream.removeListener(listener);
    },
  );
  stream.addListener(listener);
  return completer.future;
}


class DotMatrixCover extends StatefulWidget {
  const DotMatrixCover({
    super.key,
    required this.provider,
    required this.brightness,
    required this.inkColor,
    this.style = NothingCoverStyle.halftone,
    this.accent = const Color(0xFFD71921),
  });

  final ImageProvider provider;
  final Brightness brightness;
  final Color inkColor;
  final NothingCoverStyle style;
  final Color accent;

  @override
  State<DotMatrixCover> createState() => _DotMatrixCoverState();
}




final String? _dotDebugPath = Platform.environment['NOTHING_DOT_DEBUG'];

void _dotDebug(String message) {
  final path = _dotDebugPath;
  if (path == null) return;
  try {
    File(path).writeAsStringSync(
      '$message${Platform.lineTerminator}',
      mode: FileMode.append,
    );
  } catch (_) {}
}

class _DotMatrixCoverState extends State<DotMatrixCover> {
  List<double>? _cells;
  List<Color>? _colors;
  ImageProvider? _sampled;
  int _token = 0;

  @override
  void initState() {
    super.initState();
    if (widget.style != NothingCoverStyle.original) _sample();
  }

  @override
  void didUpdateWidget(DotMatrixCover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.provider != widget.provider) {
      _token++;
      _cells = null;
      _colors = null;
      _sampled = null;
    }
    if (widget.style == NothingCoverStyle.original) return;
    if (_cells == null || _sampled != widget.provider) _sample();
  }

  Future<void> _sample() async {
    if (widget.style == NothingCoverStyle.original) return;
    DotCoverStats.sampleStarts++;
    final provider = widget.provider;
    _sampled = provider;
    final token = ++_token;
    final cached = _lookupSample(provider);
    if (cached != null) {
      if (!mounted || token != _token) return;
      setState(() {
        _cells = cached.cells;
        _colors = cached.colors;
      });
      return;
    }
    final pixels = await _rgbaOf(provider);
    if (!mounted || token != _token || _sampled != provider) return;
    if (pixels == null) {
      _dotDebug('decode failed');
      setState(() {
        _cells = null;
        _colors = null;
      });
      return;
    }
    final raw = sampleGrid(
      pixels.data,
      pixels.width,
      pixels.height,
      dotMatrixGrid,
    );
    final cells = normaliseGrid(raw);
    final colours = sampleColorGrid(
      pixels.data,
      pixels.width,
      pixels.height,
      dotMatrixGrid,
    );
    var low = 1.0;
    var high = 0.0;
    var sum = 0.0;
    for (final value in cells) {
      if (value < low) low = value;
      if (value > high) high = value;
      sum += value;
    }
    _dotDebug(
      'grid ${low.toStringAsFixed(3)}..${high.toStringAsFixed(3)} '
      'mean ${(sum / cells.length).toStringAsFixed(3)}',
    );
    final sample = DotSample(cells, colours);
    DotCoverStats.sampleBuilds++;
    _rememberSample(provider, sample);
    setState(() {
      _cells = cells;
      _colors = colours;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.style == NothingCoverStyle.original) {
      return Image(image: widget.provider, fit: BoxFit.cover);
    }
    final cells = _cells;
    return RepaintBoundary(
      child: CustomPaint(
        painter: cells == null
            ? _PendingDotPainter(color: widget.inkColor)
            : DotMatrixPainter(
                cells: cells,
                colors: _colors!,
                grid: dotMatrixGrid,
                brightness: widget.brightness,
                style: widget.style,
                ink: widget.inkColor,
                accent: widget.accent,
              ),
        child: const SizedBox.expand(),
      ),
    );
  }
}


class DotMatrixPainter extends CustomPainter {
  DotMatrixPainter({
    required this.cells,
    required this.colors,
    required this.grid,
    required this.brightness,
    this.style = NothingCoverStyle.halftone,
    this.ink = const Color(0xFF111111),
    this.accent = const Color(0xFFD71921),
  });

  final List<double> cells;
  final List<Color> colors;
  final int grid;
  final Brightness brightness;
  final NothingCoverStyle style;
  final Color ink;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final step = size.shortestSide / grid;
    if (step <= 0) return;
    
    
    
    final paint = Paint();
    for (var gy = 0; gy < grid; gy++) {
      for (var gx = 0; gx < grid; gx++) {
        final offset = Offset((gx + 0.5) * step, (gy + 0.5) * step);
        final index = gy * grid + gx;
        final ink = dotInk(
          (cells[index] + _dither(gx, gy)).clamp(0.0, 1.0),
          brightness,
        );
        final radius = step * dotRadiusFraction(ink, brightness);
        if (radius < 0.2) continue;
        final color = switch (style) {
          NothingCoverStyle.mono => this.ink,
          NothingCoverStyle.duotone => ink > 0.55 ? accent : this.ink,
          _ => limitHighlight(colors[index], brightness),
        };
        paint.color = color;
        canvas.drawCircle(offset, radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(DotMatrixPainter oldDelegate) =>
      !identical(oldDelegate.cells, cells) ||
      !identical(oldDelegate.colors, colors) ||
      oldDelegate.brightness != brightness ||
      oldDelegate.grid != grid ||
      oldDelegate.style != style ||
      oldDelegate.ink != ink ||
      oldDelegate.accent != accent;
}



class _PendingDotPainter extends CustomPainter {
  _PendingDotPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final step = size.shortestSide / dotMatrixGrid;
    final paint = Paint()..color = color.withValues(alpha: 0.35);
    for (var gy = 0; gy < dotMatrixGrid; gy++) {
      for (var gx = 0; gx < dotMatrixGrid; gx++) {
        final offset = Offset((gx + 0.5) * step, (gy + 0.5) * step);
        canvas.drawCircle(offset, step * 0.16, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_PendingDotPainter oldDelegate) =>
      oldDelegate.color != color;
}
