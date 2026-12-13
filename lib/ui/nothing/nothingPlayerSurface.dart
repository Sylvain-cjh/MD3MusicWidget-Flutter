import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/appState.dart';
import '../../core/appModels.dart';
import '../../core/appUiStyle.dart';
import '../../core/mediaProvider.dart';
import '../widgets/musicLyricsPanel.dart';
import '../widgets/smoothRoundedClip.dart';
import '../widgets/performanceMonitorPanel.dart';
import '../playbackFeedbackController.dart';
import 'dotMatrixCover.dart';

part 'nothingLayouts.dart';
part 'nothingHeader.dart';
part 'nothingArtwork.dart';
part 'nothingProgress.dart';
part 'nothingTransport.dart';
part 'nothingSpectrum.dart';







class NothingPlayerSurface extends StatelessWidget {
  const NothingPlayerSurface({
    super.key,
    required this.isVertical,
    required this.spectrumVisible,
    required this.lyricsVisible,
  });

  final bool isVertical;
  final bool spectrumVisible;
  final bool lyricsVisible;

  @override
  Widget build(BuildContext context) {
    final scheme = AppState.currentScheme;
    final hairline = scheme.outlineVariant;
    final secondary = scheme.onSurfaceVariant;
    final disabled = scheme.outline;
    return Material(
      color: scheme.surface,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: const EdgeInsets.all(NothingTokens.spaceMd),
            child: isVertical
                ? _NothingVertical(
                    scheme: scheme,
                    hairline: hairline,
                    secondary: secondary,
                    disabled: disabled,
                    spectrumVisible: spectrumVisible,
                    lyricsVisible: lyricsVisible,
                  )
                : _NothingHorizontal(
                    scheme: scheme,
                    hairline: hairline,
                    secondary: secondary,
                    disabled: disabled,
                    spectrumVisible: spectrumVisible,
                    lyricsVisible: lyricsVisible,
                  ),
          ),
        ],
      ),
    );
  }
}

bool get _hasTrack =>
    AppState.currentPlatformTrack != null ||
    AppState.playbackDurationMs > 0 ||
    AppState.isPlaying;
