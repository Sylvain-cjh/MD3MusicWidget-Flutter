import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

import '../../core/appState.dart';
import '../../core/appUiStyle.dart';
import '../../core/lyricsDocument.dart';
import '../animations/lyricsSmokeLetters.dart';








class AppleLyricsStage extends StatefulWidget {
  const AppleLyricsStage({super.key, required this.nothing});

  final bool nothing;

  @override
  State<AppleLyricsStage> createState() => _AppleLyricsStageState();
}



const _appleEase = Cubic(0.25, 1, 0.5, 1);



const _floatMinMs = 1000.0;
const _floatEm = 0.05;

enum AppleWordTravel { rest, enter, exit }

class _AppleLyricsStageState extends State<AppleLyricsStage>
    with TickerProviderStateMixin {
  late final Ticker _ticker;
  late final AnimationController _handoff;
  late final AnimationController _widthAnim;
  final _clock = ValueNotifier<double>(0);
  int _index = -2;
  LyricLine? _leaving;
  Timer? _idleProbe;
  double _widthFrom = 0;
  double _widthTo = 0;
  bool _widthQueued = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) => _advance());
    _handoff = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
      value: 1,
    )..addListener(_onHandoff);
    _widthAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 680),
      value: 1,
    )..addListener(_onHandoff);
    AppState.lyrics.addListener(_onLyrics);
    AppState.playbackRevision.addListener(_onLyrics);
  }

  void _onHandoff() {
    if (!mounted) return;
    if (_handoff.isCompleted) _leaving = null;
    setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _advance();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _idleProbe?.cancel();
    _handoff.removeListener(_onHandoff);
    _handoff.dispose();
    _widthAnim.removeListener(_onHandoff);
    _widthAnim.dispose();
    _clock.dispose();
    AppState.lyrics.removeListener(_onLyrics);
    AppState.playbackRevision.removeListener(_onLyrics);
    super.dispose();
  }

  void _onLyrics() {
    if (!mounted) return;
    final index = AppState.lyrics.state.lineIndex;
    final lines = AppState.lyrics.state.document?.lines ?? const <LyricLine>[];
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (index != _index && _index >= 0 && index == _index + 1 && !reduce) {
      _leaving = _lineAt(lines, _index);
      _handoff.forward(from: 0);
    } else if (index != _index) {
      _leaving = null;
      _handoff.value = 1;
    }
    _index = index;
    _advance();
    setState(() {});
  }

  void _advance() {
    final next = AppState.lyricsPlaybackPositionMs;
    final line = AppState.lyrics.state.currentLine;
    final playing =
        AppState.isPlaying &&
        AppState.playbackPositionKnown &&
        AppState.wordLyricsEnabled &&
        (line?.isWordTimed ?? false) &&
        TickerMode.valuesOf(context).enabled;
    final moving = playing && (_handoff.isAnimating || _lyricMotionAt(line, next));
    if (next.isFinite && (moving || next < _clock.value)) {
      if ((next - _clock.value).abs() >= 16 || next < _clock.value) {
        _clock.value = next;
      }
    }
    if (moving) {
      _idleProbe?.cancel();
      if (!_ticker.isActive) _ticker.start();
    } else {
      _ticker.stop();
      if (next.isFinite && next != _clock.value) _clock.value = next;
      if (playing && (_idleProbe == null || !_idleProbe!.isActive)) {
        _idleProbe = Timer(const Duration(milliseconds: 80), () {
          if (mounted) _advance();
        });
      }
    }
  }

  
  
  bool _lyricMotionAt(LyricLine? line, double ms) {
    if (line == null) return false;
    for (final word in line.words) {
      final start = word.startMs - 400.0;
      final note = math.max(1.0, (word.endMs - word.startMs).toDouble());
      final end = word.startMs + math.max(_floatMinMs, note) * 1.4;
      if (ms >= start && ms <= end) return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.lyrics.state;
    final lines = state.document?.lines ?? const <LyricLine>[];
    final index = state.lineIndex;
    final scheme = AppState.currentScheme;
    final handing = _leaving != null && _handoff.value < 1;
    final current = _lineAt(lines, index);
    final upcoming = _lineAt(lines, index + 1);
    final finished = handing ? null : _lineAt(lines, index - 1);
    return LayoutBuilder(
      builder: (context, constraints) {
        const rowH = 32.0;
        const gap = 14.0;
        const midY = rowH + gap;
        const botY = midY + rowH + gap;
        final currentStyle = _currentStyle(scheme);
        final sideStyle = _sideStyle(scheme, played: true);
        final nextStyle = _sideStyle(scheme, played: false);
        final doneText = finished?.text ?? _leaving?.text ?? '';
        final doneW = _textWidth(doneText, sideStyle);
        final playingW = _textWidth(current?.text ?? '', currentStyle) + 36;
        final nextW = _textWidth(upcoming?.text ?? '', nextStyle);
        final nextSingingW =
            _textWidth(upcoming?.text ?? '', currentStyle) + 36;
        final want = mathMax(
          playingW,
          mathMax(nextSingingW, mathMax(nextW, doneW)),
        ).clamp(48.0, constraints.maxWidth);
        _aimWidth(want);
        final shown = _widthTo == 0 ? want : _shownWidth;
        final slide = mathMax(0.0, shown - doneW);
        return Align(
          alignment: Alignment.center,
          child: SizedBox(
            width: shown,
            height: botY + rowH,
            child: handing
                ? _handoffLines(
                    scheme: scheme,
                    shown: shown,
                    slide: slide,
                    midY: midY,
                    botY: botY,
                    rowH: rowH,
                    current: current,
                    upcoming: upcoming,
                    older: _lineAt(lines, index - 2),
                  )
                : Stack(
              clipBehavior: Clip.none,
              children: [
                if (finished != null)
                  Positioned(
                    left: 0,
                    width: shown,
                    top: midY,
                    height: rowH,
                    child: LyricWordLine(
                      line: finished,
                      style: sideStyle,
                      sung: sideStyle.color ?? scheme.onSurface,
                      unsung: sideStyle.color ?? scheme.onSurface,
                      positionMs: double.infinity,
                      nothing: widget.nothing,
                      align: TextAlign.start,
                      travel: AppleWordTravel.exit,
                      travelT: 1,
                      slide: slide,
                      travelY: -midY,
                    ),
                  ),
                Positioned(
                  left: 0,
                  width: shown,
                  top: midY,
                  height: rowH,
                  child: ValueListenableBuilder<double>(
                    valueListenable: _clock,
                    builder: (context, position, _) => _current(
                      current,
                      scheme,
                      position,
                      entering: false,
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: botY,
                  height: rowH,
                  child: _waitingLine(upcoming, scheme),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _handoffLines({
    required ColorScheme scheme,
    required double shown,
    required double slide,
    required double midY,
    required double botY,
    required double rowH,
    required LyricLine? current,
    required LyricLine? upcoming,
    required LyricLine? older,
  }) {
    final t = _appleEase.transform(_handoff.value);
    
    
    final colorT = (t / 0.72).clamp(0.0, 1.0);
    final leaving = _leaving;
    final currentStyle = _currentStyle(scheme);
    final sideStyle = _sideStyle(scheme, played: false);
    final doneStyle = _sideStyle(scheme, played: true);
    final leavingStyle =
        TextStyle.lerp(currentStyle, doneStyle, colorT) ?? currentStyle;
    
    
    final risingStyle =
        TextStyle.lerp(sideStyle, currentStyle, t) ?? currentStyle;
    final appear = ((_handoff.value - 0.16) / 0.84).clamp(0.0, 1.0);
    final leavingColor =
        Color.lerp(scheme.onSurface, doneStyle.color, colorT) ??
        scheme.onSurface;
    final arrivedSung =
        Color.lerp(sideStyle.color, scheme.onSurface, colorT) ??
        scheme.onSurface;
    final arrivedUnsung =
        Color.lerp(
          sideStyle.color,
          scheme.onSurface.withValues(alpha: AppState.lyricsInactiveOpacity),
          colorT,
        ) ??
        scheme.onSurface;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (older != null)
          Positioned(
            left: 0,
            right: 0,
            top: -8 * t,
            height: rowH,
            child: Opacity(
              opacity: (1 - t).clamp(0.0, 1.0),
              child: _neighbour(older, scheme, dim: true, alignEnd: true),
            ),
          ),
        if (leaving != null)
          Positioned(
            left: 0,
            width: shown,
            top: midY,
            height: rowH,
            child: LyricWordLine(
              line: leaving,
              style: leavingStyle,
              sung: leavingColor,
              unsung: leavingColor,
              positionMs: double.infinity,
              nothing: widget.nothing,
              align: TextAlign.start,
              travel: AppleWordTravel.exit,
              travelT: _handoff.value,
              slide: slide,
              travelY: -midY,
            ),
          ),
        if (current != null)
          Positioned(
            left: 0,
            width: shown,
            
            
            top: midY,
            height: rowH,
            child: ValueListenableBuilder<double>(
              valueListenable: _clock,
              builder: (context, position, _) {
                
                
                final wordLine = LyricWordLine(
                  line: current,
                  style: risingStyle,
                  sung: arrivedSung,
                  unsung: widget.nothing ? scheme.outline : arrivedUnsung,
                  positionMs: position,
                  nothing: widget.nothing,
                  align: TextAlign.start,
                  travel: AppleWordTravel.enter,
                  travelT: _handoff.value,
                  travelY: botY - midY,
                  letterRise: AppState.lyricLetterRise,
                  castGlow: true,
                  paintKey: LyricGlowFrame.anchor,
                  follow: true,
                );
                final caption = _caption(current);
                if (caption == null) return wordLine;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: rowH, child: wordLine),
                    Text(
                      caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.start,
                      style: sideStyle.copyWith(fontSize: 11),
                    ),
                  ],
                );
              },
            ),
          ),
        Positioned(
          left: 0,
          right: 0,
          top: botY,
          height: rowH,
          child: _waitingLine(upcoming, scheme, appear: appear),
        ),
      ],
    );
  }

  double get _shownWidth {
    final t = _appleEase.transform(_widthAnim.value);
    return _widthFrom + (_widthTo - _widthFrom) * t;
  }

  void _aimWidth(double next) {
    if ((next - _widthTo).abs() < 0.5 || _widthQueued) return;
    _widthQueued = true;
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _widthQueued = false;
      if (!mounted) return;
      final from = _widthTo == 0 ? next : _shownWidth;
      _widthFrom = from;
      _widthTo = next;
      if (reduce || (from - next).abs() < 0.5) {
        _widthAnim.value = 1;
      } else {
        _widthAnim.forward(from: 0);
      }
    });
  }

  double _textWidth(String text, TextStyle style) {
    if (text.isEmpty) return 0;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  TextStyle _currentStyle(ColorScheme scheme) => widget.nothing
      ? NothingTokens.mono(
          const TextStyle(inherit: false),
          fontSize: NothingTokens.subheadingSize,
          color: scheme.onSurface,
        ).copyWith(
          fontFamily: NothingTokens.displayFont,
          letterSpacing: 0,
          fontWeight: FontWeight.w500,
        )
      : AppState.lyricsTextStyle(scheme.onSurface).copyWith(
          fontSize: AppState.lyricsFontSize + 6,
          fontWeight: FontWeight.w600,
          height: 1.15,
          letterSpacing: 0.2,
        );

  TextStyle _sideStyle(ColorScheme scheme, {required bool played}) {
    final color = widget.nothing
        ? scheme.onSurfaceVariant.withValues(alpha: played ? 0.72 : 0.62)
        : scheme.onSurface.withValues(alpha: played ? 0.55 : 0.62);
    return widget.nothing
        ? NothingTokens.mono(
            const TextStyle(inherit: false),
            fontSize: NothingTokens.captionSize,
            color: color,
          )
        : AppState.lyricsTextStyle(color).copyWith(
            fontSize: mathMax(AppState.lyricsFontSize - 1, 13),
            fontWeight: FontWeight.w400,
            height: 1.2,
            letterSpacing: 0.15,
          );
  }

  String? _caption(LyricLine line) => lyricCaption(
    line,
    roman: AppState.showLyricRoman,
    translation: AppState.showLyricTranslation,
  );

  LyricLine? _lineAt(List<LyricLine> lines, int index) {
    if (index < 0 || index >= lines.length) return null;
    final line = lines[index];
    if (line.text.trim().isEmpty) return null;
    return line;
  }

  
  
  Widget _waitingLine(LyricLine? line, ColorScheme scheme, {double appear = 1}) {
    if (line == null || line.text.trim().isEmpty) {
      return const SizedBox(height: 16);
    }
    final style = _sideStyle(scheme, played: false);
    final color = style.color ?? scheme.onSurface;
    return LyricWordLine(
      line: line,
      style: style,
      sung: color,
      unsung: color,
      positionMs: -1000000,
      nothing: widget.nothing,
      align: TextAlign.start,
      appear: appear,
    );
  }

  Widget _neighbour(
    LyricLine? line,
    ColorScheme scheme, {
    required bool dim,
    bool hidden = false,
    bool alignEnd = false,
  }) {
    final text = line?.text ?? '';
    if (hidden || text.isEmpty || identical(line, _leaving)) {
      return const SizedBox(height: 16);
    }
    final color = widget.nothing
        ? scheme.onSurfaceVariant.withValues(alpha: dim ? 0.78 : 0.62)
        : scheme.onSurface.withValues(alpha: dim ? 0.62 : 0.5);
    return Align(
      alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: alignEnd ? TextAlign.end : TextAlign.start,
        style: widget.nothing
            ? NothingTokens.mono(
                const TextStyle(inherit: false),
                fontSize: NothingTokens.captionSize,
                color: color,
              )
            : AppState.lyricsTextStyle(color).copyWith(
                fontSize: mathMax(AppState.lyricsFontSize - 1, 13),
                fontWeight: FontWeight.w400,
                height: 1.2,
                letterSpacing: 0.15,
              ),
      ),
    );
  }

  Widget _current(
    LyricLine? line,
    ColorScheme scheme,
    double position, {
    required bool entering,
  }) {
    final text = line?.text.isNotEmpty == true ? line!.text : '♪';
    final color = scheme.onSurface;
    final style = widget.nothing
        ? NothingTokens.mono(
            const TextStyle(inherit: false),
            fontSize: NothingTokens.subheadingSize,
            color: color,
          ).copyWith(
            fontFamily: NothingTokens.displayFont,
            letterSpacing: 0,
            fontWeight: FontWeight.w500,
          )
        : AppState.lyricsTextStyle(color).copyWith(
            fontSize: AppState.lyricsFontSize + 6,
            fontWeight: FontWeight.w600,
            height: 1.15,
            letterSpacing: 0.2,
          );
    final unsung = widget.nothing
        ? scheme.outline
        : color.withValues(alpha: AppState.lyricsInactiveOpacity);
    if (line != null) {
      final caption = _caption(line);
      final wordLine = LyricWordLine(
        line: line,
        style: style,
        sung: color,
        unsung: unsung,
        positionMs: position,
        nothing: widget.nothing,
        align: TextAlign.start,
        maxLines: 1,
        travel: entering ? AppleWordTravel.enter : AppleWordTravel.rest,
        travelT: _handoff.value,
        follow: true,
        castGlow: true,
        paintKey: LyricGlowFrame.anchor,
      );
      if (caption == null) return wordLine;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 32, child: wordLine),
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.start,
            style: _sideStyle(scheme, played: false).copyWith(fontSize: 11),
          ),
        ],
      );
    }
    
    
    
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          maxLines: 1,
          textDirection: Directionality.of(context),
        )..layout();
        final width = constraints.maxWidth;
        final fits = width <= 0 || painter.width <= width;
        final scale = fits ? 1.0 : width / painter.width;
        painter.dispose();
        if (scale >= 0.72) {
          return FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              text,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: style,
            ),
          );
        }
        return Text(
          text,
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: style.copyWith(fontSize: (style.fontSize ?? 18) * 0.85),
        );
      },
    );
  }
}

double mathMax(double a, double b) => a > b ? a : b;
double mathMin(double a, double b) => a < b ? a : b;


class LiveLyricWordLine extends StatefulWidget {
  const LiveLyricWordLine({
    super.key,
    required this.line,
    required this.style,
    required this.sung,
    required this.unsung,
    required this.nothing,
    this.maxLines = 1,
  });

  final LyricLine line;
  final TextStyle style;
  final Color sung;
  final Color unsung;
  final bool nothing;
  final int maxLines;

  @override
  State<LiveLyricWordLine> createState() => _LiveLyricWordLineState();
}

class _LiveLyricWordLineState extends State<LiveLyricWordLine>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _clock = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {
      final next = AppState.lyricsPlaybackPositionMs;
      if (next != _clock.value) _clock.value = next;
      if (!AppState.isPlaying || !AppState.playbackPositionKnown) {
        _ticker.stop();
      }
    });
    AppState.playbackRevision.addListener(_sync);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  void _sync() {
    final next = AppState.lyricsPlaybackPositionMs;
    if (next != _clock.value) _clock.value = next;
    final run =
        AppState.isPlaying &&
        AppState.playbackPositionKnown &&
        AppState.wordLyricsEnabled &&
        widget.line.isWordTimed &&
        TickerMode.valuesOf(context).enabled;
    if (run && !_ticker.isActive) _ticker.start();
    if (!run) _ticker.stop();
  }

  @override
  void dispose() {
    AppState.playbackRevision.removeListener(_sync);
    _ticker.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: _clock,
      builder: (context, position, _) => LyricWordLine(
        line: widget.line,
        style: widget.style,
        sung: widget.sung,
        unsung: widget.unsung,
        positionMs: position,
        nothing: widget.nothing,
        maxLines: widget.maxLines,
      ),
    );
  }
}


class LyricWordLine extends StatelessWidget {
  const LyricWordLine({
    super.key,
    required this.line,
    required this.style,
    required this.sung,
    required this.unsung,
    required this.positionMs,
    required this.nothing,
    this.align = TextAlign.start,
    this.maxLines = 1,
    this.travel = AppleWordTravel.rest,
    this.travelT = 1,
    this.slide = 120,
    this.travelY = 0,
    this.enterScale = 1,
    this.appear = 1,
    this.letterRise = true,
    this.castGlow = false,
    this.paintKey,
    this.follow = false,
  });

  final LyricLine line;
  final TextStyle style;
  final Color sung;
  final Color unsung;
  final double positionMs;
  final bool nothing;
  final TextAlign align;
  final int maxLines;
  final AppleWordTravel travel;
  final double travelT;
  final double slide;
  final double travelY;

  
  
  final double enterScale;

  
  
  final double appear;

  
  
  final bool letterRise;

  
  final bool castGlow;
  final Key? paintKey;

  
  
  
  final bool follow;

  @override
  Widget build(BuildContext context) {
    final lineHeight = ((style.fontSize ?? 16) * (style.height ?? 1.25)) + 6;
    return SizedBox(
      height: lineHeight,
      width: double.infinity,
      child: CustomPaint(
      key: paintKey,
      painter: _WordLinePainter(
        line: line,
        style: style,
        sung: sung,
        unsung: unsung,
        positionMs: positionMs,
        nothing: nothing,
        align: align,
        maxLines: maxLines,
        travel: travel,
        travelT: travelT,
        slide: slide,
        travelY: travelY,
        enterScale: enterScale,
        appear: appear,
        letterRise: letterRise,
        castGlow: castGlow,
        follow: follow,
        direction: Directionality.of(context),
        scaler: MediaQuery.textScalerOf(context),
        locale: Localizations.maybeLocaleOf(context),
      ),
      child: const SizedBox.expand(),
      ),
    );
  }
}

class _PlacedWord {
  _PlacedWord(this.word, this.offset, this.painter, this.width);
  final LyricWord word;
  final Offset offset;
  final TextPainter painter;
  final double width;
}

class _KeptPainter {
  _KeptPainter(this.painter, this.width);
  final TextPainter painter;
  final double width;
}



abstract final class LyricFrameStats {
  static int geometryBuilds = 0;
  static int geometryHits = 0;
  static int textLayouts = 0;
  static int saveLayers = 0;

  static void reset() {
    geometryBuilds = 0;
    geometryHits = 0;
    textLayouts = 0;
    saveLayers = 0;
  }
}

class _RowGeometry {
  _RowGeometry({
    required this.placed,
    required this.contentWidth,
    required this.baseline,
    required this.overflow,
    required this.truncated,
    required this.ellipsis,
  });

  final List<_PlacedWord> placed;
  final double contentWidth;
  final double baseline;
  final bool overflow;
  final bool truncated;
  final TextPainter? ellipsis;
}

class _RowCacheEntry {
  _RowCacheEntry({
    required this.line,
    required this.style,
    required this.direction,
    required this.scaler,
    required this.locale,
    required this.align,
    required this.maxLines,
    required this.widthBucket,
    required this.heightBucket,
    required this.follow,
    required this.travel,
    required this.geometry,
  });

  final LyricLine line;
  final TextStyle style;
  final TextDirection direction;
  final TextScaler scaler;
  final Locale? locale;
  final TextAlign align;
  final int maxLines;
  final int widthBucket;
  final int heightBucket;
  final bool follow;
  final AppleWordTravel travel;
  final _RowGeometry geometry;
}



class _LyricLayoutCache {
  static final _rows = <_RowCacheEntry>[];
  static final _runs = <String, TextPainter>{};
  static const _limit = 32;

  static String _styleKey(TextStyle style, TextScaler scaler, Locale? locale) =>
      '${style.fontFamily}|${style.fontSize}|${style.fontWeight?.value}|'
      '${style.height}|${style.letterSpacing}|${style.wordSpacing}|'
      '$scaler|${locale?.toLanguageTag()}';

  static _RowGeometry geometry({
    required LyricLine line,
    required TextStyle style,
    required TextDirection direction,
    required TextScaler scaler,
    required Locale? locale,
    required TextAlign align,
    required int maxLines,
    required double width,
    required double height,
    required bool follow,
    required AppleWordTravel travel,
  }) {
    final widthBucket = (width * 100).round();
    final heightBucket = (height * 100).round();
    for (var i = 0; i < _rows.length; i++) {
      final row = _rows[i];
      if (row.widthBucket != widthBucket ||
          row.heightBucket != heightBucket ||
          row.follow != follow ||
          row.travel != travel ||
          row.maxLines != maxLines ||
          row.align != align ||
          row.direction != direction ||
          row.scaler != scaler ||
          row.locale != locale ||
          row.style != style) {
        continue;
      }
      final sameLine =
          identical(row.line, line) ||
          (row.line.startMs == line.startMs &&
              identical(row.line.words, line.words) &&
              row.line.text == line.text);
      if (!sameLine) continue;
      if (i != 0) {
        _rows.removeAt(i);
        _rows.insert(0, row);
      }
      LyricFrameStats.geometryHits++;
      return row.geometry;
    }
    final built = _buildGeometry(
      line: line,
      style: style,
      direction: direction,
      scaler: scaler,
      locale: locale,
      align: align,
      maxLines: maxLines,
      width: width,
      height: height,
      follow: follow,
      travel: travel,
    );
    LyricFrameStats.geometryBuilds++;
    _rows.insert(
      0,
      _RowCacheEntry(
        line: line,
        style: style,
        direction: direction,
        scaler: scaler,
        locale: locale,
        align: align,
        maxLines: maxLines,
        widthBucket: widthBucket,
        heightBucket: heightBucket,
        follow: follow,
        travel: travel,
        geometry: built,
      ),
    );
    while (_rows.length > _limit) {
      final dropped = _rows.removeLast();
      dropped.geometry.ellipsis?.dispose();
      for (final word in dropped.geometry.placed) {
        word.painter.dispose();
      }
    }
    return built;
  }

  static _RowGeometry _buildGeometry({
    required LyricLine line,
    required TextStyle style,
    required TextDirection direction,
    required TextScaler scaler,
    required Locale? locale,
    required TextAlign align,
    required int maxLines,
    required double width,
    required double height,
    required bool follow,
    required AppleWordTravel travel,
  }) {
    final units = [
      for (final word in line.words) ...LyricsSmokeLetters.split(word),
    ];
    final painters = <_KeptPainter>[];
    for (final unit in units) {
      final painter = TextPainter(
        text: TextSpan(text: unit.text, style: style),
        textDirection: direction,
        textScaler: scaler,
        locale: locale,
        maxLines: 1,
      )..layout();
      painters.add(_KeptPainter(painter, painter.width));
    }
    LyricFrameStats.textLayouts += painters.length;
    var lineHeight = 0.0;
    var contentWidth = 0.0;
    for (final painter in painters) {
      if (painter.painter.height > lineHeight) lineHeight = painter.painter.height;
      contentWidth += painter.width;
    }
    final overflow = follow && contentWidth > width + 1;
    final placed = <_PlacedWord>[];
    var x = 0.0;
    var row = 0;
    var rowStart = 0;
    for (var i = 0; i < units.length; i++) {
      final piece = painters[i].width;
      if (!overflow && x > 0 && x + piece > width && row < maxLines - 1) {
        _align(placed, rowStart, placed.length, width, align);
        row++;
        x = 0;
        rowStart = placed.length;
      }
      if (!overflow && row >= maxLines) break;
      if (!overflow &&
          travel == AppleWordTravel.rest &&
          x > 0 &&
          x + piece > width) {
        break;
      }
      placed.add(
        _PlacedWord(
          units[i],
          Offset(x, row * lineHeight),
          painters[i].painter,
          piece,
        ),
      );
      x += piece;
    }
    if (!overflow) _align(placed, rowStart, placed.length, width, align);
    final blockHeight = placed.isEmpty ? 0.0 : (row + 1) * lineHeight;
    final baseline = _cachedBaseline(painters, height, blockHeight);
    final truncated = !overflow && placed.length < units.length;
    TextPainter? ellipsis;
    if (truncated || overflow) {
      ellipsis = TextPainter(
        text: TextSpan(text: '…', style: style),
        textDirection: direction,
        textScaler: scaler,
        locale: locale,
        maxLines: 1,
      )..layout();
      LyricFrameStats.textLayouts++;
    }
    return _RowGeometry(
      placed: placed,
      contentWidth: contentWidth,
      baseline: baseline,
      overflow: overflow,
      truncated: truncated,
      ellipsis: ellipsis,
    );
  }

  static void _align(
    List<_PlacedWord> placed,
    int start,
    int end,
    double width,
    TextAlign align,
  ) {
    if (align == TextAlign.start || start >= end) return;
    final right = placed[end - 1].offset.dx + placed[end - 1].width;
    final shift = align == TextAlign.center ? (width - right) / 2 : width - right;
    if (shift <= 0) return;
    for (var i = start; i < end; i++) {
      final word = placed[i];
      placed[i] = _PlacedWord(
        word.word,
        word.offset + Offset(shift, 0),
        word.painter,
        word.width,
      );
    }
  }

  static double _cachedBaseline(
    List<_KeptPainter> painters,
    double height,
    double blockHeight,
  ) {
    var baseline = 0.0;
    for (final painter in painters) {
      final distance = painter.painter.computeDistanceToActualBaseline(
        TextBaseline.alphabetic,
      );
      if (distance > baseline) baseline = distance;
    }
    if (baseline <= 0 || height <= 0) {
      return ((height - blockHeight) / 2).clamp(0.0, height);
    }
    final target = height * 0.72;
    final shift = target - baseline;
    if (shift < 0) return 0;
    if (shift + blockHeight > height) return mathMax(0.0, height - blockHeight);
    return shift;
  }

  static TextPainter run({
    required String text,
    required TextStyle style,
    required TextDirection direction,
    required TextScaler scaler,
    required Locale? locale,
    required TextAlign align,
    required int maxLines,
    required double maxWidth,
  }) {
    
    
    final key =
        '$text|${_styleKey(style, scaler, locale)}|$direction|$align|$maxLines|${(maxWidth * 10).round()}';
    final hit = _runs.remove(key);
    if (hit != null) {
      _runs[key] = hit;
      return hit;
    }
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: direction,
      textScaler: scaler,
      locale: locale,
      textAlign: align,
      maxLines: maxLines,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth);
    LyricFrameStats.textLayouts++;
    _runs[key] = painter;
    while (_runs.length > _limit) {
      _runs.remove(_runs.keys.first)?.dispose();
    }
    return painter;
  }
}

class _WordLinePainter extends CustomPainter {
  _WordLinePainter({
    required this.line,
    required this.style,
    required this.sung,
    required this.unsung,
    required this.positionMs,
    required this.nothing,
    required this.align,
    required this.maxLines,
    required this.travel,
    required this.travelT,
    this.slide = 120,
    this.travelY = 0,
    this.enterScale = 1,
    this.appear = 1,
    this.letterRise = true,
    this.castGlow = false,
    this.follow = false,
    required this.direction,
    required this.scaler,
    required this.locale,
  });

  final LyricLine line;
  final TextStyle style;
  final Color sung;
  final Color unsung;
  final double positionMs;
  final bool nothing;
  final TextAlign align;
  final int maxLines;
  final AppleWordTravel travel;
  final double travelT;
  final double slide;
  final double travelY;
  final double enterScale;
  final double appear;
  final bool letterRise;
  final bool castGlow;
  final bool follow;
  final TextDirection direction;
  final TextScaler scaler;
  final Locale? locale;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    if (line.words.isEmpty) {
      final eased = _appleEase.transform(_wordLocal(0, 1, travelT));
      final shift = (
        dx: travel == AppleWordTravel.exit ? slide * eased : 0.0,
        dy: travel == AppleWordTravel.enter
            ? travelY * (1 - eased)
            : travel == AppleWordTravel.exit
            ? travelY * eased
            : 0.0,
        opacity: 1.0,
      );
      canvas.save();
      canvas.translate(shift.dx, shift.dy);
      _paintRun(
        canvas,
        size,
        line.text,
        sung.withValues(alpha: sung.a * shift.opacity),
      );
      canvas.restore();
      return;
    }
    final geo = _LyricLayoutCache.geometry(
      line: line,
      style: style,
      direction: direction,
      scaler: scaler,
      locale: locale,
      align: align,
      maxLines: maxLines,
      width: size.width,
      height: size.height,
      follow: follow,
      travel: travel,
    );
    final placed = geo.placed;
    final overflow = geo.overflow;
    final dy = geo.baseline;
    final targetScroll = overflow
        ? _followScroll(placed, size.width, geo.contentWidth)
        : 0.0;
    
    
    
    final scroll = travel == AppleWordTravel.enter
        ? targetScroll * _appleEase.transform(travelT.clamp(0.0, 1.0))
        : targetScroll;
    final appearEased = appear >= 1
        ? 1.0
        : _appleEase.transform(appear.clamp(0.0, 1.0));
    final appearDy = appear >= 1 ? 0.0 : 6 * (1 - appearEased);
    final lineTravel = travel == AppleWordTravel.enter && !letterRise
        ? travelY * (1 - _appleEase.transform(travelT.clamp(0.0, 1.0)))
        : 0.0;
    canvas.save();
    canvas.clipRect(
      overflow
          ? Rect.fromLTWH(0, -8, size.width, size.height + 16)
          : Rect.fromLTWH(-96, -96, size.width + slide + 192, size.height + 192),
    );
    canvas.translate(-scroll, dy + appearDy + lineTravel);
    final scale = enterScale.clamp(0.5, 1.0);
    if (scale < 0.999 && placed.isNotEmpty) {
      final left = placed.first.offset.dx;
      final right = placed.last.offset.dx + placed.last.width;
      final cx = (left + right) / 2;
      final cy = placed.first.painter
          .computeDistanceToActualBaseline(TextBaseline.alphabetic);
      canvas.translate(cx, cy);
      canvas.scale(scale);
      canvas.translate(-cx, -cy);
    }
    final shifts = <({double dx, double dy, double opacity})>[
      for (var i = 0; i < placed.length; i++)
        _wordShift(_wordLocal(i, placed.length, travelT), placed[i].word),
    ];
    if (placed.isNotEmpty && appearEased > 0) {
      final dim = unsung.withValues(alpha: unsung.a * appearEased);
      final ink = sung.withValues(alpha: sung.a * appearEased);
      _paintLineTint(canvas, placed, dim, shifts, _scalesFor(placed));
      final revealed = Path();
      var any = false;
      for (var i = 0; i < placed.length; i++) {
        final word = placed[i];
        final shift = shifts[i];
        final progress = travel == AppleWordTravel.exit
            ? 1.0
            : word.word.progressAt(positionMs);
        if (progress <= 0 || shift.opacity <= 0) continue;
        if (progress < 1) continue;
        final origin = word.offset + Offset(shift.dx, shift.dy);
        revealed.addRect(
          Rect.fromLTWH(
            origin.dx,
            origin.dy,
            word.width,
            word.painter.height,
          ),
        );
        any = true;
      }
      if (any) {
        canvas.save();
        canvas.clipPath(revealed);
        _paintLineTint(canvas, placed, ink, shifts, _scalesFor(placed));
        canvas.restore();
      }
      for (var i = 0; i < placed.length; i++) {
        final word = placed[i];
        final shift = shifts[i];
        if (shift.opacity <= 0 || travel == AppleWordTravel.exit) continue;
        final progress = word.word.progressAt(positionMs);
        if (progress <= 0) continue;
        final origin = word.offset + Offset(shift.dx, shift.dy);
        final light = _sungLight(word.word, progress, ink);
        if (progress >= 1) {
          final bounds = Rect.fromLTWH(
            origin.dx,
            origin.dy,
            word.width,
            word.painter.height,
          );
          canvas.saveLayer(
            bounds,
            Paint()..colorFilter = ColorFilter.mode(light, BlendMode.srcIn),
          );
          _paintScaled(canvas, word, origin, _emphasisScale(word.word));
          canvas.restore();
          continue;
        }
        _paintSoftWipe(
          canvas,
          word,
          origin,
          progress,
          light,
          _emphasisScale(word.word),
        );
      }
    }
    final tailHidden =
        overflow && scroll < geo.contentWidth - size.width - 0.5;
    final mark = geo.ellipsis;
    if ((geo.truncated || tailHidden) &&
        travel == AppleWordTravel.rest &&
        appearEased > 0 &&
        placed.isNotEmpty &&
        mark != null) {
      final last = placed.last;
      final x = tailHidden
          ? scroll + size.width - mark.width
          : mathMin(last.offset.dx + last.width, size.width - mark.width);
      final origin = Offset(mathMax(0, x), last.offset.dy);
      canvas.saveLayer(
        Rect.fromLTWH(origin.dx, origin.dy, mark.width, mark.height),
        Paint()
          ..colorFilter = ColorFilter.mode(
            unsung.withValues(alpha: unsung.a * appearEased),
            BlendMode.srcIn,
          ),
      );
      LyricFrameStats.saveLayers++;
      mark.paint(canvas, origin);
      canvas.restore();
    }
    if (castGlow) _publishGlow(placed, shifts);
    canvas.restore();
  }

  void _publishGlow(
    List<_PlacedWord> placed,
    List<({double dx, double dy, double opacity})> shifts,
  ) {
    final stamps = <LyricGlowStamp>[];
    for (var i = 0; i < placed.length; i++) {
      if (shifts[i].opacity <= 0 || travel == AppleWordTravel.exit) continue;
      final progress = wordProgress(placed[i].word);
      if (progress <= 0) continue;
      stamps.add(
        LyricGlowStamp(
          local: placed[i].offset + Offset(shifts[i].dx, shifts[i].dy),
          painter: placed[i].painter,
          width: placed[i].width,
          scale: _emphasisScale(placed[i].word),
          energy: _glowEnergy(placed[i].word, progress),
          light: _sungLight(placed[i].word, progress, sung),
        ),
      );
    }
    LyricGlowFrame.publish(stamps);
  }

  double wordProgress(LyricWord word) => word.progressAt(positionMs);

  List<double> _scalesFor(List<_PlacedWord> placed) => [
    for (final word in placed) _emphasisScale(word.word),
  ];

  void _paintLineTint(
    Canvas canvas,
    List<_PlacedWord> placed,
    Color color,
    List<({double dx, double dy, double opacity})> shifts,
    List<double> scales,
  ) {
    if (placed.isEmpty) return;
    var bounds = Rect.zero;
    final origins = <Offset>[];
    for (var i = 0; i < placed.length; i++) {
      final word = placed[i];
      final shift = shifts[i];
      final origin = word.offset + Offset(shift.dx, shift.dy);
      origins.add(origin);
      final rect = Rect.fromLTWH(
        origin.dx,
        origin.dy,
        word.painter.width,
        word.painter.height,
      );
      bounds = bounds.isEmpty ? rect : bounds.expandToInclude(rect);
    }
    canvas.saveLayer(
      bounds,
      Paint()..colorFilter = ColorFilter.mode(color, BlendMode.srcIn),
    );
    LyricFrameStats.saveLayers++;
    for (var i = 0; i < placed.length; i++) {
      _paintScaled(canvas, placed[i], origins[i], scales[i]);
    }
    canvas.restore();
  }

  void _paintScaled(
    Canvas canvas,
    _PlacedWord word,
    Offset origin,
    double scale,
  ) {
    if ((scale - 1).abs() < 0.004) {
      word.painter.paint(canvas, origin);
      return;
    }
    final pivot = origin + Offset(word.width / 2, word.painter.height / 2);
    canvas.save();
    canvas.translate(pivot.dx, pivot.dy);
    canvas.scale(scale);
    canvas.translate(-pivot.dx, -pivot.dy);
    word.painter.paint(canvas, origin);
    canvas.restore();
  }

  
  
  void _paintSoftWipe(
    Canvas canvas,
    _PlacedWord word,
    Offset origin,
    double progress,
    Color ink,
    double scale,
  ) {
    final height = word.painter.height;
    final fade = math.max(8.0, height * 0.55);
    final edge = origin.dx + word.width * progress.clamp(0.0, 1.0);
    final bounds = Rect.fromLTWH(
      origin.dx - 4,
      origin.dy - 4,
      word.width + 8,
      height + 8,
    );
    canvas.saveLayer(bounds, Paint());
    LyricFrameStats.saveLayers++;
    _paintScaled(canvas, word, origin, scale);
    canvas.drawRect(
      bounds.inflate(fade),
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = ui.Gradient.linear(
          Offset(edge - fade, origin.dy),
          Offset(edge + fade * 0.15, origin.dy),
          const [Color(0xFFFFFFFF), Color(0x00FFFFFF)],
        ),
    );
    canvas.drawRect(
      bounds.inflate(fade),
      Paint()
        ..blendMode = BlendMode.srcIn
        ..color = ink,
    );
    canvas.restore();
  }

  void _paintTinted(
    Canvas canvas,
    TextPainter painter,
    Offset origin,
    Color color,
  ) {
    final rect = Rect.fromLTWH(
      origin.dx,
      origin.dy,
      painter.width,
      painter.height,
    );
    canvas.saveLayer(
      rect,
      Paint()..colorFilter = ColorFilter.mode(color, BlendMode.srcIn),
    );
    painter.paint(canvas, origin);
    canvas.restore();
  }

  double _wordLocal(int index, int count, double t) {
    if (travel == AppleWordTravel.rest || count <= 0) return 1;
    if (travel == AppleWordTravel.enter && !letterRise) {
      return t.clamp(0.0, 1.0);
    }
    final lead = count <= 1 ? 0.0 : 0.42;
    final order = travel == AppleWordTravel.exit ? count - 1 - index : index;
    final start = count <= 1 ? 0.0 : (order / (count - 1)) * lead;
    return ((t - start) / (1 - lead)).clamp(0.0, 1.0);
  }

  double _noteLength(LyricWord word) {
    final note = mathMax(1.0, (word.endMs - word.startMs).toDouble());
    return (note / 1800).clamp(0.0, 1.0);
  }

  double _floatT(LyricWord word) {
    final elapsed = positionMs - word.startMs;
    if (elapsed <= 0) return 0;
    final note = mathMax(1.0, (word.endMs - word.startMs).toDouble());
    final dur = mathMax(_floatMinMs, note);
    return (elapsed / dur).clamp(0.0, 1.0);
  }

  
  
  double _liftFor(LyricWord word) {
    final t = _floatT(word);
    if (t <= 0) return 0;
    return (style.fontSize ?? 18) * _floatEm * Curves.easeOut.transform(t);
  }

  double _emphasisScale(LyricWord word) {
    final t = _floatT(word);
    if (t <= 0) return 1;
    return 1 + Curves.easeOut.transform(t) * (0.025 + 0.04 * _noteLength(word));
  }

  
  
  double _glowEnergy(LyricWord word, double progress) {
    final lit = progress.clamp(0.0, 1.0);
    return lit * (0.28 + 0.72 * _noteLength(word));
  }

  Color _sungLight(LyricWord word, double progress, Color ink) {
    final energy = _glowEnergy(word, progress);
    final lifted = Color.lerp(ink, const Color(0xFFFFFFFF), 0.2 + 0.75 * energy)!;
    return lifted.withValues(alpha: ink.a);
  }

  ({double dx, double dy, double opacity}) _wordShift(
    double local,
    LyricWord word,
  ) {
    final eased = _appleEase.transform(local.clamp(0.0, 1.0));
    final lift = _liftFor(word);
    return switch (travel) {
      
      
      AppleWordTravel.exit => (
        dx: slide * eased,
        
        
        dy: travelY * eased - lift * (1 - eased),
        opacity: 1.0,
      ),
      AppleWordTravel.enter => (
        dx: 0.0,
        
        
        
        dy: (letterRise ? travelY * (1 - eased) : 0) - lift * eased,
        opacity: 1.0,
      ),
      AppleWordTravel.rest => (dx: 0.0, dy: -lift, opacity: 1.0),
    };
  }

  void _paintRun(Canvas canvas, Size size, String text, Color color) {
    final painter = _LyricLayoutCache.run(
      text: text,
      style: style,
      direction: direction,
      scaler: scaler,
      locale: locale,
      align: align,
      maxLines: maxLines,
      maxWidth: size.width,
    );
    final dy = ((size.height - painter.height) / 2).clamp(0.0, size.height);
    _paintTinted(canvas, painter, Offset(0, dy), color);
  }

  @override
  bool shouldRepaint(_WordLinePainter oldDelegate) =>
      oldDelegate.positionMs != positionMs ||
      oldDelegate.line != line ||
      oldDelegate.sung != sung ||
      oldDelegate.unsung != unsung ||
      oldDelegate.style != style ||
      oldDelegate.nothing != nothing ||
      oldDelegate.maxLines != maxLines ||
      oldDelegate.travel != travel ||
      oldDelegate.travelT != travelT ||
      oldDelegate.travelY != travelY ||
      oldDelegate.enterScale != enterScale ||
      oldDelegate.appear != appear ||
      oldDelegate.letterRise != letterRise ||
      oldDelegate.castGlow != castGlow ||
      oldDelegate.slide != slide ||
      oldDelegate.follow != follow;

  
  
  
  double _followScroll(
    List<_PlacedWord> placed,
    double width,
    double contentWidth,
  ) {
    const leadMs = 700.0;
    final look = positionMs + leadMs;
    var focus = 0.0;
    for (final word in placed) {
      if (look < word.word.startMs) break;
      if (look >= word.word.endMs) {
        focus = word.offset.dx + word.width;
        continue;
      }
      focus = word.offset.dx + word.width * word.word.progressAt(look);
      break;
    }
    final tail = mathMax(0.0, contentWidth - width);
    return (focus - width * 0.62).clamp(0.0, tail);
  }
}

class LyricGlowStamp {
  const LyricGlowStamp({
    required this.local,
    required this.painter,
    required this.width,
    required this.scale,
    required this.energy,
    required this.light,
  });

  final Offset local;
  final TextPainter painter;
  final double width;
  final double scale;
  final double energy;
  final Color light;
}



class LyricGlowFrame {
  static final anchor = GlobalKey();
  static List<LyricGlowStamp> stamps = const [];

  static void publish(List<LyricGlowStamp> next) {
    stamps = next;
  }
}

class LyricGlowOverlay extends SingleChildRenderObjectWidget {
  const LyricGlowOverlay({super.key});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderLyricGlow();
}

class _RenderLyricGlow extends RenderProxyBox {
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) => false;

  @override
  void paint(PaintingContext context, Offset offset) {
    final anchor = LyricGlowFrame.anchor.currentContext?.findRenderObject();
    final stamps = LyricGlowFrame.stamps;
    if (anchor is! RenderBox || !anchor.hasSize || !anchor.attached) return;
    if (stamps.isEmpty) return;
    final origin = globalToLocal(anchor.localToGlobal(Offset.zero));
    final canvas = context.canvas;
    canvas.save();
    canvas.translate(offset.dx + origin.dx, offset.dy + origin.dy);
    for (final stamp in stamps) {
      if (stamp.energy < 0.03) continue;
      final height = stamp.painter.height;
      final sigma = height * (0.12 + 0.9 * stamp.energy);
      final bounds = Rect.fromLTWH(
        stamp.local.dx,
        stamp.local.dy,
        stamp.width,
        height,
      ).inflate(sigma * 3);
      canvas.saveLayer(
        bounds,
        Paint()
          ..blendMode = BlendMode.plus
          ..imageFilter = ui.ImageFilter.blur(
            sigmaX: sigma,
            sigmaY: sigma,
            tileMode: TileMode.decal,
          )
          ..colorFilter = ColorFilter.mode(
            stamp.light.withValues(alpha: 0.22 + 0.55 * stamp.energy),
            BlendMode.srcIn,
          ),
      );
      final pivot = stamp.local + Offset(stamp.width / 2, height / 2);
      canvas.save();
      canvas.translate(pivot.dx, pivot.dy);
      canvas.scale(stamp.scale);
      canvas.translate(-pivot.dx, -pivot.dy);
      stamp.painter.paint(canvas, stamp.local);
      canvas.restore();
      canvas.restore();
    }
    canvas.restore();
  }
}
