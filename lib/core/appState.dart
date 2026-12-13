import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';
import 'blurredArtworkProvider.dart';
import 'appTypography.dart';
import 'appUiStyle.dart';
import 'audioOutputs.dart';

import 'mediaProvider.dart';
import 'mediaCaptureBackend.dart';
import 'musicFetcherBackend.dart';
import 'nativeMediaBackend.dart';
import 'lyricsCoordinator.dart';
import 'lyricsHighlight.dart';
export 'lyricsHighlight.dart';
import 'localLrcLyricsProvider.dart';
import 'lrclibLyricsProvider.dart';
import 'qqMusicLyricsProvider.dart';
import 'neteaseLyricsProvider.dart';
import 'amllLyricsProvider.dart';
import 'lyricsFallbackChain.dart';
import 'neteasePlaylistQueueProvider.dart';
import 'platformProvider.dart';
import 'localPlaylistQueueProvider.dart';
import 'qqMusicPlaylistQueueProvider.dart';
import 'queueCoordinator.dart';
import 'systemPerformanceProvider.dart';
import 'nextUpPreviewController.dart';
import 'persistentCache.dart';
import 'lyricsDiskCache.dart';
import 'trackNavigationDirection.dart';
import 'appModels.dart';



export 'appModels.dart';
part 'appSettingsPersistence.dart';
part 'appMediaTone.dart';
part 'appWindowMetrics.dart';

class AppState {
  static Future<void> Function()? externalMediaStopper;
  static int fetcherPid = 0;
  static String trackTitle = "未在播放";
  static String artistName = "无媒体会话";
  static MediaCaptureRoute captureRoute = MediaCaptureRoute.smtc;
  static String trackVersion = "";
  static bool isPlaying = false;
  static int mediaCapabilities = MediaCapability.smtcDefault;
  static String selectedSourceAppId = '';
  static String localLyricsDirectory = '';
  static String playlistFilePath = '';
  static String qqPlaylistLink = '';
  static String neteasePlaylistLink = '';
  static String selectedQueueProviderId = '';
  static bool get hasPlaylistConfigured =>
      playlistFilePath.isNotEmpty ||
      qqPlaylistLink.isNotEmpty ||
      neteasePlaylistLink.isNotEmpty;
  static bool showNextUp = false;
  static int nextUpLeadSeconds = 20;
  static bool? isShuffleActive;
  static String autoRepeatMode = '';
  static PlatformTrack? currentPlatformTrack;
  static final trackNavigation = TrackNavigationDirection();
  static final LrclibLyricsProvider _lrclibLyrics = LrclibLyricsProvider(
    cache: LyricsDiskCache(lyricsCacheStore),
  );
  static final AmllLyricsProvider _amllLyrics = AmllLyricsProvider();
  static final _lyricsFallback = LyricsFallbackChain(
    id: 'amll',
    sources: [_amllLyrics, _lrclibLyrics],
  );
  static final QqMusicPlaylistQueueProvider _qqPlaylist =
      QqMusicPlaylistQueueProvider(playlistInput: () => qqPlaylistLink);
  static final NeteasePlaylistQueueProvider _neteasePlaylist =
      NeteasePlaylistQueueProvider(playlistInput: () => neteasePlaylistLink);
  static final PlatformProviderRegistry platformProviders =
      PlatformProviderRegistry()
        ..register(_lrclibLyrics)
        ..register(LocalLrcLyricsProvider(() => localLyricsDirectory))
        ..register(
          QqMusicLyricsProvider(
            fallback: _lyricsFallback,
            wordFallback: _amllLyrics,
          ),
        )
        ..register(
          NeteaseLyricsProvider(
            fallback: _lyricsFallback,
            wordFallback: _amllLyrics,
          ),
        )
        ..register(_lyricsFallback)
        ..register(_qqPlaylist)
        ..register(_neteasePlaylist)
        ..register(LocalPlaylistQueueProvider(() => playlistFilePath));
  static int lyricsCacheLimitMiB = 16;
  static bool usePersistentCaches = true;
  static int backgroundCacheLimitMiB = 128;
  static final Directory _cacheRoot = Directory(
    '${Platform.environment['LOCALAPPDATA'] ?? Platform.environment['HOME'] ?? Directory.systemTemp.path}${Platform.pathSeparator}MD3MusicWidget${Platform.pathSeparator}cache-v1',
  );
  static String customCacheDirectory = '';
  static Future<void> _cacheDirectoryTail = Future.value();
  static String get cacheDirectoryPath =>
      lyricsCacheStore.directory.parent.path;
  static final PersistentCache lyricsCacheStore = PersistentCache(
    isEnabled: () => usePersistentCaches,
    directory: Directory('${_cacheRoot.path}${Platform.pathSeparator}lyrics'),
    limitBytes: () => lyricsCacheLimitMiB * 1024 * 1024,
    maximumEntryBytes: 2 * 1024 * 1024,
  );
  static final PersistentCache backgroundCacheStore = PersistentCache(
    isEnabled: () => usePersistentCaches,
    directory: Directory(
      '${_cacheRoot.path}${Platform.pathSeparator}background',
    ),
    limitBytes: () => backgroundCacheLimitMiB * 1024 * 1024,
  );
  static final LyricsCoordinator lyrics = LyricsCoordinator(
    platformProviders,
    cache: LyricsDiskCache(lyricsCacheStore),
    maximumAttempts: 3,
    retryMissing: true,
    preferWordTimings: () => wordLyricsEnabled,
  );
  static final QueueCoordinator queue = QueueCoordinator(
    platformProviders,
    maximumAttempts: 3,
  );

  static void refreshLyrics({bool force = false}) {
    unawaited(
      lyrics.setTrack(
        showLyrics ? currentPlatformTrack : null,
        providerId:
            lyricBinding[currentPlatformTrack?.contextIdentity] ??
            lyricsProviderChoice.name,
        force: force,
        positionMs: lyricsPlaybackPositionMs,
      ),
    );
  }

  static void refreshQueue({bool force = false}) {
    _refreshQueueCandidate(force: force);
    _nextUpPreviewController?.refresh();
  }

  static void _refreshQueueCandidate({bool force = false}) {
    if (force) {
      _qqPlaylist.invalidate();
      _neteasePlaylist.invalidate();
    }
    unawaited(
      queue.setTrack(
        showNextUp ? currentPlatformTrack : null,
        enabled: showNextUp,
        force: force,
        providerId: _selectedQueueId,
      ),
    );
  }

  static String? get _selectedQueueId =>
      selectedQueueProviderId.isEmpty ? null : selectedQueueProviderId;

  static PlatformQueueItem? get nextQueueItem {
    if (!showNextUp ||
        captureRoute == MediaCaptureRoute.neteaseUia ||
        isShuffleActive == true ||
        autoRepeatMode == 'track') {
      return null;
    }
    return queue
        .queueForTrack(currentPlatformTrack, providerId: _selectedQueueId)
        ?.nextItem(wrap: autoRepeatMode == 'list');
  }

  static bool get shouldPreviewNext {
    if (!isPlaying ||
        !_playbackPositionKnown ||
        nextQueueItem == null ||
        playbackDurationMs <= 0) {
      return false;
    }
    final remaining = playbackDurationMs - estimatedPlaybackPositionMs;
    final windowMs = (nextUpLeadSeconds * 1000.0).clamp(
      0.0,
      playbackDurationMs,
    );
    return remaining >
            NextUpPreviewController.dismissBeforeEnd.inMilliseconds &&
        remaining <= windowMs;
  }

  static void setLocalLyricsDirectory(String path) {
    localLyricsDirectory = path;
    platformProviders.register(
      LocalLrcLyricsProvider(() => localLyricsDirectory),
    );
    refreshLyrics();
  }

  static bool Function(MediaCommand command)? mediaCommandSender;
  static MediaCaptureBackend Function() mediaBackendFactory =
      const bool.fromEnvironment('LEGACY_MEDIA_BACKEND')
      ? MusicFetcherBackend.new
      : NativeMediaBackend.new;
  static MediaCaptureBackend? _mediaBackend;
  static MediaCaptureBackend get mediaBackend =>
      _mediaBackend ??= mediaBackendFactory();

  static void recordFetcherProcess(MediaCaptureBackend backend, int processId) {
    
    if (backend.usesExternalProcess && processId > 0) fetcherPid = processId;
  }

  static Future<void> releaseMediaBackend(MediaCaptureBackend backend) async {
    if (identical(_mediaBackend, backend)) _mediaBackend = null;
    await backend.close();
  }

  static double playbackPositionMs = 0.0;
  static double playbackDurationMs = 0.0;
  static int playbackUpdatedAtMs = 0;
  static const int spectrumBandCount = 32;
  static final Float32List spectrumLevels = Float32List(spectrumBandCount);
  static int spectrumUpdatedAtMs = 0;
  static final Stopwatch _playbackClock = Stopwatch()..start();
  static int _playbackReceivedAtMonotonicMs = 0;
  static int _playbackInitialAgeMs = 0;

  static ImageProvider? coverProvider;
  static ImageProvider? bgBlurProvider;
  static String currentCoverVersion = "";
  static String currentRawBase64 = "";

  
  
  
  static final ValueNotifier<int> backgroundRevision = ValueNotifier<int>(0);
  static void notifyBackgroundChanged() {
    backgroundRevision.value++;
    _updateMediaTextColor();
  }

  static ValueNotifier<Color> get mediaTextColor => _mediaTextColor;
  static void setArtworkTone(Color? color) => _setArtworkTone(color);
  static void finishArtworkToneTransition() => _finishArtworkToneTransition();
  static Color get estimatedMediaBackdrop => _estimatedMediaBackdrop();
  static Color readableMediaColor(Color background) =>
      _readableMediaColor(background);
  static void _updateMediaTextColor() => _updateMediaTextColorValue();

  static Future<void> applyCacheLimits() async {
    await Future.wait([
      lyricsCacheStore.applyLimit(),
      backgroundCacheStore.applyLimit(),
    ]);
  }

  static Future<void> clearPersistentCaches() async {
    await Future.wait([lyricsCacheStore.clear(), backgroundCacheStore.clear()]);
  }

  static Future<void> setCacheDirectory(
    String path, {
    bool persist = true,
    bool migrate = true,
  }) {
    Future<void> change() async {
      final selected = path.trim();
      if (selected.contains('\u0000')) {
        throw const FormatException('Invalid cache directory');
      }
      final root = selected.isEmpty
          ? _cacheRoot
          : Directory(
              '${Directory(selected).absolute.path}${Platform.pathSeparator}MD3MusicWidget-cache-v1',
            );
      final oldLyrics = lyricsCacheStore.directory;
      final oldBackground = backgroundCacheStore.directory;
      try {
        await lyricsCacheStore.relocate(
          Directory('${root.path}${Platform.pathSeparator}lyrics'),
          copyExisting: migrate,
        );
        await backgroundCacheStore.relocate(
          Directory('${root.path}${Platform.pathSeparator}background'),
          copyExisting: migrate,
        );
      } catch (_) {
        await lyricsCacheStore.relocate(oldLyrics);
        await backgroundCacheStore.relocate(oldBackground);
        rethrow;
      }
      customCacheDirectory = selected.isEmpty
          ? ''
          : Directory(selected).absolute.path;
      if (persist) await saveSettings();
    }

    
    
    if (!usePersistentCaches) return change();
    final result = _cacheDirectoryTail.then((_) => change());
    _cacheDirectoryTail = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return result;
  }

  static final ValueNotifier<int> playbackRevision = ValueNotifier<int>(0);
  static final ValueNotifier<bool> nextUpPreviewVisible = ValueNotifier<bool>(
    false,
  );
  static bool nextUpPanelOccupied = false;
  static NextUpPreviewController? _nextUpPreviewController;
  static NextUpPreviewController get nextUpPreviewController {
    if (_nextUpPreviewController case final existing?) return existing;
    final controller = NextUpPreviewController(
      readInput: () => NextUpPreviewInput(
        trackIdentity: currentPlatformTrack?.contextIdentity,
        next: nextQueueItem,
        enabled: showNextUp && hasPlaylistConfigured && _playbackPositionKnown,
        playing: isPlaying,
        durationMs: playbackDurationMs,
        positionMs: estimatedPlaybackPositionMs,
        leadSeconds: nextUpLeadSeconds,
      ),
    );
    _nextUpPreviewController = controller;
    controller.addListener(
      () => nextUpPreviewVisible.value = controller.visible,
    );
    playbackRevision.addListener(controller.refresh);
    queue.addListener(controller.refresh);
    controller.refresh();
    return controller;
  }

  static final ValueNotifier<int> trackTransitionRevision = ValueNotifier<int>(
    0,
  );
  static final ValueNotifier<int> spectrumRevision = ValueNotifier<int>(0);
  static final ValueNotifier<int> fontsRevision = ValueNotifier<int>(0);
  static final ValueNotifier<int> typographyRevision = ValueNotifier<int>(0);
  static final ValueNotifier<int> lyricsVisualRevision = ValueNotifier<int>(0);

  static void notifyTypographyChanged() => typographyRevision.value++;
  static void notifyLyricsVisualChanged() => lyricsVisualRevision.value++;

  static void notifyTrackTransition() => trackTransitionRevision.value++;

  static void updateSpectrum(List<dynamic> values, int updatedAtMs) {
    bool changed = false;
    for (int i = 0; i < spectrumBandCount; i++) {
      final value = i < values.length ? values[i] : 0.0;
      final level = value is num ? value.toDouble() : 0.0;
      final double nextLevel = level.clamp(0.0, 1.0).toDouble();
      if ((spectrumLevels[i] - nextLevel).abs() > 0.0015) changed = true;
      spectrumLevels[i] = nextLevel;
    }
    spectrumUpdatedAtMs = updatedAtMs;
    if (changed) spectrumRevision.value++;
  }

  static void updateSpectrumTyped(Float32List values, int updatedAtMs) {
    bool changed = false;
    for (int i = 0; i < spectrumBandCount; i++) {
      final double level = i < values.length ? values[i] : 0.0;
      final double nextLevel = level.isFinite
          ? level.clamp(0.0, 1.0).toDouble()
          : 0.0;
      if ((spectrumLevels[i] - nextLevel).abs() > 0.0015) changed = true;
      spectrumLevels[i] = nextLevel;
    }
    spectrumUpdatedAtMs = updatedAtMs;
    if (changed) spectrumRevision.value++;
  }

  static void clearSpectrum() {
    bool changed = false;
    for (final level in spectrumLevels) {
      if (level > 0.0015) {
        changed = true;
        break;
      }
    }
    spectrumLevels.fillRange(0, spectrumBandCount, 0.0);
    spectrumUpdatedAtMs = 0;
    if (changed) spectrumRevision.value++;
  }

  static bool _playbackPositionKnown = true;
  static bool get playbackPositionKnown => _playbackPositionKnown;

  static double get estimatedPlaybackPositionMs {
    if (!isPlaying || !_playbackPositionKnown || playbackUpdatedAtMs <= 0) {
      return playbackPositionMs;
    }
    final int elapsedMs =
        _playbackClock.elapsedMilliseconds - _playbackReceivedAtMonotonicMs;
    final double estimated =
        playbackPositionMs + _playbackInitialAgeMs + elapsedMs.clamp(0, 60000);
    return estimated > playbackDurationMs && playbackDurationMs > 0
        ? playbackDurationMs
        : estimated;
  }

  static void updatePlaybackTimeline({
    required double positionMs,
    required double durationMs,
    required int updatedAtMs,
    bool positionKnown = true,
  }) {
    _storePlaybackTimeline(
      positionMs: positionMs,
      durationMs: durationMs,
      updatedAtMs: updatedAtMs,
      positionKnown: positionKnown,
    );
    playbackRevision.value++;
  }

  static void _storePlaybackTimeline({
    required double positionMs,
    required double durationMs,
    required int updatedAtMs,
    required bool positionKnown,
  }) {
    final double safeDuration = durationMs.isFinite && durationMs > 0
        ? durationMs
        : 0.0;
    final double safePosition = positionMs.isFinite && positionMs > 0
        ? positionMs
        : 0.0;
    _playbackPositionKnown = positionKnown;
    playbackDurationMs = safeDuration;
    playbackPositionMs = safeDuration > 0
        ? safePosition.clamp(0.0, safeDuration)
        : safePosition;
    playbackUpdatedAtMs = updatedAtMs > 0
        ? updatedAtMs
        : DateTime.now().millisecondsSinceEpoch;
    final int receivedAtWallClockMs = DateTime.now().millisecondsSinceEpoch;
    _playbackInitialAgeMs = isPlaying && updatedAtMs > 0
        ? (receivedAtWallClockMs - updatedAtMs).clamp(0, 2000)
        : 0;
    _playbackReceivedAtMonotonicMs = _playbackClock.elapsedMilliseconds;
  }

  static void commitPlaybackContext(
    MediaSnapshot snapshot,
    PlatformTrack? track,
  ) {
    final samePlayback =
        track != null &&
        currentPlatformTrack?.contextIdentity == track.contextIdentity;
    final positionKnown =
        track != null &&
        snapshot.timelinePositionKnown != false &&
        snapshot.positionMs.isFinite &&
        snapshot.positionMs >= 0;
    final position = positionKnown
        ? snapshot.positionMs
        : samePlayback
        ? estimatedPlaybackPositionMs
        : 0.0;
    currentPlatformTrack = track;
    isPlaying = snapshot.isPlaying;
    captureRoute = snapshot.captureRoute;
    isShuffleActive = snapshot.isShuffleActive;
    autoRepeatMode = snapshot.autoRepeatMode;
    _storePlaybackTimeline(
      positionMs: position,
      durationMs: snapshot.durationMs,
      updatedAtMs: snapshot.timelineUpdatedAtMs,
      positionKnown: positionKnown,
    );
    refreshLyrics();
    if (showLyrics) lyrics.setPositionMs(lyricsPlaybackPositionMs);
    _refreshQueueCandidate();
    playbackRevision.value++;
  }

  static ColorScheme currentScheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF1E5B6B),
    brightness: Brightness.dark,
  );

  static bool isAlwaysOnTop = true;
  static bool isMousePassthrough = false;
  static Brightness themeBrightness = Brightness.dark;

  static bool enableGlow = true;
  static NavigationGlassTier navigationGlassTier = NavigationGlassTier.off;
  static bool get enableNavigationGlass =>
      navigationGlassTier != NavigationGlassTier.off;
  static set enableNavigationGlass(bool value) {
    if (!value) {
      navigationGlassTier = NavigationGlassTier.off;
    } else if (navigationGlassTier == NavigationGlassTier.off) {
      navigationGlassTier = NavigationGlassTier.standard;
    }
  }

  static double get navigationGlassGear =>
      navigationGlassTier == NavigationGlassTier.lens ? 1 : 0;
  static GlowMode glowMode = GlowMode.waterfall;
  static bool glowCustom = false;
  static const defaultGlowBlur = 80.0;
  static const minGlowBlur = 28.0;
  static const maxGlowBlur = 120.0;
  static const defaultGlowScrim = 0.28;
  static const minGlowScrim = 0.0;
  static const maxGlowScrim = 0.70;
  static const minWaterfallBand = 0.20;
  static const maxWaterfallBand = 0.80;
  static const minWaterfallFade = 0.20;
  static const maxWaterfallFade = 0.80;
  static const minWaterfallOverlap = 0.08;
  static const maxWaterfallOverlap = 0.45;
  static const minAmbientSaturation = 0.80;
  static const maxAmbientSaturation = 1.60;
  static const minAmbientContrast = 0.60;
  static const maxAmbientContrast = 1.20;
  static const minAmbientScale = 1.0;
  static const maxAmbientScale = 1.20;
  static const defaultWaterfallBand = waterfallColorBand;
  static const defaultWaterfallFade = waterfallFadeStop;
  static const defaultWaterfallOverlap = waterfallOverlapFraction;
  static const defaultAmbientSaturation = ambientSaturation;
  static const defaultAmbientContrast = ambientContrast;
  static const defaultAmbientScale = ambientOverscale;
  static double glowBlur = defaultGlowBlur;
  static double glowScrim = defaultGlowScrim;
  static double glowWaterfallBand = waterfallColorBand;
  static double glowWaterfallFade = waterfallFadeStop;
  static double glowWaterfallOverlap = waterfallOverlapFraction;
  static double glowAmbientSaturation = ambientSaturation;
  static double glowAmbientContrast = ambientContrast;
  static double glowAmbientScale = ambientOverscale;
  static double get activeGlowBlur =>
      glowCustom ? glowBlur.clamp(minGlowBlur, maxGlowBlur) : defaultGlowBlur;
  static double get activeWaterfallBand => glowCustom
      ? glowWaterfallBand.clamp(minWaterfallBand, maxWaterfallBand)
      : waterfallColorBand;
  static double get activeWaterfallFade => glowCustom
      ? glowWaterfallFade.clamp(minWaterfallFade, maxWaterfallFade)
      : waterfallFadeStop;
  static double get activeWaterfallOverlap => glowCustom
      ? glowWaterfallOverlap.clamp(minWaterfallOverlap, maxWaterfallOverlap)
      : waterfallOverlapFraction;
  static double get activeAmbientSaturation => glowCustom
      ? glowAmbientSaturation.clamp(minAmbientSaturation, maxAmbientSaturation)
      : ambientSaturation;
  static double get activeAmbientContrast => glowCustom
      ? glowAmbientContrast.clamp(minAmbientContrast, maxAmbientContrast)
      : ambientContrast;
  static double get activeAmbientScale => glowCustom
      ? glowAmbientScale.clamp(minAmbientScale, maxAmbientScale)
      : ambientOverscale;
  static const defaultRightCoverDarkening = 0.32;
  static const defaultRightCoverFadeLength = 0.65;
  static const defaultRightCoverBlur = 1.2;
  static double rightCoverDarkening = defaultRightCoverDarkening;
  static double rightCoverFadeLength = defaultRightCoverFadeLength;
  static bool rightCoverFadeLinked = true;
  static double rightCoverFadeLengthX = defaultRightCoverFadeLength;
  static double rightCoverFadeLengthY = defaultRightCoverFadeLength;
  static double get rightCoverEffectiveFadeX =>
      rightCoverFadeLinked ? rightCoverFadeLength : rightCoverFadeLengthX;
  static double get rightCoverEffectiveFadeY =>
      rightCoverFadeLinked ? rightCoverFadeLength : rightCoverFadeLengthY;
  static void setRightCoverFadeLinked(bool linked) {
    if (rightCoverFadeLinked == linked) return;
    if (linked) {
      rightCoverFadeLength =
          (rightCoverFadeLengthX + rightCoverFadeLengthY) / 2;
    } else {
      
      rightCoverFadeLengthX = rightCoverFadeLength;
      rightCoverFadeLengthY = rightCoverFadeLength;
    }
    rightCoverFadeLinked = linked;
  }

  static double rightCoverBlur = defaultRightCoverBlur;
  static final rightArtworkRevision = ValueNotifier<int>(0);
  static void notifyRightArtworkChanged() => rightArtworkRevision.value++;
  static SpectrumMode spectrumMode = SpectrumMode.off;
  static const defaultSpectrumThickness = 1.0;
  static double spectrumThickness = defaultSpectrumThickness;
  static bool automaticSpectrumColumns = true;
  static int spectrumColumnCount = 32;
  static final spectrumStyleRevision = ValueNotifier<int>(0);
  static void notifySpectrumStyleChanged() => spectrumStyleRevision.value++;
  static bool showLyrics = false;
  static bool hideUnavailableLyrics = false;
  static bool wordLyricsEnabled = true;
  static bool wordLyricsSmokeEnabled = false;
  static LyricsHighlightStyle lyricsHighlightStyle = LyricsHighlightStyle.sweep;
  static double lyricsInactiveOpacity = .46;
  static double lyricsOffsetMs = 0;
  static double get lyricsPlaybackPositionMs {
    final id = currentPlatformTrack?.contextIdentity;
    final perTrack = !lyricTrackOffsetEnabled || id == null
        ? 0.0
        : (lyricOffsetByTrack[id] ?? 0);
    return estimatedPlaybackPositionMs + lyricsOffsetMs + perTrack;
  }

  static void shiftCurrentLyricOffset(double deltaMs) {
    final id = currentPlatformTrack?.contextIdentity;
    if (id == null) return;
    lyricOffsetByTrack[id] = (lyricOffsetByTrack[id] ?? 0) + deltaMs;
  }

  static void bindCurrentLyrics() {
    final id = currentPlatformTrack?.contextIdentity;
    final provider = lyrics.state.providerId;
    if (id == null || provider.isEmpty) return;
    lyricBinding[id] = provider;
  }

  static void unbindCurrentLyrics() {
    final id = currentPlatformTrack?.contextIdentity;
    if (id == null) return;
    lyricBinding.remove(id);
  }

  static bool get currentLyricsBound {
    final id = currentPlatformTrack?.contextIdentity;
    if (id == null) return false;
    return lyricBinding.containsKey(id);
  }

  static void applyScenePreset(String name) {
    scenePresetName = name;
    final saved = customScenes[name];
    if (saved != null) {
      _restoreScene(saved);
      scenePresetName = name;
      return;
    }
    switch (name) {
      case '桌面日常':
        uiStyle = AppUiStyle.material;
        showPlaybackControls = true;
        liveMode = false;
        showPerformanceMonitor = false;
        showLyrics = true;
      case '游戏':
        uiStyle = AppUiStyle.nothing;
        showPerformanceMonitor = true;
        showPlaybackControls = false;
        liveMode = false;
      case '直播':
        liveMode = true;
        showLyrics = true;
        showPlaybackControls = false;
        showPerformanceMonitor = false;
        showHomeAudioOutput = false;
        widgetLayout = WidgetLayout.horizontal;
      case '沉浸听歌':
        liveMode = false;
        widgetLayout = WidgetLayout.vertical;
        lyricsPresentation = LyricsPresentation.apple;
        showLyrics = true;
        showPlaybackControls = true;
      case '极简':
        uiStyle = AppUiStyle.nothing;
        spectrumMode = SpectrumMode.off;
        showPlaybackControls = false;
        showLyrics = true;
        lyricsPresentation = LyricsPresentation.line;
      case '夜间':
        themeBrightness = Brightness.dark;
        enableOledTheme = true;
        liveMode = false;
    }
  }

  static void rememberScene(String name) {
    customScenes[name] = {
      'uiStyle': uiStyle.storageName,
      'showLyrics': showLyrics,
      'lyricsPresentation': lyricsPresentation.name,
      'showPlaybackControls': showPlaybackControls,
      'showPerformanceMonitor': showPerformanceMonitor,
      'liveMode': liveMode,
      'widgetLayout': widgetLayout.name,
      'nothingCoverStyle': nothingCoverStyle.name,
      'showHomeAudioOutput': showHomeAudioOutput,
      'spectrumMode': spectrumMode.name,
      'enableOledTheme': enableOledTheme,
      'themeIsDark': themeBrightness == Brightness.dark,
    };
  }

  static T _namedEnum<T extends Enum>(List<T> values, Object? name, T fallback) {
    if (name is! String) return fallback;
    for (final value in values) {
      if (value.name == name) return value;
    }
    return fallback;
  }

  static void _restoreScene(Map<String, Object> saved) {
    uiStyle = _namedEnum(AppUiStyle.values, saved['uiStyle'], uiStyle);
    widgetLayout = _namedEnum(
      WidgetLayout.values,
      saved['widgetLayout'],
      widgetLayout,
    );
    lyricsPresentation = _namedEnum(
      LyricsPresentation.values,
      saved['lyricsPresentation'],
      lyricsPresentation,
    );
    nothingCoverStyle = _namedEnum(
      NothingCoverStyle.values,
      saved['nothingCoverStyle'],
      nothingCoverStyle,
    );
    spectrumMode = _namedEnum(
      SpectrumMode.values,
      saved['spectrumMode'],
      spectrumMode,
    );
    if (saved['showLyrics'] is bool) showLyrics = saved['showLyrics'] as bool;
    if (saved['showPlaybackControls'] is bool) {
      showPlaybackControls = saved['showPlaybackControls'] as bool;
    }
    if (saved['showPerformanceMonitor'] is bool) {
      showPerformanceMonitor = saved['showPerformanceMonitor'] as bool;
    }
    if (saved['liveMode'] is bool) liveMode = saved['liveMode'] as bool;
    if (saved['showHomeAudioOutput'] is bool) {
      showHomeAudioOutput = saved['showHomeAudioOutput'] as bool;
    }
    if (saved['enableOledTheme'] is bool) {
      enableOledTheme = saved['enableOledTheme'] as bool;
    }
    if (saved['themeIsDark'] is bool) {
      themeBrightness = (saved['themeIsDark'] as bool)
          ? Brightness.dark
          : Brightness.light;
    }
  }
  static bool get lyricsPanelVisible =>
      showLyrics &&
      (!hideUnavailableLyrics ||
          lyrics.state.status == LyricsStatus.loading ||
          lyrics.state.status == LyricsStatus.ready);
  static const String defaultFontFamily = 'System Default';
  static const String bundledFontFamily = 'MiSans';
  static const double defaultTitleWeightValue = 700.0;
  static const double defaultArtistWeightValue = 400.0;
  static const double defaultLyricsWeightValue = 500.0;
  static const double defaultLyricsFontSize = 14.0;
  static LyricsProviderChoice lyricsProviderChoice =
      LyricsProviderChoice.lrclib;
  static LyricsPresentation lyricsPresentation = LyricsPresentation.line;
  static const double lyricsLineExtent = 64;
  static const double lyricsAppleExtent = 148;

  
  
  static double get lyricsReservedExtent =>
      lyricsPresentation == LyricsPresentation.apple
      ? lyricsAppleExtent
      : lyricsLineExtent;

  
  static double get lyricsStripHeight =>
      lyricsPresentation == LyricsPresentation.apple ? 128 : 48;

  static LyricsTransitionStyle lyricsTransitionStyle =
      LyricsTransitionStyle.fade;
  static bool lyricsAnimationsLinked = true;
  static LyricsTransitionStyle lyricsExitTransitionStyle =
      LyricsTransitionStyle.fade;
  static LyricsTransitionStyle get effectiveLyricsExitTransitionStyle =>
      lyricsAnimationsLinked
      ? lyricsTransitionStyle
      : lyricsExitTransitionStyle;
  static bool lyricsUseThemeFont = true;
  static String lyricsFontFamily = defaultFontFamily;
  static double lyricsWeightValue = defaultLyricsWeightValue;
  static double lyricsFontSize = defaultLyricsFontSize;
  static MD3ProgressStyle progressStyle = MD3ProgressStyle.linear;
  static bool showPlaybackTime = false;
  static MD3Shape settingsNavigationShape = MD3Shape.roundedLarge;
  static bool enableProgressAutoContrast = true;
  static bool enableOledTheme = false;
  static bool enable3DCover = true;
  static bool enableCoverLayers = true;
  static CoverTransitionStyle coverTransitionStyle =
      CoverTransitionStyle.softSlide;
  static bool showPlaybackControls = true;
  static bool showHomeAudioOutput = true;

  
  
  
  static bool nothingCoverSpin = false;
  static NothingCoverStyle nothingCoverStyle = NothingCoverStyle.halftone;
  static bool liveMode = false;
  static bool showLyricTranslation = true;

  
  
  static bool lyricLetterRise = true;
  static bool showLyricRoman = false;
  static bool lyricTrackOffsetEnabled = false;
  static bool showPlaybackDiagnostics = false;
  static String scenePresetName = '桌面日常';
  static final Map<String, double> lyricOffsetByTrack = {};
  static final Map<String, String> lyricBinding = {};
  static final Map<String, Map<String, Object>> customScenes = {};

  
  static NothingProgressStyle nothingProgressStyle =
      NothingProgressStyle.segmented;
  static final audioOutputs = AudioOutputs();

  
  
  static String get currentAudioOutputName {
    final audio = audioOutputs;
    for (final device in audio.outputs) {
      if (device.id == audio.defaultId) return device.name;
    }
    return '';
  }

  static const int defaultCoverVolumeStep = 3;
  static const int maxCoverVolumeStep = 15;
  static bool coverVolumeEnabled = true;
  static int coverVolumeStep = defaultCoverVolumeStep;
  static bool trackTextAnimationsEnabled = true;
  static TrackTextTransitionStyle trackTextTransitionStyle =
      TrackTextTransitionStyle.particles;
  static bool trackTextAnimationsLinked = true;
  static TrackTextExitStyle trackTextExitStyle = TrackTextExitStyle.fade;
  static bool showPerformanceMonitor = false;
  static int performanceMetricsMask = PerformanceMetric.allMask;
  static bool get performanceMonitorVisible =>
      showPerformanceMonitor && performanceMetricsMask != 0;
  static bool performanceMetricEnabled(PerformanceMetric metric) =>
      metric.enabledIn(performanceMetricsMask);
  static String performanceProcessExecutable = '';
  static final performanceRevision = ValueNotifier<int>(0);
  static void notifyPerformanceChanged() => performanceRevision.value++;
  static DynamicSchemeVariant themeVariant = DynamicSchemeVariant.tonalSpot;

  
  
  static AppUiStyle uiStyle = AppUiStyle.material;
  static bool get isNothingStyle => uiStyle == AppUiStyle.nothing;

  
  
  static bool get navigationGlassActive =>
      !isNothingStyle && enableNavigationGlass;

  
  static String currentFontFamily = defaultFontFamily;
  static String get effectiveGlobalFontFamily =>
      currentFontFamily == defaultFontFamily
      ? bundledFontFamily
      : currentFontFamily;
  static List<String> loadedSystemFonts = ['System Default'];
  static List<String> customFontPaths = [];

  
  
  static const List<String> textFontFallback = [
    bundledFontFamily,
    'Segoe UI Variable Text',
    'Segoe UI',
    'Microsoft YaHei UI',
    'Microsoft YaHei',
    'Yu Gothic UI',
    'Meiryo',
    'Malgun Gothic',
    'Arial Unicode MS',
  ];

  
  
  static const TextHeightBehavior crispTextHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  static double snapToDevicePixel(double value, double devicePixelRatio) {
    if (!value.isFinite || devicePixelRatio <= 0) return value;
    return (value * devicePixelRatio).round() / devicePixelRatio;
  }

  static double titleWeightValue = defaultTitleWeightValue;
  static double artistWeightValue = defaultArtistWeightValue;

  static FontWeight weightFor(double value) =>
      FontWeight.values[((value / 100).round() - 1).clamp(0, 8)];
  static List<FontVariation> variationsFor(
    double value, {
    double? fontSize,
    String? fontFamily,
  }) => AppTypography.variations(
    weight: value,
    family: fontFamily ?? effectiveGlobalFontFamily,
    fontSize: fontSize,
    displayScale: componentScale,
  );
  static (ColorScheme, String, double, AppUiStyle)? _typographyThemeKey;
  static ThemeData? _typographyTheme;
  static ThemeData buildTheme() {
    final bool nothing = isNothingStyle;
    final String family = nothing
        ? NothingTokens.displayFont
        : effectiveGlobalFontFamily;
    final key = (currentScheme, family, componentScale, uiStyle);
    if (key == _typographyThemeKey && _typographyTheme != null) {
      return _typographyTheme!;
    }
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: currentScheme,
      fontFamily: family,
      fontFamilyFallback: nothing
          ? NothingTokens.fontFallback
          : textFontFallback,
    );
    _typographyThemeKey = key;
    if (nothing) {
      return _typographyTheme = NothingTokens.apply(base);
    }
    return _typographyTheme = base.copyWith(
      textTheme: AppTypography.refineTheme(
        base.textTheme,
        family: effectiveGlobalFontFamily,
        fallback: textFontFallback,
        displayScale: componentScale,
      ),
      primaryTextTheme: AppTypography.refineTheme(
        base.primaryTextTheme,
        family: effectiveGlobalFontFamily,
        fallback: textFontFallback,
        displayScale: componentScale,
      ),
    );
  }

  static FontWeight get titleWeight => weightFor(titleWeightValue);
  static FontWeight get artistWeight => weightFor(artistWeightValue);
  static FontWeight get lyricsWeight => weightFor(lyricsWeightValue);
  static double _safeWeight(double value, double fallback) =>
      value.isFinite ? value.clamp(100.0, 900.0) : fallback;
  static String? get effectiveLyricsFontFamily {
    final family = lyricsUseThemeFont ? currentFontFamily : lyricsFontFamily;
    if (family != defaultFontFamily) return family;
    return bundledFontFamily;
  }

  static TextStyle lyricsTextStyle(Color color) => TextStyle(
    color: color,
    fontSize: lyricsFontSize,
    fontWeight: lyricsWeight,
    fontVariations: variationsFor(
      lyricsWeightValue,
      fontSize: lyricsFontSize,
      fontFamily: effectiveLyricsFontFamily,
    ),
    fontFamily: effectiveLyricsFontFamily,
    fontFamilyFallback: textFontFallback,
    height: 1.2,
  );

  static MD3Shape prevButtonShape = MD3Shape.circle;
  static MD3Shape playButtonShape = MD3Shape.circle;
  static MD3Shape nextButtonShape = MD3Shape.circle;

  static WidgetLayout widgetLayout = WidgetLayout.horizontal;
  static bool get isVertical => widgetLayout == WidgetLayout.vertical;

  static ComponentSizeMode componentSizeMode = ComponentSizeMode.standard;
  static double customComponentScale = 1.0;
  
  
  static const double standardDisplayScale = _standardDisplayScale;
  static const double minimumSizeRatio = _minimumSizeRatio;
  static const double maximumSizeRatio = _maximumSizeRatio;
  static const double minimumComponentScale = _minimumComponentScale;
  static const double maximumComponentScale = _maximumComponentScale;

  static double scaleForSizeMode(ComponentSizeMode mode) =>
      _scaleForSizeMode(mode, customComponentScale);
  static double get componentScale =>
      _standardDisplayScale * scaleForSizeMode(componentSizeMode);
  static bool get isCustomComponentSize =>
      componentSizeMode == ComponentSizeMode.custom;

  static const double cardMargin = _cardMargin;
  static double innerPlayerWidthOf(WidgetLayout l) => _innerPlayerWidthOf(l);
  static double corePlayerHeightOf(WidgetLayout l) => _corePlayerHeightOf(l);
  static double spectrumPanelExtentOf(WidgetLayout l) =>
      _spectrumPanelExtentOf(l);
  static double lyricsPanelExtentOf(WidgetLayout l) => _lyricsPanelExtentOf(l);
  static const nextUpReservedExtent = _nextUpReservedExtent;
  static double nextUpPanelExtentOf(WidgetLayout l) => _nextUpPanelExtentOf(l);
  static double innerPlayerHeightOf(WidgetLayout l) => _innerPlayerHeightOf(l);
  static double unscaledBaseWindowWidthOf(WidgetLayout l) =>
      _unscaledBaseWindowWidthOf(l);
  static double unscaledBaseWindowHeightOf(WidgetLayout l) =>
      _unscaledBaseWindowHeightOf(l);
  static double baseWindowWidthOf(WidgetLayout l) => _baseWindowWidthOf(l);
  static double baseWindowHeightOf(WidgetLayout l) => _baseWindowHeightOf(l);
  static const double innerSettingsPanelHeight = _innerSettingsPanelHeight;
  static const double innerSettingsSideWidth = _innerSettingsSideWidth;
  static double expandedWindowWidthOf(WidgetLayout l) =>
      _expandedWindowWidthOf(l);
  static double expandedWindowHeightOf(WidgetLayout l) =>
      _expandedWindowHeightOf(l);
  static double unscaledExpandedWindowWidthOf(WidgetLayout l) =>
      _unscaledExpandedWindowWidthOf(l);
  static double unscaledExpandedWindowHeightOf(WidgetLayout l) =>
      _unscaledExpandedWindowHeightOf(l);
  static double windowBaseWidthOf(WidgetLayout l) => _windowBaseWidthOf(l);
  static double windowBaseHeightOf(WidgetLayout l) => _windowBaseHeightOf(l);
  static double windowExpandedWidthOf(WidgetLayout l) =>
      _windowExpandedWidthOf(l);
  static double windowExpandedHeightOf(WidgetLayout l) =>
      _windowExpandedHeightOf(l);
  static double get playerWidth => windowBaseWidthOf(widgetLayout);
  static double get baseWindowWidth => windowBaseWidthOf(widgetLayout);
  static double get baseWindowHeight => windowBaseHeightOf(widgetLayout);
  static double get expandedWindowWidth => windowExpandedWidthOf(widgetLayout);
  static double get expandedWindowHeight =>
      windowExpandedHeightOf(widgetLayout);
  static double get settingsWindowWidth => expandedWindowWidthOf(widgetLayout);
  static const double settingsPanelHeight = _settingsPanelHeight;
  static const double settingsSideWidth = _settingsSideWidth;

  
  
  static double playerWidthOf(WidgetLayout l) => baseWindowWidthOf(l);
  static double playerAreaHeightOf(WidgetLayout l) => innerPlayerHeightOf(l);
  static double settingsWindowWidthOf(WidgetLayout l) =>
      expandedWindowWidthOf(l);
  static const double canvasWidth = _canvasWidth;
  static const double canvasHeight = _canvasHeight;
  static double get menuWindowWidth =>
      baseWindowWidth + _menuExtraSpace * componentScale;
  static double get menuExtraSpace => _menuExtraSpace * componentScale;
  static double get unscaledMenuExtraSpace => _menuExtraSpace;
  static double glowHeaderHeightOf(WidgetLayout l) => _glowHeaderHeightOf(l);
  static double get glowHeaderHeight => glowHeaderHeightOf(widgetLayout);
  static Offset revealCenterOf(WidgetLayout l) => _revealCenterOf(l);
  static Offset get revealCenter => revealCenterOf(widgetLayout);
  static const Duration layoutSwitchDuration = Duration(milliseconds: 420);
  static const Curve layoutSwitchCurve = Curves.easeInOutCubicEmphasized;

  static BorderRadius getShapeRadius(MD3Shape shape, double height) =>
      _shapeRadius(shape, height);
  static bool _exitInProgress = false;

  static Future<void> stopFetcherProcess() async {
    final stopOwned = externalMediaStopper;
    fetcherPid = 0;
    if (stopOwned != null) {
      try {
        await stopOwned();
      } catch (_) {}
    }
  }

  static Future<void> exitApp() async {
    finishArtworkToneTransition();
    if (_exitInProgress) return;
    _exitInProgress = true;
    try {
      await flushSettings().timeout(const Duration(milliseconds: 700));
      await Future.wait([
        lyricsCacheStore.flush(),
        backgroundCacheStore.flush(),
      ]).timeout(const Duration(seconds: 2));
    } catch (_) {}
    try {
      await SystemPerformanceProvider.shutdown();
      final backend = _mediaBackend;
      if (backend != null) await releaseMediaBackend(backend);
      await stopFetcherProcess();
    } catch (_) {}
    exit(0);
  }

  static Future<bool> sendCommand(MediaCommand command) async {
    trackNavigation.observe(currentPlatformTrack);
    final navigationIntent = trackNavigation.noteCommand(command);
    try {
      if (mediaCommandSender?.call(command) == true) return true;
      final accepted = await mediaBackend.dispatchCommand(command);
      if (!accepted) {
        trackNavigation.cancelCommand(navigationIntent);
      }
      return accepted;
    } catch (_) {
      trackNavigation.cancelCommand(navigationIntent);
      return false;
    }
  }

  static Future<void> loadSystemFonts({bool invalidateMetrics = false}) =>
      _AppSettings.loadSystemFonts(invalidateMetrics: invalidateMetrics);
  static Future<bool> importCustomFont({bool forLyrics = false}) =>
      _AppSettings.importCustomFont(forLyrics: forLyrics);
  static Future<void> loadSettings() => _AppSettings.loadSettings();
  static Future<void> saveSettings() => _AppSettings.saveSettings();
  static Future<void> flushSettings() => _AppSettings.flushSettings();
}
