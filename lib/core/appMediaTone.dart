part of 'appState.dart';




final ValueNotifier<Color> _mediaTextColor = ValueNotifier<Color>(Colors.white);
Color? _previousArtworkTone;
Color? _targetArtworkTone;
int _artworkToneChangedAt = 0;
Timer? _mediaTextToneTimer;

Color? _estimateArtworkTone() => Color.lerp(
  _previousArtworkTone,
  _targetArtworkTone,
  ((AppState._playbackClock.elapsedMilliseconds - _artworkToneChangedAt) / 800)
      .clamp(0.0, 1.0),
);

void _setArtworkTone(Color? color) {
  _previousArtworkTone = _targetArtworkTone == null
      ? color
      : _estimateArtworkTone();
  _targetArtworkTone = color;
  _artworkToneChangedAt = AppState._playbackClock.elapsedMilliseconds;
  _mediaTextToneTimer?.cancel();
  _updateMediaTextColorValue();
  if (_previousArtworkTone == _targetArtworkTone) return;
  _mediaTextToneTimer = Timer.periodic(const Duration(milliseconds: 50), (
    timer,
  ) {
    _updateMediaTextColorValue();
    if (AppState._playbackClock.elapsedMilliseconds - _artworkToneChangedAt >=
        800) {
      timer.cancel();
      _mediaTextToneTimer = null;
    }
  });
}

void _finishArtworkToneTransition() {
  _mediaTextToneTimer?.cancel();
  _mediaTextToneTimer = null;
  _previousArtworkTone = _targetArtworkTone;
  _artworkToneChangedAt = AppState._playbackClock.elapsedMilliseconds - 800;
  _updateMediaTextColorValue();
}

Color _estimatedMediaBackdrop() {
  final dark = AppState.themeBrightness == Brightness.dark;
  final scheme = AppState.currentScheme;
  final surface = dark
      ? (AppState.enableGlow
            ? scheme.surfaceContainerLow
            : AppState.enableOledTheme
            ? Colors.black
            : scheme.surfaceContainerHigh)
      : AppState.enableGlow
      ? scheme.surface
      : scheme.surfaceContainerHighest;
  final tone = _estimateArtworkTone();
  final imageColor = AppState.enableGlow && tone != null
      ? Color.alphaBlend(tone, surface)
      : surface;
  final lum = scheme.surface.computeLuminance();
  final opacity = dark
      ? (0.25 + lum * 0.50).clamp(0.25, 0.75)
      : (0.25 + (1 - lum) * 0.40).clamp(0.25, 0.65);
  return Color.alphaBlend(
    (dark ? Colors.black : Colors.white).withValues(alpha: opacity),
    imageColor,
  );
}

Color _readableMediaColor(Color background) =>
    background.computeLuminance() > 0.179 ? Colors.black : Colors.white;

void _updateMediaTextColorValue() =>
    _mediaTextColor.value = _readableMediaColor(_estimatedMediaBackdrop());
