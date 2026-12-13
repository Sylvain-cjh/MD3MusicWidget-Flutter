part of 'settingsPanel.dart';


extension _SettingsAppearanceSection on _SettingsPanelState {
  Widget _buildThemeGroupSettings() => _buildCategoryCard(
    title: SettingsLabels.themeGroup,
    icon: Icons.palette_rounded,
    children: [
      _buildSegmentedRow(
        SettingsLabels.uiStyle,
        SettingsDescriptions.uiStyle,
        const [
          ButtonSegment(
            value: AppUiStyle.material,
            label: Text(SettingsLabels.uiStyleMaterial),
          ),
          ButtonSegment(
            value: AppUiStyle.nothing,
            label: Text(SettingsLabels.uiStyleNothing),
          ),
        ],
        AppState.uiStyle,
        (value) {
          final apply = widget.onUiStyleChanged;
          if (apply != null) {
            apply(value);
          } else {
            _updateState(() => AppState.uiStyle = value);
            widget.onThemeChanged();
          }
        },
      ),
      if (!AppState.isNothingStyle) ...[
        _buildDivider(),
        _buildDropdownRow<DynamicSchemeVariant>(
          SettingsLabels.colorTheme,
          SettingsDescriptions.colorTheme,
          AppState.themeVariant,
          (val) {
            _updateState(() => AppState.themeVariant = val);
            widget.onThemeChanged();
          },
          const [
            DropdownMenuEntry(
              value: DynamicSchemeVariant.tonalSpot,
              label: SettingsLabels.themeSoft,
            ),
            DropdownMenuEntry(
              value: DynamicSchemeVariant.vibrant,
              label: SettingsLabels.themeVibrant,
            ),
            DropdownMenuEntry(
              value: DynamicSchemeVariant.fidelity,
              label: SettingsLabels.themeFidelity,
            ),
            DropdownMenuEntry(
              value: DynamicSchemeVariant.expressive,
              label: SettingsLabels.themeExpressive,
            ),
          ],
        ),
      ],
      _buildDivider(),
      _buildSwitchRow(
        SettingsLabels.darkMode,
        null,
        AppState.themeBrightness == Brightness.dark,
        (val) {
          _updateState(
            () => AppState.themeBrightness = val
                ? Brightness.dark
                : Brightness.light,
          );
          widget.onThemeChanged();
        },
      ),
      _buildDivider(),
      _buildSwitchRow(
        SettingsLabels.liveMode,
        SettingsDescriptions.liveMode,
        AppState.liveMode,
        (value) {
          _updateState(() => AppState.liveMode = value);
          widget.onLayoutChanged();
        },
      ),
      _buildDivider(),
      _buildDropdownRow<String>(
        SettingsLabels.scenePreset,
        SettingsDescriptions.scenePreset,
        AppState.scenePresetName,
        (value) {
          if (value == '保存当前场景') {
            AppState.rememberScene('自定义');
            AppState.scenePresetName = '自定义';
          } else {
            AppState.applyScenePreset(value);
          }
          widget.onThemeChanged();
          widget.onLayoutChanged();
          unawaited(AppState.saveSettings());
        },
        const [
          DropdownMenuEntry(value: '桌面日常', label: '桌面日常'),
          DropdownMenuEntry(value: '游戏', label: '游戏'),
          DropdownMenuEntry(value: '直播', label: '直播'),
          DropdownMenuEntry(value: '沉浸听歌', label: '沉浸听歌'),
          DropdownMenuEntry(value: '极简', label: '极简'),
          DropdownMenuEntry(value: '夜间', label: '夜间'),
          DropdownMenuEntry(value: '保存当前场景', label: SettingsLabels.sceneSave),
          DropdownMenuEntry(value: '自定义', label: '自定义'),
        ],
      ),
      _buildDivider(),
      _buildSwitchRow(
        SettingsLabels.showPlaybackDiagnostics,
        SettingsDescriptions.playbackDiagnostics,
        AppState.showPlaybackDiagnostics,
        (value) {
          _updateState(() => AppState.showPlaybackDiagnostics = value);
          widget.onVisualChanged();
        },
      ),
      if (AppState.showPlaybackDiagnostics)
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Text(
            '${AppState.currentPlatformTrack?.title ?? '无歌曲'} · '
            '${AppState.lyrics.state.status.name} · '
            '${AppState.lyrics.state.providerId.isEmpty ? '无歌词来源' : AppState.lyrics.state.providerId}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      if (AppState.isNothingStyle) ...[
        _buildDivider(),
        _buildDropdownRow<NothingCoverStyle>(
          SettingsLabels.nothingCoverStyle,
          SettingsDescriptions.nothingCoverStyle,
          AppState.nothingCoverStyle,
          (value) {
            _updateState(() => AppState.nothingCoverStyle = value);
            widget.onVisualChanged();
          },
          const [
            DropdownMenuEntry(
              value: NothingCoverStyle.halftone,
              label: SettingsLabels.nothingCoverHalftone,
            ),
            DropdownMenuEntry(
              value: NothingCoverStyle.original,
              label: SettingsLabels.nothingCoverOriginal,
            ),
            DropdownMenuEntry(
              value: NothingCoverStyle.mono,
              label: SettingsLabels.nothingCoverMono,
            ),
            DropdownMenuEntry(
              value: NothingCoverStyle.duotone,
              label: SettingsLabels.nothingCoverDuotone,
            ),
          ],
        ),
        _buildDivider(),
        _buildSwitchRow(
          SettingsLabels.nothingCoverSpin,
          SettingsDescriptions.nothingCoverSpin,
          AppState.nothingCoverSpin,
          (val) {
            _updateState(() => AppState.nothingCoverSpin = val);
            widget.onVisualChanged();
          },
        ),
        _buildDivider(),
        _buildDropdownRow<NothingProgressStyle>(
          SettingsLabels.nothingProgressStyle,
          SettingsDescriptions.nothingProgressStyle,
          AppState.nothingProgressStyle,
          (value) {
            _updateState(() => AppState.nothingProgressStyle = value);
            widget.onVisualChanged();
          },
          const [
            DropdownMenuEntry(
              value: NothingProgressStyle.segmented,
              label: SettingsLabels.nothingProgressSegmented,
            ),
            DropdownMenuEntry(
              value: NothingProgressStyle.line,
              label: SettingsLabels.nothingProgressLine,
            ),
            DropdownMenuEntry(
              value: NothingProgressStyle.dots,
              label: SettingsLabels.nothingProgressDots,
            ),
            DropdownMenuEntry(
              value: NothingProgressStyle.blocks,
              label: SettingsLabels.nothingProgressBlocks,
            ),
            DropdownMenuEntry(
              value: NothingProgressStyle.ruler,
              label: SettingsLabels.nothingProgressRuler,
            ),
            DropdownMenuEntry(
              value: NothingProgressStyle.notch,
              label: SettingsLabels.nothingProgressNotch,
            ),
            DropdownMenuEntry(
              value: NothingProgressStyle.dashes,
              label: SettingsLabels.nothingProgressDashes,
            ),
            DropdownMenuEntry(
              value: NothingProgressStyle.steps,
              label: SettingsLabels.nothingProgressSteps,
            ),
          ],
        ),
      ],
      if (!AppState.isNothingStyle) ...[
        _buildDivider(),
        _buildSegmentedRow(
          SettingsLabels.navigationGlass,
          SettingsDescriptions.navigationGlass,
          const [
            ButtonSegment(
              value: NavigationGlassTier.off,
              label: Text(SettingsLabels.navigationGlassOff),
            ),
            ButtonSegment(
              value: NavigationGlassTier.standard,
              label: Text(SettingsLabels.navigationGlassStandard),
            ),
            ButtonSegment(
              value: NavigationGlassTier.lens,
              label: Text(SettingsLabels.navigationGlassLens),
            ),
          ],
          AppState.navigationGlassTier,
          (value) {
            _updateState(() => AppState.navigationGlassTier = value);
            widget.onVisualChanged();
          },
        ),
      ],
      if (!AppState.isNothingStyle) ...[
        _buildDivider(),
        _buildDropdownRow<MD3Shape>(
          SettingsLabels.settingsNavigationShape,
          SettingsDescriptions.settingsNavigationShape,
          AppState.settingsNavigationShape,
          (value) {
            _updateState(() => AppState.settingsNavigationShape = value);
            widget.onVisualChanged();
          },
          const [
            DropdownMenuEntry(
              value: MD3Shape.stadium,
              label: SettingsLabels.shapeStadium,
            ),
            DropdownMenuEntry(
              value: MD3Shape.roundedExtraSmall,
              label: SettingsLabels.shapeExtraSmall,
            ),
            DropdownMenuEntry(
              value: MD3Shape.roundedSmall,
              label: SettingsLabels.shapeSmall,
            ),
            DropdownMenuEntry(
              value: MD3Shape.roundedMedium,
              label: SettingsLabels.shapeMedium,
            ),
            DropdownMenuEntry(
              value: MD3Shape.roundedLarge,
              label: SettingsLabels.shapeLarge,
            ),
            DropdownMenuEntry(
              value: MD3Shape.roundedExtraLarge,
              label: SettingsLabels.shapeExtraLarge,
            ),
          ],
        ),
      ],
      _buildOptionalSetting(
        visible:
            AppState.themeBrightness == Brightness.dark &&
            !AppState.enableGlow &&
            !AppState.isNothingStyle,
        child: Column(
          children: [
            _buildDivider(),
            _buildSwitchRow(
              SettingsLabels.oled,
              SettingsDescriptions.oled,
              AppState.enableOledTheme,
              (val) {
                _updateState(() => AppState.enableOledTheme = val);
                widget.onBackgroundChanged();
              },
            ),
          ],
        ),
      ),
    ],
  );

  Widget _buildBackgroundGroupSettings() => _buildCategoryCard(
    title: SettingsLabels.backgroundGroup,
    icon: Icons.animation_rounded,
    children: [
      if (!AppState.isNothingStyle)
        _buildSwitchRow(
          SettingsLabels.glow,
          SettingsDescriptions.glow,
          AppState.enableGlow,
          (val) {
            _updateState(() => AppState.enableGlow = val);
            widget.onBackgroundChanged();
          },
        ),
      _buildOptionalSetting(
        visible: AppState.enableGlow && !AppState.isNothingStyle,
        child: Column(
          children: [
            _buildDivider(),
            _buildSegmentedRow(
              SettingsLabels.glowMode,
              SettingsDescriptions.glowMode,
              [
                const ButtonSegment(
                  value: GlowMode.waterfall,
                  label: Text(SettingsLabels.glowWaterfall),
                ),
                const ButtonSegment(
                  value: GlowMode.wallpaper,
                  label: Text(SettingsLabels.glowWallpaper),
                ),
                const ButtonSegment(
                  value: GlowMode.ambient,
                  label: Text(SettingsLabels.glowAmbient),
                ),
              ],
              AppState.glowMode,
              (val) {
                _updateState(() => AppState.glowMode = val);
                widget.onBackgroundChanged();
              },
            ),
            _buildDivider(),
            KeyedSubtree(
              key: const ValueKey('glow_custom_switch'),
              child: _buildSwitchRow(
                SettingsLabels.glowCustom,
                SettingsDescriptions.glowCustom,
                AppState.glowCustom,
                (value) {
                  _updateState(() => AppState.glowCustom = value);
                  widget.onBackgroundChanged();
                },
              ),
            ),
            _buildOptionalSetting(
              visible: AppState.glowCustom,
              child: _buildGlowCustomControls(),
            ),
          ],
        ),
      ),
      if (!AppState.isNothingStyle) ...[
        _buildDivider(),
        _buildSwitchRow(
          SettingsLabels.coverParallax,
          SettingsDescriptions.coverParallax,
          AppState.enable3DCover,
          (val) {
            _updateState(() => AppState.enable3DCover = val);
            widget.onVisualChanged();
          },
        ),
      ],
      if (AppState.enable3DCover && !AppState.isNothingStyle) ...[
        _buildDivider(),
        _buildSwitchRow(
          SettingsLabels.coverLayers,
          SettingsDescriptions.coverLayers,
          AppState.enableCoverLayers,
          (val) {
            _updateState(() => AppState.enableCoverLayers = val);
            widget.onVisualChanged();
          },
        ),
        if (AppState.enableCoverLayers) ...[
          _buildDivider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: ValueListenableBuilder<String>(
              valueListenable: CoverLayerService.instance.status,
              builder: (context, status, _) => Text(
                '${SettingsLabels.coverLayerStatus}：$status',
                style: _settingSubtitleStyle(),
              ),
            ),
          ),
        ],
      ],
      if (_hasTimeline && !AppState.isNothingStyle) _buildDivider(),
      if (_hasTimeline && !AppState.isNothingStyle)
        _buildSwitchRow(
          SettingsLabels.progressAutoContrast,
          SettingsDescriptions.progressAutoContrast,
          AppState.enableProgressAutoContrast,
          (val) {
            _updateState(() => AppState.enableProgressAutoContrast = val);
            widget.onVisualChanged();
          },
        ),
      if (MediaCapability.supports(
        AppState.mediaCapabilities,
        MediaCapability.spectrum,
      ))
        _buildDivider(),
      if (AppState.isNothingStyle &&
          MediaCapability.supports(
            AppState.mediaCapabilities,
            MediaCapability.spectrum,
          ))
        _buildSwitchRow(
          SettingsLabels.spectrum,
          SettingsDescriptions.spectrum,
          AppState.spectrumMode != SpectrumMode.off,
          (value) {
            _updateState(
              () => AppState.spectrumMode = value
                  ? SpectrumMode.bars
                  : SpectrumMode.off,
            );
            widget.onLayoutChanged();
          },
        ),
      if (!AppState.isNothingStyle &&
          MediaCapability.supports(
            AppState.mediaCapabilities,
            MediaCapability.spectrum,
          ))
        _buildDropdownRow<SpectrumMode>(
          SettingsLabels.spectrum,
          SettingsDescriptions.spectrum,
          AppState.spectrumMode,
          (val) {
            final bool visibilityChanged =
                (AppState.spectrumMode == SpectrumMode.off) !=
                (val == SpectrumMode.off);
            _updateState(() => AppState.spectrumMode = val);
            if (visibilityChanged) {
              widget.onLayoutChanged();
            } else {
              widget.onVisualChanged();
            }
          },
          _spectrumEntries(),
        ),
      _buildOptionalSetting(
        visible:
            !AppState.isNothingStyle &&
            AppState.spectrumMode != SpectrumMode.off &&
            MediaCapability.supports(
              AppState.mediaCapabilities,
              MediaCapability.spectrum,
            ),
        child: _buildContinuousSliderRow(
          title: SettingsLabels.spectrumThickness,
          subtitle: SettingsDescriptions.spectrumThickness,
          value: AppState.spectrumThickness,
          min: 0.35,
          max: 3,
          resetValue: AppState.defaultSpectrumThickness,
          valueLabel: (value) => '${value.toStringAsFixed(2)}×',
          inputFractionDigits: 2,
          inputSuffix: '×',
          sliderKey: const ValueKey('spectrum_thickness_slider'),
          onChanged: _updateSpectrumThickness,
          onChangeEnd: _finishSpectrumStyleChange,
        ),
      ),
      _buildOptionalSetting(
        visible:
            !AppState.isNothingStyle &&
            (AppState.spectrumMode == SpectrumMode.bars ||
                AppState.spectrumMode == SpectrumMode.mirror) &&
            MediaCapability.supports(
              AppState.mediaCapabilities,
              MediaCapability.spectrum,
            ),
        child: Column(
          children: [
            _buildSwitchRow(
              SettingsLabels.automaticSpectrumColumns,
              SettingsDescriptions.automaticSpectrumColumns,
              AppState.automaticSpectrumColumns,
              (value) => _updateSpectrumStyle(
                () => AppState.automaticSpectrumColumns = value,
              ),
            ),
            _buildOptionalSetting(
              visible: !AppState.automaticSpectrumColumns,
              child: _buildContinuousSliderRow(
                title: SettingsLabels.spectrumColumnCount,
                subtitle: SettingsDescriptions.spectrumColumnCount,
                value: AppState.spectrumColumnCount.toDouble(),
                min: 1,
                max: 128,
                divisions: 127,
                resetValue: 32,
                valueLabel: (value) => '${value.round()} 根',
                inputSuffix: '根',
                sliderKey: const ValueKey('spectrum_column_count_slider'),
                onChanged: (value) => _updateSpectrumStyle(
                  () => AppState.spectrumColumnCount = value.round().clamp(
                    1,
                    128,
                  ),
                ),
                onChangeEnd: _finishSpectrumStyleChange,
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _buildRightCoverGroupSettings() => _buildCategoryCard(
    title: SettingsLabels.rightCoverGroup,
    icon: Icons.gradient_rounded,
    children: [
      _buildContinuousSliderRow(
        title: SettingsLabels.rightCoverDarkening,
        subtitle: SettingsDescriptions.rightCoverDarkening,
        value: AppState.rightCoverDarkening,
        min: 0,
        max: 0.85,
        resetValue: AppState.defaultRightCoverDarkening,
        valueLabel: (value) => '${(value * 100).round()}%',
        inputScale: 100,
        inputSuffix: '%',
        sliderKey: const ValueKey('right_cover_darkening_slider'),
        onChanged: (value) =>
            _updateRightArtwork(() => AppState.rightCoverDarkening = value),
        onChangeEnd: _finishRightArtworkChange,
      ),
      KeyedSubtree(
        key: const ValueKey('right_cover_fade_linked_switch'),
        child: _buildSwitchRow(
          SettingsLabels.rightCoverFadeLinked,
          SettingsDescriptions.rightCoverFadeLinked,
          AppState.rightCoverFadeLinked,
          (value) {
            _updateRightArtwork(() => AppState.setRightCoverFadeLinked(value));
            _finishRightArtworkChange();
          },
        ),
      ),
      _buildOptionalSetting(
        visible: AppState.rightCoverFadeLinked,
        child: _buildRightCoverFadeSlider(
          title: SettingsLabels.rightCoverFadeLength,
          subtitle: SettingsDescriptions.rightCoverFadeLength,
          value: AppState.rightCoverFadeLength,
          keyName: 'right_cover_fade_slider',
          onChanged: (value) => AppState.rightCoverFadeLength = value,
        ),
      ),
      _buildOptionalSetting(
        visible: !AppState.rightCoverFadeLinked,
        child: Column(
          children: [
            _buildRightCoverFadeSlider(
              title: SettingsLabels.rightCoverFadeX,
              value: AppState.rightCoverFadeLengthX,
              keyName: 'right_cover_fade_x_slider',
              onChanged: (value) => AppState.rightCoverFadeLengthX = value,
            ),
            _buildRightCoverFadeSlider(
              title: SettingsLabels.rightCoverFadeY,
              value: AppState.rightCoverFadeLengthY,
              keyName: 'right_cover_fade_y_slider',
              onChanged: (value) => AppState.rightCoverFadeLengthY = value,
            ),
          ],
        ),
      ),
      _buildContinuousSliderRow(
        title: SettingsLabels.rightCoverBlur,
        subtitle: SettingsDescriptions.rightCoverBlur,
        value: AppState.rightCoverBlur,
        min: 0,
        max: 6,
        resetValue: AppState.defaultRightCoverBlur,
        valueLabel: (value) => value.toStringAsFixed(1),
        inputFractionDigits: 1,
        sliderKey: const ValueKey('right_cover_blur_slider'),
        onChanged: (value) =>
            _updateRightArtwork(() => AppState.rightCoverBlur = value),
        onChangeEnd: _finishRightArtworkChange,
      ),
    ],
  );

  Widget _buildGlowCustomControls() {
    final mode = AppState.glowMode;
    return Column(
      children: [
        _buildGlowSlider(
          title: SettingsLabels.glowBlur,
          subtitle: SettingsDescriptions.glowBlur,
          value: AppState.glowBlur,
          min: AppState.minGlowBlur,
          max: AppState.maxGlowBlur,
          resetValue: AppState.defaultGlowBlur,
          keyName: 'glow_blur_slider',
          fractionDigits: 0,
          valueLabel: (value) => value.round().toString(),
          raster: true,
          onChanged: (value) => AppState.glowBlur = value,
        ),
        _buildGlowSlider(
          title: SettingsLabels.glowScrim,
          subtitle: SettingsDescriptions.glowScrim,
          value: AppState.glowScrim,
          min: AppState.minGlowScrim,
          max: AppState.maxGlowScrim,
          resetValue: AppState.defaultGlowScrim,
          keyName: 'glow_scrim_slider',
          inputScale: 100,
          inputSuffix: '%',
          valueLabel: (value) => '${(value * 100).round()}%',
          raster: false,
          onChanged: (value) => AppState.glowScrim = value,
        ),
        if (mode == GlowMode.waterfall) ...[
          _buildGlowSlider(
            title: SettingsLabels.glowWaterfallBand,
            subtitle: SettingsDescriptions.glowWaterfallBand,
            value: AppState.glowWaterfallBand,
            min: AppState.minWaterfallBand,
            max: AppState.maxWaterfallBand,
            resetValue: AppState.defaultWaterfallBand,
            keyName: 'glow_waterfall_band_slider',
            inputScale: 100,
            inputSuffix: '%',
            valueLabel: (value) => '${(value * 100).round()}%',
            raster: true,
            onChanged: (value) => AppState.glowWaterfallBand = value,
          ),
          _buildGlowSlider(
            title: SettingsLabels.glowWaterfallFade,
            subtitle: SettingsDescriptions.glowWaterfallFade,
            value: AppState.glowWaterfallFade,
            min: AppState.minWaterfallFade,
            max: AppState.maxWaterfallFade,
            resetValue: AppState.defaultWaterfallFade,
            keyName: 'glow_waterfall_fade_slider',
            inputScale: 100,
            inputSuffix: '%',
            valueLabel: (value) => '${(value * 100).round()}%',
            raster: true,
            onChanged: (value) => AppState.glowWaterfallFade = value,
          ),
          _buildGlowSlider(
            title: SettingsLabels.glowWaterfallOverlap,
            subtitle: SettingsDescriptions.glowWaterfallOverlap,
            value: AppState.glowWaterfallOverlap,
            min: AppState.minWaterfallOverlap,
            max: AppState.maxWaterfallOverlap,
            resetValue: AppState.defaultWaterfallOverlap,
            keyName: 'glow_waterfall_overlap_slider',
            inputScale: 100,
            inputSuffix: '%',
            valueLabel: (value) => '${(value * 100).round()}%',
            raster: true,
            onChanged: (value) => AppState.glowWaterfallOverlap = value,
          ),
        ],
        if (mode == GlowMode.ambient) ...[
          _buildGlowSlider(
            title: SettingsLabels.glowAmbientSaturation,
            subtitle: SettingsDescriptions.glowAmbientSaturation,
            value: AppState.glowAmbientSaturation,
            min: AppState.minAmbientSaturation,
            max: AppState.maxAmbientSaturation,
            resetValue: AppState.defaultAmbientSaturation,
            keyName: 'glow_ambient_saturation_slider',
            fractionDigits: 2,
            valueLabel: (value) => value.toStringAsFixed(2),
            raster: true,
            onChanged: (value) => AppState.glowAmbientSaturation = value,
          ),
          _buildGlowSlider(
            title: SettingsLabels.glowAmbientContrast,
            subtitle: SettingsDescriptions.glowAmbientContrast,
            value: AppState.glowAmbientContrast,
            min: AppState.minAmbientContrast,
            max: AppState.maxAmbientContrast,
            resetValue: AppState.defaultAmbientContrast,
            keyName: 'glow_ambient_contrast_slider',
            fractionDigits: 2,
            valueLabel: (value) => value.toStringAsFixed(2),
            raster: true,
            onChanged: (value) => AppState.glowAmbientContrast = value,
          ),
          _buildGlowSlider(
            title: SettingsLabels.glowAmbientScale,
            subtitle: SettingsDescriptions.glowAmbientScale,
            value: AppState.glowAmbientScale,
            min: AppState.minAmbientScale,
            max: AppState.maxAmbientScale,
            resetValue: AppState.defaultAmbientScale,
            keyName: 'glow_ambient_scale_slider',
            fractionDigits: 2,
            valueLabel: (value) => value.toStringAsFixed(2),
            raster: true,
            onChanged: (value) => AppState.glowAmbientScale = value,
          ),
        ],
      ],
    );
  }

  Widget _buildGlowSlider({
    required String title,
    required String subtitle,
    required double value,
    required double min,
    required double max,
    required double resetValue,
    required String keyName,
    required String Function(double) valueLabel,
    required ValueChanged<double> onChanged,
    required bool raster,
    int fractionDigits = 0,
    double inputScale = 1,
    String inputSuffix = '',
  }) => _buildContinuousSliderRow(
    title: title,
    subtitle: subtitle,
    value: value,
    min: min,
    max: max,
    resetValue: resetValue,
    valueLabel: valueLabel,
    inputScale: inputScale,
    inputFractionDigits: fractionDigits,
    inputSuffix: inputSuffix,
    sliderKey: ValueKey(keyName),
    onChanged: (next) => _stageGlowValue(() => onChanged(next), raster: raster),
    onChangeEnd: _finishGlowValue,
  );

  Widget _buildPerformanceGroupSettings() => _buildCategoryCard(
    title: SettingsLabels.performanceGroup,
    icon: Icons.speed_rounded,
    children: [
      _buildSwitchRow(
        SettingsLabels.performanceMonitor,
        SettingsDescriptions.performanceMonitor,
        AppState.showPerformanceMonitor,
        (value) {
          final wasVisible = AppState.performanceMonitorVisible;
          _updateState(() => AppState.showPerformanceMonitor = value);
          AppState.notifyPerformanceChanged();
          if (value &&
              AppState.performanceMetricEnabled(PerformanceMetric.fps)) {
            unawaited(_refreshPerformanceProcesses());
          }
          if (AppState.spectrumMode == SpectrumMode.off &&
              wasVisible != AppState.performanceMonitorVisible) {
            widget.onLayoutChanged();
          } else {
            widget.onVisualChanged();
          }
        },
      ),
      _buildOptionalSetting(
        visible: AppState.showPerformanceMonitor,
        child: Column(
          children: [
            _buildDivider(),
            for (final metric in PerformanceMetric.values)
              KeyedSubtree(
                key: ValueKey('performance_toggle_${metric.name}'),
                child: _buildSwitchRow(
                  _performanceMetricLabel(metric),
                  null,
                  AppState.performanceMetricEnabled(metric),
                  (value) => _setPerformanceMetric(metric, value),
                ),
              ),
            _buildOptionalSetting(
              visible: AppState.performanceMetricEnabled(PerformanceMetric.fps),
              child: ValueListenableBuilder<String>(
                valueListenable: SystemPerformanceProvider.fpsStatus,
                builder: (context, status, _) => Column(
                  children: [
                    _buildDropdownRow<String>(
                      SettingsLabels.performanceProcess,
                      SettingsDescriptions.performanceFpsStatus(status),
                      AppState.performanceProcessExecutable,
                      (value) {
                        _updateState(
                          () => AppState.performanceProcessExecutable = value,
                        );
                        AppState.notifyPerformanceChanged();
                        unawaited(AppState.saveSettings());
                      },
                      _performanceProcessEntries(),
                      fullWidth: true,
                      actionButton: IconButton(
                        tooltip: '刷新程序列表',
                        onPressed: _performanceProcessesLoading
                            ? null
                            : _refreshPerformanceProcesses,
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                    ),
                    if (status == 'permissionDenied')
                      TextButton.icon(
                        onPressed: _restartMonitorElevated,
                        icon: const Icon(Icons.admin_panel_settings_outlined),
                        label: const Text(SettingsLabels.performanceAuthorize),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _buildStorageGroupSettings() => _buildCategoryCard(
    title: SettingsLabels.storageGroup,
    icon: Icons.storage_rounded,
    children: [
      _buildCacheDirectoryRow(),
      _buildDivider(),
      _buildContinuousSliderRow(
        title: SettingsLabels.lyricsCacheLimit,
        subtitle: SettingsDescriptions.lyricsCacheLimit,
        value: AppState.lyricsCacheLimitMiB.toDouble(),
        min: 0,
        max: 256,
        divisions: 256,
        resetValue: 16,
        valueLabel: SettingsLabels.cacheCapacity,
        inputSuffix: 'MiB',
        sliderKey: const ValueKey('lyrics_cache_limit_slider'),
        onChanged: (value) => _updateCacheLimit(
          () => AppState.lyricsCacheLimitMiB = value.round(),
        ),
        onChangeEnd: _finishCacheLimitChange,
      ),
      _buildDivider(),
      _buildContinuousSliderRow(
        title: SettingsLabels.backgroundCacheLimit,
        subtitle: SettingsDescriptions.backgroundCacheLimit,
        value: AppState.backgroundCacheLimitMiB.toDouble(),
        min: 0,
        max: 1024,
        divisions: 1024,
        resetValue: 128,
        valueLabel: SettingsLabels.cacheCapacity,
        inputSuffix: 'MiB',
        sliderKey: const ValueKey('background_cache_limit_slider'),
        onChanged: (value) => _updateCacheLimit(
          () => AppState.backgroundCacheLimitMiB = value.round(),
        ),
        onChangeEnd: _finishCacheLimitChange,
      ),
      Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              SettingsDescriptions.cacheDiskOnly,
              style: _settingSubtitleStyle(),
            ),
            const SizedBox(height: 8),
            FilledButton.tonal(
              onPressed: () async {
                final clear = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    shape: SmoothSurfaceCorners.dialog,
                    title: const Text(SettingsLabels.clearCaches),
                    content: const Text(
                      '只清理本程序保存的歌词和背景源图，不会删除你的歌单、LRC 文件或当前画面。',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('取消'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('清理'),
                      ),
                    ],
                  ),
                );
                if (clear == true) {
                  await AppState.clearPersistentCaches();
                  if (mounted) _updateState(() {});
                }
              },
              child: const Text(SettingsLabels.clearCaches),
            ),
          ],
        ),
      ),
    ],
  );
}
