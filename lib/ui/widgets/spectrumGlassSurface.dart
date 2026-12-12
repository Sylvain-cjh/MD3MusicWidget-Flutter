import 'package:flutter/material.dart';

import '../../core/appState.dart';
import 'mediaGeometry.dart';
import 'smoothRoundedClip.dart';

class SpectrumGlassSurface extends StatelessWidget {
  final Widget child;

  const SpectrumGlassSurface({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final scheme = AppState.currentScheme;
    return SmoothRoundedClip.mediaStrip(
      child: ColoredBox(color: MediaStripGlass.veil(scheme), child: child),
    );
  }
}
