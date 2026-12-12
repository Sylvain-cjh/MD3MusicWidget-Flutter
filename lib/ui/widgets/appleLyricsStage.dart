import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/appState.dart';
import '../../core/appUiStyle.dart';
import '../../core/lyricsDocument.dart';








class AppleLyricsStage extends StatefulWidget {
  const AppleLyricsStage({super.key, required this.nothing});

  final bool nothing;

  @override
  State<AppleLyricsStage> createState() => _AppleLyricsStageState();
}


const _appleEase = Cubic(0.23, 1, 0.32, 1);



const _liftMs = 1100.0;
const _liftLeadMs = 90.0;



const _liftEase = Cubic(0.22, 1, 0.36, 1);

enum AppleWordTravel { rest, enter, exit }

class _AppleLyricsStageState extends State<AppleLyricsStage>
    with TickerProviderStateMixin {
  late final Ticker _ticker;
  late final AnimationController _handoff;
  late final AnimationController _widthAnim;
  final _clock = ValueNotifier<double>(0);
  int _index = -2;
  LyricLine? _leaving;
  double _widthFrom = 0;
  double _widthTo = 0;
  bool _widthQueued = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) => _advance());
    _handoff = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 680),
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
    if (next.isFinite && next != _clock.value) _clock.value = next;
    final playing =
        AppState.isPlaying &&
        AppState.playbackPositionKnown &&
        AppState.wordLyricsEnabled;
    if (playing && TickerMode.valuesOf(context).enabled) {
      if (!_ticker.isActive) _ticker.start();
    } else {
      _ticker.stop();
    }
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
        final currentStyle = _currentStyle(scheme);
        final sideStyle = _sideStyle(scheme, played: true);
        final nextStyle = _sideStyle(scheme, played: false);
        
        
        
        final doneText = finished?.text ?? _leaving?.text ?? '';
        final doneW = _textWidth(doneText, sideStyle);
        final playingW = _textWidth(current?.text ?? '', currentStyle) + 36;
        final nextW = _textWidth(upcoming?.text ?? '', nextStyle);
        final want = mathMax(playingW, mathMax(nextW, doneW)).clamp(
          48.0,
          constraints.maxWidth,
        );
        _aimWidth(want);
        final shown = _widthTo == 0 ? want : _shownWidth;
        final slide = mathMax(0.0, shown - doneW);
        const rowH = 32.0;
        const gap = 14.0;
        const midY = rowH + gap;
        const botY = midY + rowH + gap;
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
                  child: _neighbour(upcoming, scheme, dim: false),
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
    final arrivedStyle =
        TextStyle.lerp(sideStyle, currentStyle, colorT) ?? currentStyle;
    final leavingStyle =
        TextStyle.lerp(currentStyle, doneStyle, colorT) ?? currentStyle;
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
            top: botY,
            height: rowH,
            child: ValueListenableBuilder<double>(
              valueListenable: _clock,
              builder: (context, position, _) => LyricWordLine(
                line: current,
                style: arrivedStyle,
                sung: arrivedSung,
                unsung: widget.nothing ? scheme.outline : arrivedUnsung,
                positionMs: position,
                nothing: widget.nothing,
                align: TextAlign.start,
                travel: AppleWordTravel.enter,
                travelT: _handoff.value,
                travelY: midY - botY,
              ),
            ),
          ),
        Positioned(
          left: 0,
          right: 0,
          top: botY,
          height: rowH,
          child: Opacity(
            opacity: t,
            child: _neighbour(upcoming, scheme, dim: false),
          ),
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

  LyricLine? _lineAt(List<LyricLine> lines, int index) {
    if (index < 0 || index >= lines.length) return null;
    final line = lines[index];
    if (line.text.trim().isEmpty) return null;
    return line;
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
      return LyricWordLine(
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

  @override
  Widget build(BuildContext context) {
    final lineHeight = ((style.fontSize ?? 16) * (style.height ?? 1.25)) + 6;
    return SizedBox(
      height: lineHeight,
      width: double.infinity,
      child: CustomPaint(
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
  final TextDirection direction;
  final TextScaler scaler;
  final Locale? locale;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final words = line.words;
    if (words.isEmpty) {
      final eased = _appleEase.transform(_wordLocal(0, 1, travelT));
      final shift = (
        dx: travel == AppleWordTravel.exit
            ? slide * eased
            : travel == AppleWordTravel.enter
            ? -12 * (1 - eased)
            : 0.0,
        dy: travel == AppleWordTravel.rest
            ? 0.0
            : travelY * eased,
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
    final painters = <TextPainter>[];
    for (final word in words) {
      final painter = TextPainter(
        text: TextSpan(
          text: word.text,
          style: style.copyWith(color: sung),
        ),
        textDirection: direction,
        textScaler: scaler,
        locale: locale,
        maxLines: 1,
      )..layout();
      painters.add(painter);
    }
    final lineHeight = painters.fold<double>(
      0,
      (tallest, painter) => painter.height > tallest ? painter.height : tallest,
    );
    const gap = 0.0;
    final placed = <_PlacedWord>[];
    var x = 0.0;
    var row = 0;
    var rowStart = 0;
    for (var i = 0; i < words.length; i++) {
      final width = painters[i].width;
      final piece = width + (x == 0 ? 0 : gap);
      if (x > 0 && x + piece > size.width && row < maxLines - 1) {
        _alignRow(placed, rowStart, placed.length, size.width);
        row++;
        x = 0;
        rowStart = placed.length;
      }
      if (row >= maxLines) break;
      if (travel == AppleWordTravel.rest && x > 0 && x + piece > size.width) {
        break;
      }
      placed.add(
        _PlacedWord(
          words[i],
          Offset(x == 0 ? 0 : x + gap, row * lineHeight),
          painters[i],
          width,
        ),
      );
      x = (x == 0 ? 0 : x + gap) + width;
    }
    _alignRow(placed, rowStart, placed.length, size.width);
    final truncated = placed.length < words.length;
    for (final painter in painters) {
      if (!placed.any((word) => identical(word.painter, painter))) {
        painter.dispose();
      }
    }
    final blockHeight = (row + 1) * lineHeight;
    final dy = ((size.height - blockHeight) / 2).clamp(0.0, size.height);
    canvas.save();
    canvas.clipRect(
      Rect.fromLTWH(-40, -96, size.width + slide + 64, size.height + 160),
    );
    canvas.translate(0, dy);
    for (var i = 0; i < placed.length; i++) {
      final word = placed[i];
      final shift = _wordShift(
        _wordLocal(i, placed.length, travelT),
        word.word,
      );
      final origin = word.offset + Offset(shift.dx, shift.dy);
      final dim = unsung.withValues(alpha: unsung.a * shift.opacity);
      final ink = sung.withValues(alpha: sung.a * shift.opacity);
      word.painter.text = TextSpan(
        text: word.word.text,
        style: style.copyWith(color: dim),
      );
      word.painter.layout();
      word.painter.paint(canvas, origin);
      final progress = travel == AppleWordTravel.exit
          ? 1.0
          : word.word.progressAt(positionMs);
      if (progress <= 0 || shift.opacity <= 0) continue;
      canvas.save();
      final revealed = word.width * progress.clamp(0.0, 1.0);
      canvas.clipRect(
        Rect.fromLTWH(origin.dx, origin.dy, revealed, word.painter.height),
      );
      word.painter.text = TextSpan(
        text: word.word.text,
        style: style.copyWith(color: ink),
      );
      word.painter.layout();
      word.painter.paint(canvas, origin);
      canvas.restore();
    }
    if (truncated && travel == AppleWordTravel.rest && placed.isNotEmpty) {
      final last = placed.last;
      final mark = TextPainter(
        text: TextSpan(text: '…', style: style.copyWith(color: unsung)),
        textDirection: direction,
        textScaler: scaler,
        locale: locale,
        maxLines: 1,
      )..layout();
      final x = mathMin(last.offset.dx + last.width, size.width - mark.width);
      mark.paint(canvas, Offset(mathMax(0, x), last.offset.dy));
      mark.dispose();
    }
    canvas.restore();
    for (final word in placed) {
      word.painter.dispose();
    }
  }

  double _wordLocal(int index, int count, double t) {
    if (travel == AppleWordTravel.rest || count <= 0) return 1;
    final lead = count <= 1 ? 0.0 : 0.42;
    final order = travel == AppleWordTravel.exit ? count - 1 - index : index;
    final start = count <= 1 ? 0.0 : (order / (count - 1)) * lead;
    return ((t - start) / (1 - lead)).clamp(0.0, 1.0);
  }

  double _liftFor(LyricWord word) {
    final elapsed = positionMs - (word.startMs - _liftLeadMs);
    if (elapsed <= 0) return 0;
    final sung = mathMax(1.0, (word.endMs - word.startMs).toDouble());
    final span = mathMax(_liftMs, sung + _liftLeadMs);
    final t = (elapsed / span).clamp(0.0, 1.0);
    return (style.fontSize ?? 18) * 0.16 * _liftEase.transform(t);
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
        dy: travelY * eased,
        opacity: 1.0,
      ),
      AppleWordTravel.enter => (
        dx: -12 * (1 - eased),
        dy: (travelY == 0 ? 16 * (1 - eased) : travelY * eased) - lift * eased,
        opacity: 1.0,
      ),
      AppleWordTravel.rest => (dx: 0.0, dy: -lift, opacity: 1.0),
    };
  }

  void _paintRun(Canvas canvas, Size size, String text, Color color) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: style.copyWith(color: color),
      ),
      textDirection: direction,
      textScaler: scaler,
      locale: locale,
      textAlign: align,
      maxLines: maxLines,
      ellipsis: '…',
    )..layout(maxWidth: size.width);
    final dy = ((size.height - painter.height) / 2).clamp(0.0, size.height);
    painter.paint(canvas, Offset(0, dy));
    painter.dispose();
  }

  void _alignRow(List<_PlacedWord> placed, int start, int end, double width) {
    if (align == TextAlign.start || start >= end) return;
    final right = placed[end - 1].offset.dx + placed[end - 1].width;
    final shift = align == TextAlign.center
        ? (width - right) / 2
        : width - right;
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
      oldDelegate.slide != slide;
}
