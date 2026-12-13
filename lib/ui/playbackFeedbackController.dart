import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/appState.dart';
import '../core/mediaProvider.dart';





class PlaybackFeedbackController extends ChangeNotifier {
  bool? pending;
  bool accepted = false;
  int serial = 0;
  String? contextIdentity;
  Timer? _timer;
  bool _disposed = false;

  bool displayPlaying() => pending ?? AppState.isPlaying;

  void onSnapshot() {
    if (pending != null &&
        ((accepted && pending == AppState.isPlaying) ||
            contextIdentity !=
                AppState.currentPlatformTrack?.contextIdentity)) {
      clear();
    }
  }

  void clear() {
    _timer?.cancel();
    if (_disposed || pending == null) return;
    pending = null;
    notifyListeners();
  }

  void toggle() {
    final token = ++serial;
    final target = !displayPlaying();
    accepted = false;
    contextIdentity = AppState.currentPlatformTrack?.contextIdentity;
    pending = target;
    if (!_disposed) notifyListeners();
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 3), () {
      if (!_disposed && token == serial) clear();
    });
    unawaited(
      AppState.sendCommand(MediaCommand.togglePlayPause).then((ok) {
        if (_disposed || token != serial) return;
        accepted = ok;
        if (!ok || AppState.isPlaying == target) clear();
      }),
    );
  }

  @override
  void dispose() {
    _disposed = true;
    serial++;
    _timer?.cancel();
    super.dispose();
  }
}
