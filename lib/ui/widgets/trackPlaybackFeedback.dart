part of 'trackControls.dart';


extension _TrackPlaybackFeedback on _ContinuousTrackControlsState {
  bool get _displayPlaying => _playback.displayPlaying();

  void _onPlaybackIntent() {
    if (mounted) _onPlaybackIntentFrame();
  }

  void _handlePlaybackFeedback() {
    _handleTimelineAvailability();
    _playback.onSnapshot();
  }

  void _togglePlaying() => _playback.toggle();
}
