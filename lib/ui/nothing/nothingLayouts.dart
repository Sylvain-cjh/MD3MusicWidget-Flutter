part of 'nothingPlayerSurface.dart';



class _NothingHorizontal extends StatelessWidget {
  const _NothingHorizontal({
    required this.scheme,
    required this.hairline,
    required this.secondary,
    required this.disabled,
    required this.spectrumVisible,
    required this.lyricsVisible,
  });

  final ColorScheme scheme;
  final Color hairline;
  final Color secondary;
  final Color disabled;
  final bool spectrumVisible;
  final bool lyricsVisible;

  @override
  Widget build(BuildContext context) {
    final controls =
        AppState.showPlaybackControls && !AppState.liveMode && _hasTrack;
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.min(
          constraints.maxHeight,
          constraints.maxWidth * 0.46,
        );
        
        
        
        
        
        final shelf = (constraints.maxHeight * 0.04).clamp(2.0, 12.0);
        
        
        final wideFooter = controls && constraints.maxHeight >= 190;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            
            
            
            
            SizedBox(
              width: side,
              child: Align(
                alignment: Alignment.center,
                child: SizedBox(
                  width: side,
                  height: side,
                  child: _NothingArtwork(
                    ink: scheme.onSurface,
                    hairline: hairline,
                    secondary: secondary,
                    disabled: disabled,
                  ),
                ),
              ),
            ),
            const SizedBox(width: NothingTokens.spaceMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _NothingEyebrow(
                    secondary: secondary,
                    disabled: disabled,
                    spectrum: spectrumVisible,
                  ),
                  if (AppState.performanceMonitorVisible && !AppState.liveMode)
                    const SizedBox(
                      height: 22,
                      child: PerformanceMonitorPanel(
                        bare: true,
                        active: true,
                      ),
                    ),
                  const SizedBox(height: NothingTokens.spaceSm),
                  _NothingTitle(color: scheme.onSurface, vertical: false),
                  const SizedBox(height: 2),
                  _NothingArtist(color: secondary),
                  
                  
                  
                  if (lyricsVisible)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: const MusicLyricsPanel(),
                      ),
                    )
                  else
                    const Spacer(),
                  _NothingProgressLine(
                    scheme: scheme,
                    secondary: secondary,
                    disabled: disabled,
                    vertical: false,
                  ),
                  SizedBox(height: shelf),
                  if (controls)
                    _NothingTransport(
                      scheme: scheme,
                      disabled: disabled,
                      compact: true,
                      showOutput: !wideFooter,
                    )
                  else
                    Text(
                      '[ CONTROLS HIDDEN ]',
                      style: NothingTokens.mono(
                        const TextStyle(),
                        fontSize: NothingTokens.labelSize,
                        color: disabled,
                      ),
                    ),
                  
                  
                  if (wideFooter) ...[
                    const SizedBox(height: 6),
                    _NothingOutputLabel(scheme: scheme),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}



class _NothingVertical extends StatelessWidget {
  const _NothingVertical({
    required this.scheme,
    required this.hairline,
    required this.secondary,
    required this.disabled,
    required this.spectrumVisible,
    required this.lyricsVisible,
  });

  final ColorScheme scheme;
  final Color hairline;
  final Color secondary;
  final Color disabled;
  final bool spectrumVisible;
  final bool lyricsVisible;

  @override
  Widget build(BuildContext context) {
    final controls =
        AppState.showPlaybackControls && !AppState.liveMode && _hasTrack;
    
    
    
    const block = 16.0;
    const tight = 12.0;
    final column = Column(
      
      
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _NothingEyebrow(
          secondary: secondary,
          disabled: disabled,
          spectrum: spectrumVisible,
        ),
        if (AppState.performanceMonitorVisible && !AppState.liveMode)
          const SizedBox(
            height: 22,
            child: PerformanceMonitorPanel(bare: true, active: true),
          ),
        const SizedBox(height: block),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              
              
              
              final side = math.min(
                constraints.maxWidth,
                constraints.maxHeight,
              );
              return Center(
                child: SizedBox(
                  key: const ValueKey('nothing_cover'),
                  width: side,
                  height: side,
                  child: _NothingArtwork(
                    ink: scheme.onSurface,
                    hairline: hairline,
                    secondary: secondary,
                    disabled: disabled,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: block),
        _NothingTitle(color: scheme.onSurface, vertical: true),
        const SizedBox(height: 4),
        _NothingArtist(color: secondary),
        if (lyricsVisible) ...[
          const SizedBox(height: tight),
          SizedBox(
          height: AppState.lyricsPresentation == LyricsPresentation.apple
              ? 124
              : 24,
            child: const MusicLyricsPanel(),
          ),
        ],
        const SizedBox(height: tight),
        _NothingProgressLine(
          scheme: scheme,
          secondary: secondary,
          disabled: disabled,
          vertical: true,
        ),
        
        
        const SizedBox(height: 16),
        if (controls)
          KeyedSubtree(
            key: const ValueKey('nothing_transport'),
            child: _NothingTransport(
              scheme: scheme,
              disabled: disabled,
              compact: true,
              stacked: true,
            ),
          )
        else
          Text(
            '[ CONTROLS HIDDEN ]',
            style: NothingTokens.mono(
              const TextStyle(),
              fontSize: NothingTokens.labelSize,
              color: disabled,
            ),
          ),
      ],
    );
    
    
    
    return LayoutBuilder(
      builder: (context, constraints) {
        final floor =
            320.0 +
            (lyricsVisible
                ? (AppState.lyricsPresentation == LyricsPresentation.apple
                      ? 140
                      : 40)
                : 0);
        if (!constraints.maxHeight.isFinite ||
            constraints.maxHeight >= floor) {
          return column;
        }
        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: constraints.maxWidth,
            height: floor,
            child: column,
          ),
        );
      },
    );
  }
}
