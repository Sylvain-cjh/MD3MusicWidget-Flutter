part of 'nothingPlayerSurface.dart';



class _NothingEyebrow extends StatelessWidget {
  const _NothingEyebrow({
    required this.secondary,
    required this.disabled,
    this.spectrum = false,
  });

  final Color secondary;
  final Color disabled;
  final bool spectrum;

  @override
  Widget build(BuildContext context) {
    final playing = AppState.isPlaying;
    final source = AppState.captureRoute.name.toUpperCase();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Row(
      children: [
        
        
        
        
        TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: playing ? NothingTokens.accent : disabled),
          duration: NothingMotion.scale(
            NothingMotion.quick,
            reduceMotion: reduceMotion,
          ),
          curve: NothingMotion.curve,
          builder: (context, color, _) => Container(
            width: 4,
            height: 4,
            margin: const EdgeInsets.only(right: NothingTokens.spaceSm),
            child: ColoredBox(color: color ?? disabled),
          ),
        ),
        Text(
          playing ? 'NOW PLAYING' : 'PAUSED',
          style: NothingTokens.mono(
            const TextStyle(),
            fontSize: NothingTokens.labelSize,
            color: secondary,
          ),
        ),
        const SizedBox(width: NothingTokens.spaceSm),
        if (spectrum)
          Padding(
            padding: const EdgeInsets.only(right: NothingTokens.spaceSm),
            child: SizedBox(
              width: 64,
              height: 12,
              child: _NothingDotSpectrum(
                color: secondary,
                muted: disabled,
                rows: 3,
              ),
            ),
          ),
        Expanded(
          child: Text(
            source,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: NothingTokens.mono(
              const TextStyle(),
              fontSize: NothingTokens.labelSize,
              color: secondary,
            ),
          ),
        ),
      ],
    );
  }
}



class _NothingTitle extends StatelessWidget {
  const _NothingTitle({required this.color, required this.vertical});

  final Color color;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final text = AppState.trackTitle.trim();
    return _NothingSwapText(
      value: text.isEmpty ? 'Nothing on' : text,
      builder: (label) => Text(
        label,
        maxLines: vertical ? 2 : 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: NothingTokens.displayFont,
          fontFamilyFallback: NothingTokens.fontFallback,
          fontSize: vertical ? 26 : 20,
          height: 1.12,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.01,
          color: color,
        ),
      ),
    );
  }
}

class _NothingArtist extends StatelessWidget {
  const _NothingArtist({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final artist = AppState.artistName.trim();
    return _NothingSwapText(
      value: artist.isEmpty ? '—' : artist,
      builder: (label) => Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: NothingTokens.displayFont,
          fontFamilyFallback: NothingTokens.fontFallback,
          fontSize: NothingTokens.bodySmSize,
          height: 1.3,
          color: color,
        ),
      ),
    );
  }
}





class _NothingSwapText extends StatelessWidget {
  const _NothingSwapText({required this.value, required this.builder});

  final String value;
  final Widget Function(String value) builder;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: NothingMotion.scale(
        NothingMotion.content,
        reduceMotion: reduceMotion,
      ),
      switchInCurve: NothingMotion.enter,
      switchOutCurve: NothingMotion.exit,
      layoutBuilder: (current, previous) => Stack(
        alignment: AlignmentDirectional.topStart,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.08),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: KeyedSubtree(key: ValueKey<String>(value), child: builder(value)),
    );
  }
}
