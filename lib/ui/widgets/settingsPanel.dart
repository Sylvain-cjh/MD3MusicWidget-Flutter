import 'dart:async';
import 'dart:io' show File, FileMode, Platform;
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../core/appState.dart';
import '../../core/snapshotProbe.dart';
import '../../core/appUiStyle.dart';
import '../../core/mediaProvider.dart';
import '../../core/musicSourceService.dart';
import '../../core/systemPerformanceProvider.dart';
import '../../core/qqMusicPlaylistQueueProvider.dart';
import '../../core/neteasePlaylistQueueProvider.dart';
import '../../core/platformProvider.dart';
import '../animations/mediaMotionTokens.dart';
import 'md3AnchoredSelect.dart';
import 'settingsDescriptions.dart';
import 'settingsLabels.dart';
import 'settingsGlassBackdrop.dart';
import 'settingsSectionNavigation.dart';
import 'settingsScrollViewport.dart';
import 'settingsAboutPage.dart';
import 'settingsLicensesPage.dart';
import 'adaptiveMediaText.dart';
import 'jellySlider.dart';
import 'editableSliderValue.dart';
import 'liquidSettingsSwitch.dart';
import 'smoothRoundedClip.dart';
import 'continuousSurfaceBorder.dart';
import '../../core/coverLayers.dart';

part 'settingsWindowSection.dart';
part 'settingsAppearanceSection.dart';
part 'settingsPlaybackSection.dart';
part 'settingsLyricsSection.dart';
part 'settingsTypographySection.dart';
part 'settingsActions.dart';
part 'settingsChoiceEntries.dart';
part 'settingsMediaOptions.dart';
part 'settingsRows.dart';
part 'settingsNothingShell.dart';
part 'settingsNothingControls.dart';


final String? _panelDebugPath = Platform.environment['NOTHING_DOT_DEBUG'];

void _panelDebug(String message) {
  final path = _panelDebugPath;
  if (path == null) return;
  try {
    File(path).writeAsStringSync(
      '${DateTime.now().toIso8601String()} $message${Platform.lineTerminator}',
      mode: FileMode.append,
    );
  } catch (_) {}
}

enum _SettingsSection {
  window,
  appearance,
  playback,
  lyrics,
  typography,
  about,
}

extension on _SettingsSection {
  String get label => switch (this) {
    _SettingsSection.window => SettingsLabels.windowTab,
    _SettingsSection.appearance => SettingsLabels.appearanceTab,
    _SettingsSection.playback => SettingsLabels.playbackTab,
    _SettingsSection.lyrics => SettingsLabels.lyricsTab,
    _SettingsSection.typography => SettingsLabels.typographyTab,
    _SettingsSection.about => SettingsLabels.aboutTab,
  };

  IconData get icon => switch (this) {
    _SettingsSection.window => Icons.dashboard_customize_rounded,
    _SettingsSection.appearance => Icons.palette_rounded,
    _SettingsSection.playback => Icons.music_note_rounded,
    _SettingsSection.lyrics => Icons.lyrics_rounded,
    _SettingsSection.typography => Icons.text_fields_rounded,
    _SettingsSection.about => Icons.info_outline_rounded,
  };
}

class SettingsPanel extends StatefulWidget {
  final VoidCallback onThemeChanged;

  
  
  final ValueChanged<AppUiStyle>? onUiStyleChanged;
  final VoidCallback onVisualChanged;
  final VoidCallback onBackgroundChanged;
  final VoidCallback onLayoutChanged;
  final VoidCallback onWindowBehaviorChanged;
  final bool isMousePassthroughAvailable;
  final Future<String?> Function(String)? resolveQqPlaylistLink;
  final GlobalKey? glassBackdropKey;
  final bool glassCaptureReady;

  
  
  final bool nothingNavOnRight;

  
  
  final bool nothingWideLayout;

  const SettingsPanel({
    super.key,
    required this.onThemeChanged,
    this.onUiStyleChanged,
    required this.onVisualChanged,
    required this.onBackgroundChanged,
    required this.onLayoutChanged,
    required this.onWindowBehaviorChanged,
    required this.isMousePassthroughAvailable,
    this.resolveQqPlaylistLink,
    this.glassBackdropKey,
    this.glassCaptureReady = false,
    this.nothingNavOnRight = false,
    this.nothingWideLayout = false,
  });

  @override
  State<SettingsPanel> createState() => _SettingsPanelState();
}

class _SettingsPanelState extends State<SettingsPanel>
    with SingleTickerProviderStateMixin {
  late bool _hasTimeline;
  bool _hasWordTiming = false;
  
  
  _SettingsSection _selectedSection = AppState.isNothingStyle
      ? _SettingsSection.appearance
      : _SettingsSection.window;
  int _sectionEntryDirection = 1;
  double _sectionEntryTravel = 18;
  late final AnimationController _sectionEntryController;
  int _entrySlot = 0;
  List<MusicSource> _sources = const [];
  bool _sourcesLoading = false;
  String? _sourceError;
  int _sourceRequestSerial = 0;
  Timer? _typographySaveTimer;
  Timer? _rightArtworkSaveTimer;
  Timer? _cacheLimitSaveTimer;
  Timer? _spectrumStyleSaveTimer;
  Timer? _glowApplyTimer;
  Timer? _glowSaveTimer;
  List<PerformanceProcess> _performanceProcesses = const [];
  bool _performanceProcessesLoading = false;
  bool _cacheDirectoryChanging = false;
  String? _cacheDirectoryError;
  int _nothingGroupSlot = 0;
  final _nothingSectionScroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _sectionEntryController = AnimationController(
      vsync: this,
      duration: MediaMotionTokens.settingsSection,
      value: 1,
    );
    _hasTimeline = AppState.playbackDurationMs > 0;
    _hasWordTiming = AppState.lyrics.state.document?.isWordTimed == true;
    AppState.lyrics.addListener(_handleWordTiming);
    AppState.playbackRevision.addListener(_handleTimelineAvailability);
    AppState.fontsRevision.addListener(_handleFontsChanged);
  }

  @override
  void dispose() {
    AppState.lyrics.removeListener(_handleWordTiming);
    _sourceRequestSerial++;
    _sectionEntryController.dispose();
    _nothingSectionScroll.dispose();
    if (_typographySaveTimer?.isActive == true) _finishTypographyChange();
    if (_rightArtworkSaveTimer?.isActive == true) _finishRightArtworkChange();
    if (_cacheLimitSaveTimer?.isActive == true) _finishCacheLimitChange();
    if (_spectrumStyleSaveTimer?.isActive == true) _finishSpectrumStyleChange();
    if (_glowApplyTimer?.isActive == true || _glowSaveTimer?.isActive == true) {
      _finishGlowValue();
    }
    AppState.playbackRevision.removeListener(_handleTimelineAvailability);
    AppState.fontsRevision.removeListener(_handleFontsChanged);
    super.dispose();
  }

  void _selectSection(_SettingsSection section) {
    if (_selectedSection == section) return;
    final reduce = MediaQuery.disableAnimationsOf(context);
    
    
    
    if (!reduce) _sectionEntryController.value = 0;
    if (_nothingSectionScroll.hasClients) _nothingSectionScroll.jumpTo(0);
    setState(() {
      if (AppState.isNothingStyle) {
        _sectionEntryDirection = 1;
        _sectionEntryTravel = 32;
      } else {
        final delta = section.index - _selectedSection.index;
        _sectionEntryDirection = delta.isNegative ? -1 : 1;
        _sectionEntryTravel = (12.0 + delta.abs() * 6).clamp(18.0, 36.0);
      }
      _selectedSection = section;
    });
    if (reduce) {
      _sectionEntryController.value = 1;
    } else {
      _sectionEntryController.forward(from: 0);
    }
    if (section == _SettingsSection.playback) unawaited(_refreshSources());
    if (section == _SettingsSection.appearance) {
      unawaited(_refreshPerformanceProcesses());
    }
  }

  Widget _buildSectionNavigation() {
    final sections = _SettingsSection.values;
    return RepaintBoundary(
      key: const ValueKey('settings_navigation_repaint'),
      child: SettingsSectionNavigation(
        destinations: [
          for (final section in sections)
            SettingsSectionDestination(
              section.name,
              section.label,
              section.icon,
            ),
        ],
        selectedIndex: _selectedSection.index,
        shape: AppState.settingsNavigationShape,
        glassBackdropKey: AppState.navigationGlassActive
            ? widget.glassBackdropKey
            : null,
        glassCaptureReady: widget.glassCaptureReady,
        onSelected: (index) => _selectSection(sections[index]),
      ),
    );
  }

  Widget _buildStaggeredEntry(Widget child) {
    final slot = _entrySlot++;
    if (MediaQuery.disableAnimationsOf(context)) return child;
    if (AppState.isNothingStyle) {
      
      
      
      final start = 0.5 * slot / (slot + 4);
      final move = Interval(start, 1, curve: NothingMotion.enter);
      final travel = math.max(18.0, 36.0 - slot * 2.5);
      return AnimatedBuilder(
        animation: _sectionEntryController,
        child: child,
        builder: (context, child) {
          
          
          if (_sectionEntryController.isCompleted) return child!;
          final remaining = 1 - move.transform(_sectionEntryController.value);
          return Transform.translate(
            key: ValueKey('settings_entry_motion_$slot'),
            offset: Offset(travel * remaining, 0),
            child: child,
          );
        },
      );
    }
    final start = (slot * 0.10).clamp(0.0, 0.50);
    final travel = Interval(
      start,
      1,
      curve: MediaMotionTokens.compactSurfaceCurve,
    );
    final reveal = Interval(
      start,
      .80 + start * .20,
      curve: MediaMotionTokens.surfaceOpacityCurve,
    );
    return AnimatedBuilder(
      animation: _sectionEntryController,
      child: child,
      builder: (context, child) {
        final time = _sectionEntryController.value;
        return Opacity(
          key: ValueKey('settings_entry_$slot'),
          opacity: reveal.transform(time),
          child: Transform.translate(
            key: ValueKey('settings_entry_motion_$slot'),
            offset: Offset(
              (_sectionEntryTravel + slot.clamp(0, 6)) *
                  _sectionEntryDirection *
                  (1 - travel.transform(time)),
              0,
            ),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    _entrySlot = 0;
    _nothingGroupSlot = 0;
    
    
    
    final nothing = AppState.isNothingStyle;
    _sectionEntryController.duration = nothing
        ? NothingMotion.scale(
            NothingMotion.section,
            reduceMotion: MediaQuery.disableAnimationsOf(context),
          )
        : MediaMotionTokens.settingsSection;
    
    
    return RepaintBoundary(
      key: SnapshotProbe.settingsKey,
      child: AnimatedSwitcher(
        
        
        duration: nothing
            ? NothingMotion.surface
            : MediaMotionTokens.settingsDisclosure,
        reverseDuration: nothing
            ? NothingMotion.surface
            : MediaMotionTokens.settingsDismissal,
        switchInCurve: nothing
            ? NothingMotion.curve
            : MediaMotionTokens.surfaceOpacityCurve,
        switchOutCurve: nothing ? NothingMotion.exit : Curves.easeInCubic,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topLeft,
          children: [...previous, ?current],
        ),
        child: nothing
            ? KeyedSubtree(
                key: const ValueKey('settings_nothing'),
                child: _buildNothingSettingsShell(),
              )
            : KeyedSubtree(
                key: const ValueKey('settings_material'),
                child: _buildMaterialSettings(context),
              ),
      ),
    );
  }

  Widget _buildMaterialSettings(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bool headingsOverArtwork =
        AppState.enableGlow && !AppState.isNothingStyle;
    final Color headingColor = headingsOverArtwork
        ? Colors.white
        : AppState.currentScheme.onSurface;
    final Color headingSupportingColor = headingsOverArtwork
        ? Colors.white.withValues(alpha: 0.78)
        : AppState.currentScheme.onSurfaceVariant;
    final List<Shadow>? headingShadows = headingsOverArtwork
        ? [
            Shadow(
              color: Colors.black.withValues(alpha: 0.38),
              blurRadius: 8,
              offset: const Offset(0, 1),
            ),
          ]
        : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SmoothSurfaceCorners.settingsEdge,
        20,
        SmoothSurfaceCorners.settingsEdge,
        SmoothSurfaceCorners.settingsEdge,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SmoothSurfaceCorners.settingsGroupInset,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AdaptiveMediaText(
                  SettingsLabels.heading,
                  style:
                      (textTheme.headlineSmall ?? const TextStyle(fontSize: 24))
                          .copyWith(
                            color: headingColor,
                            shadows: headingShadows,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.3,
                          ),
                ),
                const SizedBox(height: 4),
                AdaptiveMediaText(
                  SettingsDescriptions.overview,
                  style: (textTheme.bodySmall ?? const TextStyle(fontSize: 12))
                      .copyWith(
                        color: headingSupportingColor,
                        shadows: headingShadows,
                        letterSpacing: 0.0,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildSectionNavigation(),
          const SizedBox(height: 8),
          Expanded(
            child: RepaintBoundary(
              key: const ValueKey('settings_scroll_surface'),
              child: SettingsGlassBackdrop(
                sourceKey:
                    AppState.navigationGlassActive &&
                        _selectedSection != _SettingsSection.about
                    ? widget.glassBackdropKey
                    : null,
                ready: widget.glassCaptureReady,
                backgroundRevision: AppState.backgroundRevision,
                child: SettingsScrollViewport(
                  key: ValueKey(_selectedSection),
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(
                      context,
                    ).copyWith(scrollbars: false),
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        SmoothSurfaceCorners.settingsGroupInset,
                        12,
                        SmoothSurfaceCorners.settingsGroupInset,
                        40,
                      ),
                      children: [..._buildSettingsSectionWidgets()],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSettingsSectionWidgets() => [
    if (_selectedSection == _SettingsSection.window)
      _buildWindowGroupSettings(),
    if (_selectedSection == _SettingsSection.appearance)
      _buildThemeGroupSettings(),
    if (_selectedSection == _SettingsSection.appearance &&
        !AppState.isNothingStyle)
      _buildBackgroundGroupSettings(),
    if (_selectedSection == _SettingsSection.appearance &&
        !AppState.isVertical &&
        !AppState.isNothingStyle)
      _buildRightCoverGroupSettings(),
    if (_selectedSection == _SettingsSection.appearance && !AppState.liveMode)
      _buildPerformanceGroupSettings(),
    if (_selectedSection == _SettingsSection.appearance)
      _buildStorageGroupSettings(),
    if (_selectedSection == _SettingsSection.playback)
      _buildPlaybackGroupSettings(),
    if (_selectedSection == _SettingsSection.playback)
      _buildNextUpGroupSettings(),
    if (_selectedSection == _SettingsSection.lyrics)
      _buildLyricsGroupSettings(),
    if (_selectedSection == _SettingsSection.typography)
      _buildTypographyGroupSettings(),
    if (_selectedSection == _SettingsSection.about)
      _buildStaggeredEntry(const SettingsAboutPage()),
  ];

  void _updateState(VoidCallback change) => setState(change);
}
