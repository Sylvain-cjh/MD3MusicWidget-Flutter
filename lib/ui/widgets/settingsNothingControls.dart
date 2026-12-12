part of 'settingsPanel.dart';







extension _SettingsNothingControls on _SettingsPanelState {
  
  
  Widget _nothingResetLink({Key? key, required VoidCallback onPressed}) {
    final scheme = AppState.currentScheme;
    return InkWell(
      key: key,
      onTap: onPressed,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Text(
          'RESET',
          style: NothingTokens.mono(
            const TextStyle(),
            fontSize: NothingTokens.labelSize,
            color: scheme.onSurfaceVariant,
          ).copyWith(letterSpacing: 0.14),
        ),
      ),
    );
  }

  Widget _nothingSwitch({
    required bool value,
    required ValueChanged<bool>? onChanged,
  }) {
    final scheme = AppState.currentScheme;
    final enabled = onChanged != null;
    final ink = enabled ? scheme.onSurface : scheme.outline;
    return Semantics(
      toggled: value,
      enabled: enabled,
      child: InkWell(
        onTap: enabled ? () => onChanged(!value) : null,
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        child: Container(
          width: 46,
          height: 26,
          decoration: BoxDecoration(
            color: value ? ink : Colors.transparent,
            border: Border.all(color: ink, width: 1.2),
            borderRadius: BorderRadius.circular(NothingTokens.technicalRadius),
          ),
          child: AnimatedAlign(
            duration: NothingMotion.scale(
              NothingMotion.instant,
              reduceMotion: MediaQuery.disableAnimationsOf(context),
            ),
            curve: NothingMotion.curve,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 18,
              height: 18,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              color: value ? scheme.surface : ink,
            ),
          ),
        ),
      ),
    );
  }

  
  Widget _nothingSegmented<T>(
    List<ButtonSegment<T>> segments,
    T current,
    ValueChanged<T> onSelected, {
    bool disabled = false,
  }) {
    final scheme = AppState.currentScheme;
    final ink = disabled ? scheme.outline : scheme.onSurface;
    return Opacity(
      opacity: disabled ? 0.45 : 1,
      child: Container(
        decoration: BoxDecoration(border: Border.all(color: ink, width: 1.2)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < segments.length; i++)
              IgnorePointer(
                ignoring: disabled,
                child: InkWell(
                  splashFactory: NoSplash.splashFactory,
                  highlightColor: Colors.transparent,
                  onTap: () => onSelected(segments[i].value),
                  child: AnimatedContainer(
                    duration: NothingMotion.scale(
                      NothingMotion.instant,
                      reduceMotion: MediaQuery.disableAnimationsOf(context),
                    ),
                    curve: NothingMotion.curve,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    color: segments[i].value == current
                        ? ink
                        : Colors.transparent,
                    child: DefaultTextStyle.merge(
                      style: NothingTokens.mono(
                        const TextStyle(),
                        fontSize: NothingTokens.labelSize,
                        color: segments[i].value == current
                            ? scheme.surface
                            : scheme.onSurfaceVariant,
                      ),
                      child: segments[i].label ?? const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  
  Widget _nothingSlider({
    required Key sliderKey,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
    VoidCallback? onChangeEnd,
  }) {
    final span = (max - min) == 0 ? 1.0 : (max - min);
    final ratio = ((value - min) / span).clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        void apply(double dx) {
          final width = constraints.maxWidth;
          if (width <= 0) return;
          final t = (dx / width).clamp(0.0, 1.0);
          onChanged(min + span * t);
        }

        return GestureDetector(
          key: sliderKey,
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) => apply(details.localPosition.dx),
          onHorizontalDragUpdate: (details) => apply(details.localPosition.dx),
          onHorizontalDragEnd: (_) => onChangeEnd?.call(),
          child: SizedBox(
            height: 30,
            width: double.infinity,
            child: CustomPaint(
              painter: _NothingSliderPainter(
                ratio: ratio,
                ink: AppState.currentScheme.onSurface,
                muted: AppState.currentScheme.outlineVariant,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NothingSliderPainter extends CustomPainter {
  _NothingSliderPainter({
    required this.ratio,
    required this.ink,
    required this.muted,
  });

  final double ratio;
  final Color ink;
  final Color muted;

  static const int segments = 24;

  @override
  void paint(Canvas canvas, Size size) {
    const gap = 2.0;
    final trackTop = size.height / 2 - 2;
    final trackHeight = 4.0;
    final segmentWidth = size.width / segments;
    final filled = (ratio * segments).ceil();
    final paint = Paint();
    for (var i = 0; i < segments; i++) {
      paint.color = i < filled ? ink : muted;
      final left = i * segmentWidth;
      canvas.drawRect(
        Rect.fromLTWH(
          left + (i == 0 ? 0 : gap / 2),
          trackTop,
          segmentWidth - (i == 0 || i == segments - 1 ? gap / 2 : gap),
          trackHeight,
        ),
        paint,
      );
    }
    
    final x = (ratio * size.width).clamp(1.5, size.width - 1.5);
    canvas.drawRect(
      Rect.fromLTWH(x - 1.5, size.height / 2 - 11, 3, 22),
      Paint()..color = ink,
    );
  }

  @override
  bool shouldRepaint(_NothingSliderPainter oldDelegate) =>
      oldDelegate.ratio != ratio ||
      oldDelegate.ink != ink ||
      oldDelegate.muted != muted;
}




class _NothingSelect<T> extends StatefulWidget {
  const _NothingSelect({
    super.key,
    required this.value,
    required this.entries,
    required this.onSelected,
  });

  final T value;
  final List<DropdownMenuEntry<T>> entries;
  final ValueChanged<T> onSelected;

  @override
  State<_NothingSelect<T>> createState() => _NothingSelectState<T>();
}

class _NothingSelectState<T> extends State<_NothingSelect<T>> {
  bool _open = false;

  String _labelOf(T value) {
    for (final entry in widget.entries) {
      if (entry.value == value) return entry.label;
    }
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = AppState.currentScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: () => setState(() => _open = !_open),
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          child: Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              border: Border.all(color: scheme.outline, width: 1.2),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _labelOf(widget.value),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: NothingTokens.mono(
                      const TextStyle(),
                      fontSize: NothingTokens.captionSize,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(left: 6),
                  color: _open ? scheme.onSurface : scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
        
        
        ClipRect(
          child: AnimatedSize(
            duration: NothingMotion.scale(
              NothingMotion.quick,
              reduceMotion: MediaQuery.disableAnimationsOf(context),
            ),
            curve: NothingMotion.curve,
            alignment: Alignment.topCenter,
            child: _open
                ? Container(
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(color: scheme.outline, width: 1.2),
                        right: BorderSide(color: scheme.outline, width: 1.2),
                        bottom: BorderSide(color: scheme.outline, width: 1.2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final entry in widget.entries)
                          InkWell(
                            onTap: () {
                              setState(() => _open = false);
                              widget.onSelected(entry.value);
                            },
                            splashFactory: NoSplash.splashFactory,
                            highlightColor: Colors.transparent,
                            child: Container(
                              height: 30,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              color: entry.value == widget.value
                                  ? scheme.onSurface
                                  : Colors.transparent,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                entry.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: NothingTokens.mono(
                                  const TextStyle(),
                                  fontSize: NothingTokens.labelSize,
                                  color: entry.value == widget.value
                                      ? scheme.surface
                                      : scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ),
      ],
    );
  }
}
