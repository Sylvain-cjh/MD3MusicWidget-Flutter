import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/appState.dart';
import '../../core/appUiStyle.dart';
import '../../core/lyricsCoordinator.dart';
import '../../core/lyricsDocument.dart';
import '../animations/lyricsContentTransition.dart';
import '../animations/lyricsSmokeMotion.dart';
import 'mediaGeometry.dart';
import 'pixelAlignedText.dart';
import 'smoothRoundedClip.dart';
import 'providerBrandMark.dart';
import 'appleLyricsStage.dart';
import 'wordTimedLyricsText.dart';

class MusicLyricsPanel extends StatefulWidget {
  final DateTime Function()? clock;
  const MusicLyricsPanel({super.key, this.clock});

  @override
  State<MusicLyricsPanel> createState() => _MusicLyricsPanelState();
}

class _MusicLyricsPanelState extends State<MusicLyricsPanel> {
  Timer? _timelineTimer;
  Timer? _cooldownDisplayTimer;
  LyricsState? _retainedState;
  String? _retainedPlayback;
  late final AnimatedSwitcherTransitionBuilder _lineTransitionBuilder =
      _buildLineTransition;

  Widget _buildLineTransition(Widget child, Animation<double> animation) {
    if (AppState.isNothingStyle) {
      final style = AppState.lyricsTransitionStyle;
      return AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          final t = NothingMotion.curve.transform(animation.value);
          if (style == LyricsTransitionStyle.none) return child!;
          if (style == LyricsTransitionStyle.wipe) {
            return ClipRect(
              child: Align(
                alignment: Alignment.centerLeft,
                widthFactor: t.clamp(0.001, 1),
                child: child,
              ),
            );
          }
          final remaining = 1 - t;
          final offset = switch (style) {
            LyricsTransitionStyle.sideways ||
            LyricsTransitionStyle.flip => Offset(remaining * 12, 0),
            LyricsTransitionStyle.descend => Offset(0, -remaining * 8),
            _ => Offset(0, remaining * 8),
          };
          return Transform.translate(offset: offset, child: child);
        },
        child: child,
      );
    }
    return LyricsContentTransition(
      style: AppState.lyricsTransitionStyle,
      exitStyleResolver: () => AppState.effectiveLyricsExitTransitionStyle,
      animation: animation,
      reduceMotion: MediaQuery.disableAnimationsOf(context),
      child: child,
    );
  }

  @override
  void initState() {
    super.initState();
    AppState.lyrics.addListener(_onLyricsChanged);
    AppState.typographyRevision.addListener(_onLyricsChanged);
    AppState.lyricsVisualRevision.addListener(_onLyricsChanged);
    AppState.backgroundRevision.addListener(_onLyricsChanged);
    AppState.playbackRevision.addListener(_onPlaybackChanged);
    _syncTimelineTimer();
    _syncCooldownTimer();
  }

  void _onLyricsChanged() {
    _syncTimelineTimer();
    _syncCooldownTimer();
    if (mounted) setState(() {});
  }

  void _onPlaybackChanged() {
    _syncTimelineTimer();
    if (_retainedPlayback != AppState.currentPlatformTrack?.contextIdentity &&
        mounted) {
      setState(() {});
    }
  }

  DateTime get _now => widget.clock?.call() ?? DateTime.now();

  int _cooldownSeconds(LyricsState state) {
    final remaining = state.retryAt?.difference(_now).inMilliseconds ?? 0;
    return remaining <= 0 ? 0 : (remaining / 1000).ceil();
  }

  void _syncCooldownTimer() {
    final state = AppState.lyrics.state;
    if ((state.issue == LyricsIssue.rateLimited ||
            state.automaticRetryScheduled) &&
        _cooldownSeconds(state) > 0) {
      _cooldownDisplayTimer ??= Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
        if (_cooldownSeconds(AppState.lyrics.state) == 0) {
          _cooldownDisplayTimer?.cancel();
          _cooldownDisplayTimer = null;
        }
      });
    } else {
      _cooldownDisplayTimer?.cancel();
      _cooldownDisplayTimer = null;
    }
  }

  String _cooldownText(LyricsState state) {
    final seconds = _cooldownSeconds(state);
    if (seconds == 0) {
      if (state.automaticRetryScheduled) return '正在重新连接歌词…';
      return state.reconnectUntil != null
          ? '自动重连暂时没成功，可以点右侧再试'
          : '歌词服务刚才有点忙，可以重新试试了';
    }
    final time = seconds >= 120 ? '${(seconds / 60).ceil()} 分钟' : '$seconds 秒';
    return state.automaticRetryScheduled
        ? (state.issue == LyricsIssue.rateLimited
              ? '歌词服务忙，$time后自动重连'
              : '歌词连接有点不稳，$time后自动重连')
        : '歌词服务还在忙，请等$time再试';
  }

  void _syncTimelineTimer() {
    if (AppState.isPlaying &&
        AppState.playbackPositionKnown &&
        AppState.lyrics.state.document?.isTimed == true) {
      _timelineTimer ??= Timer.periodic(const Duration(milliseconds: 100), (_) {
        AppState.lyrics.setPositionMs(AppState.lyricsPlaybackPositionMs);
      });
    } else {
      _timelineTimer?.cancel();
      _timelineTimer = null;
    }
  }

  @override
  void dispose() {
    _timelineTimer?.cancel();
    _cooldownDisplayTimer?.cancel();
    AppState.lyrics.removeListener(_onLyricsChanged);
    AppState.typographyRevision.removeListener(_onLyricsChanged);
    AppState.lyricsVisualRevision.removeListener(_onLyricsChanged);
    AppState.backgroundRevision.removeListener(_onLyricsChanged);
    AppState.playbackRevision.removeListener(_onPlaybackChanged);
    super.dispose();
  }

  Widget _lineAndCaption(LyricLine? line, Widget child, TextStyle captionStyle) {
    final caption = lyricCaption(
      line,
      roman: AppState.showLyricRoman,
      translation: AppState.showLyricTranslation,
    );
    if (caption == null) return child;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        child,
        Text(
          caption,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: captionStyle,
        ),
      ],
    );
  }

  String _displayText(LyricsState state) {
    if (AppState.currentPlatformTrack == null) return '等待歌曲播放';
    switch (state.status) {
      case LyricsStatus.loading:
        if (state.reconnectAttempt > 0) {
          return '正在重新连接歌词… ${state.reconnectAttempt}/${state.maximumReconnectAttempts}';
        }
        return state.attempt > 1
            ? '再试一次… ${state.attempt}/${state.maximumAttempts}'
            : '正在匹配歌词…';
      case LyricsStatus.failed:
        return switch (state.issue) {
          LyricsIssue.rateLimited => _cooldownText(state),
          LyricsIssue.network =>
            state.reconnectUntil != null
                ? _cooldownText(state)
                : '歌词网络请求失败，请检查网络',
          LyricsIssue.invalidData => '歌词返回格式无法解析',
          _ => '歌词获取失败',
        };
      case LyricsStatus.unavailable:
        if (state.issue == LyricsIssue.noProvider) return '当前歌词来源不可用';
        if (AppState.lyricsProviderChoice == LyricsProviderChoice.localLrc &&
            AppState.localLyricsDirectory.isEmpty) {
          return '请在设置中选择 LRC 文件夹';
        }
        return '暂未找到歌词';
      case LyricsStatus.ready:
        final document = state.document!;
        if (!document.isTimed) return document.plainText;
        return state.currentLine?.text.isNotEmpty == true
            ? state.currentLine!.text
            : '♪';
    }
  }

  Widget _sourceIcon(LyricsState state, ColorScheme scheme) {
    final source = state.providerId.isNotEmpty
        ? state.providerId
        : AppState.lyricsProviderChoice.name;
    final label = switch (source) {
      'qqMusic' => 'QQ 音乐',
      'neteaseCloud' => '网易云音乐',
      'lrclib' => 'LRCLIB',
      'localLrc' => '本地 LRC',
      'amll' => 'AMLL 逐字词库',
      _ => '歌词',
    };
    return Tooltip(
      message: '歌词来源：$label',
      child: Semantics(
        label: '歌词来源：$label',
        child: ProviderBrandMark(
          key: ValueKey('lyrics_source_$source'),
          source: source,
          scheme: scheme,
        ),
      ),
    );
  }

  Widget _loadingContent(
    ColorScheme scheme,
    bool reduceMotion,
    LyricsState state,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: 16,
          child: reduceMotion
              ? Icon(
                  Icons.hourglass_top_rounded,
                  size: 16,
                  color: scheme.primary,
                )
              : CircularProgressIndicator(
                  strokeWidth: 2,
                  strokeCap: StrokeCap.round,
                  color: scheme.primary,
                  backgroundColor: scheme.primaryContainer.withValues(
                    alpha: 0.55,
                  ),
                  semanticsLabel: '歌词加载中',
                ),
        ),
        const SizedBox(width: 9),
        Flexible(
          child: PixelAlignedText(
            child: Text(
              _displayText(state),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppState.isNothingStyle
                  ? NothingTokens.mono(
                      const TextStyle(),
                      fontSize: NothingTokens.captionSize,
                      color: scheme.onSurfaceVariant,
                    )
                  : AppState.lyricsTextStyle(scheme.onSurfaceVariant),
            ),
          ),
        ),
      ],
    );
  }

  String _sourceMark(LyricsState state) {
    final source = state.providerId.isNotEmpty
        ? state.providerId
        : AppState.lyricsProviderChoice.name;
    return switch (source) {
      'qqMusic' => 'QQ',
      'neteaseCloud' => 'NETEASE',
      'lrclib' => 'LRCLIB',
      'localLrc' => 'LRC',
      'amll' => 'AMLL',
      _ => 'LYRIC',
    };
  }

  Widget _nothingLine(
    ColorScheme scheme,
    LyricsState state,
    String displayText,
    String lineKey,
    String? playback,
    bool countdown,
    bool reduceMotion,
  ) {
    final ink =
        NothingTokens.mono(
          const TextStyle(inherit: false),
          fontSize: NothingTokens.bodySmSize,
          color: scheme.onSurface,
        ).copyWith(
          fontFamily: NothingTokens.displayFont,
          letterSpacing: 0,
          fontWeight: FontWeight.w500,
        );
    final line = state.currentLine;
    final body =
        state.status == LyricsStatus.loading &&
            AppState.currentPlatformTrack != null
        ? Text(
            displayText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: NothingTokens.mono(
              const TextStyle(inherit: false),
              fontSize: NothingTokens.captionSize,
              color: scheme.onSurfaceVariant,
            ),
          )
        : line?.isWordTimed == true && AppState.wordLyricsEnabled
        ? LiveLyricWordLine(
            line: line!,
            style: ink,
            sung: scheme.onSurface,
            unsung: scheme.outline,
            nothing: true,
          )
        : Text(
            displayText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ink,
          );
    final caption = lyricCaption(
      line,
      roman: AppState.showLyricRoman,
      translation: AppState.showLyricTranslation,
    );
    return ColoredBox(
      color: scheme.surface,
      child: Row(
        children: [
          Expanded(
            child: ClipRect(
              child: AnimatedSwitcher(
                duration: reduceMotion ? Duration.zero : NothingMotion.content,
                switchInCurve: NothingMotion.curve,
                switchOutCurve: NothingMotion.exit,
                layoutBuilder: (currentChild, previousChildren) => Stack(
                  alignment: Alignment.centerLeft,
                  children: [...previousChildren, ?currentChild],
                ),
                transitionBuilder: _lineTransitionBuilder,
                child: Align(
                  key: countdown
                      ? ValueKey(
                          '${state.providerId}:lyrics_cooldown_${state.issue.name}',
                        )
                      : ValueKey((playback, lineKey)),
                  alignment: Alignment.centerLeft,
                  child: caption == null
                      ? body
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            body,
                            Text(
                              caption,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: NothingTokens.mono(
                                const TextStyle(inherit: false),
                                fontSize: NothingTokens.captionSize,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _sourceMark(state),
            style: NothingTokens.mono(
              const TextStyle(inherit: false),
              fontSize: 8,
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (AppState.currentPlatformTrack != null &&
              (state.status == LyricsStatus.failed ||
                  state.issue == LyricsIssue.noMatch))
            GestureDetector(
              key: const ValueKey('lyrics_retry_button'),
              onTap: _cooldownSeconds(state) > 0
                  ? null
                  : () => AppState.refreshLyrics(force: true),
              child: Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Text(
                  'RETRY',
                  style: NothingTokens.mono(
                    const TextStyle(inherit: false),
                    fontSize: 8,
                    color: _cooldownSeconds(state) > 0
                        ? scheme.outline
                        : scheme.onSurface,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  
  
  Widget _appleWaiting(ColorScheme scheme, String message) {
    final style = AppState.isNothingStyle
        ? NothingTokens.mono(
            const TextStyle(inherit: false),
            fontSize: NothingTokens.captionSize,
            color: scheme.onSurfaceVariant,
          )
        : AppState.lyricsTextStyle(
            scheme.onSurface.withValues(alpha: 0.55),
          ).copyWith(fontWeight: FontWeight.w400, height: 1.2);
    const rowH = 32.0;
    const gap = 14.0;
    return Align(
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: rowH),
          const SizedBox(height: gap),
          SizedBox(
            height: rowH,
            child: Align(
              alignment: Alignment.center,
              child: Text(
                message,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: style,
              ),
            ),
          ),
          const SizedBox(height: gap),
          const SizedBox(height: rowH),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = AppState.currentScheme;
    final playback = AppState.currentPlatformTrack?.contextIdentity;
    if (_retainedPlayback != playback) _retainedState = null;
    _retainedPlayback = playback;
    final actual = AppState.lyrics.state;
    final hiding =
        AppState.hideUnavailableLyrics &&
        (actual.status == LyricsStatus.failed ||
            actual.status == LyricsStatus.unavailable);
    if (!hiding) _retainedState = actual;
    final state = hiding ? (_retainedState ?? actual) : actual;
    final displayText = _displayText(state);
    final lineKey =
        '${state.providerId}:${state.status}:${state.lineIndex}:$displayText';
    final countdown =
        state.issue == LyricsIssue.rateLimited || state.automaticRetryScheduled;
    var linePosition = AppState.lyricsPlaybackPositionMs;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final nothing = AppState.isNothingStyle;
    if (AppState.lyricsPresentation == LyricsPresentation.apple) {
      if (state.status == LyricsStatus.ready &&
          state.document?.isTimed == true) {
        return AppleLyricsStage(key: ValueKey(playback), nothing: nothing);
      }
      return _appleWaiting(scheme, displayText);
    }
    return nothing
        ? _nothingLine(
            scheme,
            state,
            displayText,
            lineKey,
            playback,
            countdown,
            reduceMotion,
          )
        : SmoothRoundedClip.mediaStrip(
            child: ColoredBox(
              color: AppState.isNothingStyle
                  ? scheme.surface
                  : MediaStripGlass.veil(scheme),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: MediaLayoutSpacing.stripHorizontalPadding,
                  vertical: 5,
                ),
                child: Row(
                  children: [
                    AnimatedSwitcher(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 180),
                      child: KeyedSubtree(
                        key: ValueKey(
                          state.providerId.isNotEmpty
                              ? state.providerId
                              : AppState.lyricsProviderChoice.name,
                        ),
                        child: _sourceIcon(state, scheme),
                      ),
                    ),
                    const SizedBox(width: MediaLayoutSpacing.stripLeadingGap),
                    Expanded(
                      
                      
                      child: ClipRect(
                        child: AnimatedSwitcher(
                          duration: LyricsContentTransition.durationFor(
                            LyricsTransitionStyle.fade,
                            reduceMotion: reduceMotion,
                          ),
                          reverseDuration:
                              AppState.wordLyricsEnabled &&
                                  AppState.wordLyricsSmokeEnabled &&
                                  !reduceMotion
                              ? LyricsSmokeMotion.tailFor(state.currentLine)
                              : LyricsContentTransition.durationFor(
                                  LyricsTransitionStyle.fade,
                                  reduceMotion: reduceMotion,
                                ),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeOutCubic.flipped,
                          layoutBuilder: (currentChild, previousChildren) =>
                              Stack(
                                alignment: Alignment.centerLeft,
                                clipBehavior: Clip.none,
                                children: [...previousChildren, ?currentChild],
                              ),
                          transitionBuilder: _lineTransitionBuilder,
                          child: Align(
                            key: countdown
                                ? ValueKey(
                                    '${state.providerId}:lyrics_cooldown_${state.issue.name}',
                                  )
                                : ValueKey((playback, lineKey)),
                            alignment: Alignment.centerLeft,
                            child:
                                state.status == LyricsStatus.loading &&
                                    AppState.currentPlatformTrack != null
                                ? _loadingContent(scheme, reduceMotion, state)
                                : state.currentLine?.isWordTimed == true &&
                                      AppState.wordLyricsEnabled
                                ? PixelAlignedText(
                                    child: _lineAndCaption(
                                      state.currentLine,
                                      WordTimedLyricsText(
                                      line: state.currentLine!,
                                      style: AppState.lyricsTextStyle(
                                        scheme.onSurface,
                                      ),
                                      highlight: scheme.onSurface,
                                      inactiveOpacity:
                                          AppState.lyricsInactiveOpacity,
                                      effect: AppState.lyricsHighlightStyle,
                                      smokeEnabled:
                                          AppState.wordLyricsSmokeEnabled,
                                      active: !hiding && AppState.showLyrics,
                                      positionMs: () {
                                        if (AppState
                                                .currentPlatformTrack
                                                ?.contextIdentity ==
                                            playback) {
                                          linePosition =
                                              AppState.lyricsPlaybackPositionMs;
                                        }
                                        return linePosition;
                                      },
                                      isPlaying: () =>
                                          AppState.isPlaying &&
                                          AppState.playbackPositionKnown &&
                                          AppState
                                                  .currentPlatformTrack
                                                  ?.contextIdentity ==
                                              playback,
                                      playbackChanges:
                                          AppState.playbackRevision,
                                    ),
                                    AppState.lyricsTextStyle(
                                      scheme.onSurfaceVariant,
                                    ).copyWith(fontSize: 12),
                                  ),
                                )
                                : PixelAlignedText(
                                    child: _lineAndCaption(
                                      state.currentLine,
                                      Text(
                                        displayText,
                                        maxLines: 2,
                                        textHeightBehavior:
                                            AppState.crispTextHeightBehavior,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppState.lyricsTextStyle(
                                          scheme.onSurface,
                                        ),
                                      ),
                                      AppState.lyricsTextStyle(
                                        scheme.onSurfaceVariant,
                                      ).copyWith(fontSize: 12),
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                    if (AppState.currentPlatformTrack != null &&
                        (state.status == LyricsStatus.failed ||
                            state.issue == LyricsIssue.noMatch))
                      IconButton(
                        key: const ValueKey('lyrics_retry_button'),
                        tooltip: _cooldownSeconds(state) > 0
                            ? '等待歌词服务恢复'
                            : '重新查询歌词',
                        icon: const Icon(Icons.refresh_rounded, size: 19),
                        onPressed: _cooldownSeconds(state) > 0
                            ? null
                            : () => AppState.refreshLyrics(force: true),
                      ),
                  ],
                ),
              ),
            ),
          );
  }
}
