import 'package:flutter/material.dart';
import '../../core/appState.dart';
import '../../core/appUiStyle.dart';
import 'mediaMotionTokens.dart';



class SettingsDisclosure extends StatefulWidget {
  final bool open;
  final Axis axis;
  final bool fromLeft;
  final Widget child;
  final ValueChanged<bool>? onSettled;
  const SettingsDisclosure({
    super.key,
    required this.open,
    required this.axis,
    this.fromLeft = false,
    required this.child,
    this.onSettled,
  });
  @override
  State<SettingsDisclosure> createState() => _SettingsDisclosureState();
}

class _SettingsDisclosureState extends State<SettingsDisclosure>
    with SingleTickerProviderStateMixin {
  late final _progress = AnimationController(
    vsync: this,
    value: widget.open ? 1 : 0,
  );
  bool _reduced = false;
  bool _initialized = false;
  int _generation = 0;
  void _update() {
    final generation = ++_generation;
    final open = widget.open;
    final target = widget.open ? 1.0 : 0.0;
    if (_reduced) {
      _progress.value = target;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && generation == _generation) widget.onSettled?.call(open);
      });
    } else {
      
      
      
      final bool nothing = AppState.isNothingStyle;
      
      
      _progress
          .animateTo(
            target,
            duration: nothing
                ? (open ? NothingMotion.surface : NothingMotion.section)
                : (open
                      ? MediaMotionTokens.settingsDisclosure
                      : const Duration(milliseconds: 240)),
            curve: nothing
                ? (open ? NothingMotion.curve : NothingMotion.enter)
                : (open
                      ? MediaMotionTokens.settingsSurfaceCurve
                      : const Cubic(0.22, 1, 0.32, 1)),
          )
          .orCancel
          .then(
            (_) {
              if (mounted && generation == _generation) {
                widget.onSettled?.call(open);
              }
            },
            onError: (Object error) {
              if (error is! TickerCanceled) {
                FlutterError.reportError(
                  FlutterErrorDetails(
                    exception: error,
                    library: 'settings disclosure',
                  ),
                );
              }
            },
          );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (!_initialized || reduced != _reduced) {
      _initialized = true;
      _reduced = reduced;
      _update();
    }
  }

  @override
  void didUpdateWidget(SettingsDisclosure oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.open != widget.open) _update();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    excluding: !widget.open,
    child: ExcludeFocus(
      excluding: !widget.open,
      child: IgnorePointer(
        ignoring: !widget.open,
        child: AnimatedBuilder(
          animation: _progress,
          child: widget.child,
          builder: (context, child) {
            final position = _progress.value;
            final travel = _reduced ? 0.0 : 22 * (1 - position);
            final towardPlayer = widget.axis == Axis.vertical
                ? Offset(0, widget.open ? travel * 0.35 : -travel)
                : Offset(
                    widget.fromLeft
                        ? (widget.open ? -travel * 0.35 : travel)
                        : (widget.open ? travel * 0.35 : -travel),
                    0,
                  );
            if (!AppState.isNothingStyle) {
              
              
              return TickerMode(
                enabled: widget.open || _progress.isAnimating,
                child: ClipRect(
                  child: Opacity(
                    opacity: position.clamp(0.0, 1.0),
                    child: Transform.translate(
                      offset: towardPlayer,
                      child: child,
                    ),
                  ),
                ),
              );
            }
            
            
            
            return TickerMode(
              enabled: widget.open || _progress.isAnimating,
              child: ClipRect(
                clipper: _SettingsRevealClipper(
                  axis: widget.axis,
                  fromLeft: widget.fromLeft,
                  progress: _reduced ? 1.0 : position,
                ),
                child: Transform.translate(offset: towardPlayer, child: child),
              ),
            );
          },
        ),
      ),
    ),
  );
  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }
}



class _SettingsRevealClipper extends CustomClipper<Rect> {
  _SettingsRevealClipper({
    required this.axis,
    required this.fromLeft,
    required this.progress,
  });

  final Axis axis;
  final bool fromLeft;
  final double progress;

  @override
  Rect getClip(Size size) {
    final p = progress.clamp(0.0, 1.0);
    if (axis == Axis.vertical) {
      final height = size.height * p;
      
      
      return Rect.fromLTWH(0, 0, size.width, height);
    }
    final width = size.width * p;
    
    
    return Rect.fromLTWH(
      fromLeft ? size.width - width : 0,
      0,
      width,
      size.height,
    );
  }

  @override
  bool shouldReclip(_SettingsRevealClipper oldClipper) =>
      oldClipper.axis != axis ||
      oldClipper.fromLeft != fromLeft ||
      oldClipper.progress != progress;
}
