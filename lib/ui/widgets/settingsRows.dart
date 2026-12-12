part of 'settingsPanel.dart';


extension _SettingsRows on _SettingsPanelState {
  Widget _buildCategoryCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    if (AppState.isNothingStyle) {
      final scheme = AppState.currentScheme;
      return Padding(
        padding: const EdgeInsets.only(bottom: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStaggeredEntry(
              Padding(
                padding: const EdgeInsets.fromLTRB(2, 2, 2, 8),
                child: Row(
                  children: [
                    Text(
                      (_nothingGroupSlot++).toString().padLeft(2, '0'),
                      style: NothingTokens.mono(
                        const TextStyle(),
                        fontSize: NothingTokens.labelSize,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontFamily: NothingTokens.displayFont,
                          fontFamilyFallback: NothingTokens.fontFallback,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(height: 1, color: scheme.outline.withValues(alpha: 0.55)),
            
            
            
            for (final child in children)
              if (child is SizedBox && child.height == 2)
                child
              else
                _buildStaggeredEntry(child),
          ],
        ),
      );
    }
    final textTheme = Theme.of(context).textTheme;
    final bool headingOverArtwork =
        AppState.enableGlow && !AppState.isNothingStyle;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStaggeredEntry(
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
              child: Row(
                children: [
                  Container(
                    key: ValueKey('settings_category_badge_$title'),
                    width: 32,
                    height: 32,
                    decoration: ShapeDecoration(
                      color: AppState.currentScheme.primaryContainer,
                      shape: SmoothSurfaceCorners.shape(
                        SmoothSurfaceCorners.small,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      icon,
                      size: 18,
                      color: AppState.currentScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 10),
                  AdaptiveMediaText(
                    title,
                    style:
                        (textTheme.titleSmall ?? const TextStyle(fontSize: 14))
                            .copyWith(
                              color: headingOverArtwork
                                  ? Colors.white
                                  : AppState.currentScheme.onSurface,
                              shadows: headingOverArtwork
                                  ? [
                                      Shadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.38,
                                        ),
                                        blurRadius: 8,
                                        offset: const Offset(0, 1),
                                      ),
                                    ]
                                  : null,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.0,
                            ),
                  ),
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: ShapeDecoration(
              color: AppState.currentScheme.surfaceContainerLow.withValues(
                alpha: 0.82,
              ),
              shape: const ContinuousSurfaceBorder(
                borderRadius: SmoothSurfaceCorners.settingsCard,
              ),
            ),
            child: SmoothRoundedClip(
              composite: false,
              borderRadius: SmoothSurfaceCorners.settingsCard,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final child in children)
                    if (child is SizedBox && child.height == 2)
                      child
                    else
                      _buildStaggeredEntry(child),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  
  
  Widget _settingHeaderBlock(
    String title,
    String? subtitle, {
    bool disabled = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: _settingTitleStyle(disabled: disabled)),
      if (subtitle != null && subtitle.isNotEmpty)
        Text(subtitle, style: _settingSubtitleStyle(disabled: disabled)),
    ],
  );
  Widget _buildDivider() => AppState.isNothingStyle
      ? Container(
          height: 1,
          margin: const EdgeInsets.symmetric(horizontal: 18),
          color: AppState.currentScheme.outlineVariant,
        )
      : const SizedBox(height: 2);

  Widget _buildContinuousSliderRow({
    required String title,
    required String subtitle,
    required double value,
    required double min,
    required double max,
    required String Function(double) valueLabel,
    required ValueChanged<double> onChanged,
    required Key sliderKey,
    required double resetValue,
    int? divisions,
    VoidCallback? onChangeEnd,
    double inputScale = 1,
    int inputFractionDigits = 0,
    String inputPrefix = '',
    String inputSuffix = '',
  }) {
    final displayedValue = value.clamp(min, max);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: _settingTitleStyle())),
              EditableSliderValue(
                key: ValueKey('value_$sliderKey'),
                title: title,
                label: valueLabel(displayedValue),
                value: displayedValue,
                min: min,
                max: max,
                inputScale: inputScale,
                fractionDigits: inputFractionDigits,
                prefix: inputPrefix,
                suffix: inputSuffix,
                onChanged: onChanged,
                onChangeEnd: onChangeEnd ?? _finishTypographyChange,
                style: AppState.isNothingStyle
                    ? NothingTokens.mono(
                        const TextStyle(),
                        fontSize: NothingTokens.captionSize,
                        color: AppState.currentScheme.onSurface,
                      )
                    : Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppState.currentScheme.primary,
                      ),
              ),
              if (AppState.isNothingStyle)
                (value - resetValue).abs() > 0.001
                    ? _nothingResetLink(
                        key: ValueKey('reset_${title}_slider'),
                        onPressed: () {
                          onChanged(resetValue);
                          (onChangeEnd ?? _finishTypographyChange)();
                        },
                      )
                    : const SizedBox.shrink()
              else
                SizedBox(
                  width: 48,
                  height: 48,
                  child: (value - resetValue).abs() > 0.001
                      ? IconButton(
                          key: ValueKey('reset_${title}_slider'),
                          tooltip: '重置$title',
                          icon: const Icon(Icons.restart_alt_rounded),
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            onChanged(resetValue);
                            (onChangeEnd ?? _finishTypographyChange)();
                          },
                        )
                      : null,
                ),
            ],
          ),
          if (subtitle.isNotEmpty)
            Text(subtitle, style: _settingSubtitleStyle()),
          if (AppState.isNothingStyle)
            _nothingSlider(
              sliderKey: sliderKey,
              value: displayedValue,
              min: min,
              max: max,
              onChanged: onChanged,
              onChangeEnd: onChangeEnd ?? _finishTypographyChange,
            )
          else
            JellySlider(
              sliderKey: sliderKey,
              value: displayedValue,
              min: min,
              max: max,
              divisions: divisions,
              label: valueLabel(displayedValue),
              semanticFormatterCallback: valueLabel,
              onChanged: onChanged,
              onChangeEnd: (_) => (onChangeEnd ?? _finishTypographyChange)(),
            ),
        ],
      ),
    );
  }

  Widget _buildTypographyPreview({
    required String title,
    required String sample,
    required TextStyle style,
    TextStyle? secondaryStyle,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: AppState.currentScheme.surfaceContainerHigh,
          shape: SmoothSurfaceCorners.shape(SmoothSurfaceCorners.control),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: _settingSubtitleStyle()),
              const SizedBox(height: 8),
              Text(
                sample,
                key: ValueKey('preview_$title'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
              if (secondaryStyle != null) ...[
                const SizedBox(height: 2),
                Text('歌手名称', style: secondaryStyle),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionalSetting({required bool visible, required Widget child}) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedSize(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 300),
      curve: Curves.easeInOutCubicEmphasized,
      alignment: Alignment.topCenter,
      child: ClipRect(
        child: AnimatedOpacity(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          opacity: visible ? 1.0 : 0.0,
          child: visible ? child : const SizedBox(width: double.infinity),
        ),
      ),
    );
  }

  TextStyle _settingTitleStyle({bool disabled = false}) {
    if (AppState.isNothingStyle) {
      return TextStyle(
        fontFamily: NothingTokens.displayFont,
        fontFamilyFallback: NothingTokens.fontFallback,
        fontSize: NothingTokens.bodySmSize,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        height: 1.3,
        color: AppState.currentScheme.onSurface.withValues(
          alpha: disabled ? 0.38 : 1.0,
        ),
      );
    }
    return (Theme.of(context).textTheme.bodyLarge ?? const TextStyle())
        .copyWith(
          color: AppState.currentScheme.onSurface.withValues(
            alpha: disabled ? 0.38 : 1.0,
          ),
          fontFamilyFallback: AppState.textFontFallback,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.0,
          height: 1.25,
        );
  }

  TextStyle _settingSubtitleStyle({bool disabled = false}) {
    if (AppState.isNothingStyle) {
      return TextStyle(
        fontFamily: NothingTokens.displayFont,
        fontFamilyFallback: NothingTokens.fontFallback,
        fontSize: NothingTokens.captionSize,
        height: 1.4,
        letterSpacing: 0,
        color: AppState.currentScheme.onSurfaceVariant.withValues(
          alpha: disabled ? 0.38 : 1.0,
        ),
      );
    }
    return (Theme.of(context).textTheme.bodySmall ?? const TextStyle())
        .copyWith(
          color: AppState.currentScheme.onSurfaceVariant.withValues(
            alpha: disabled ? 0.38 : 1.0,
          ),
          fontFamilyFallback: AppState.textFontFallback,
          letterSpacing: 0.0,
          height: 1.35,
        );
  }

  Widget _buildDropdownRow<T>(
    String title,
    String? subtitle,
    T current,
    ValueChanged<T> onChanged,
    List<DropdownMenuEntry<T>> items, {
    Widget? actionButton,
    VoidCallback? onReset,
    bool fullWidth = false,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double availableWidth = (constraints.maxWidth - 36).clamp(
          0.0,
          double.infinity,
        );
        final bool stacked =
            fullWidth ||
            AppState.isNothingStyle ||
            AppState.isVertical ||
            constraints.maxWidth < 520;
        final Widget? resetButton = onReset == null
            ? null
            : IconButton(
                key: ValueKey('reset_${title}_font'),
                tooltip: '重置$title',
                icon: const Icon(Icons.restart_alt_rounded),
                onPressed: onReset,
              );
        final double actionWidth =
            (actionButton == null ? 0 : 48) + (resetButton == null ? 0 : 48);
        final double controlWidth = stacked
            ? (availableWidth - actionWidth).clamp(0.0, double.infinity)
            : (availableWidth * 0.44).clamp(180.0, 300.0);
        final Widget titleBlock = _settingHeaderBlock(title, subtitle);
        final Widget control = AppState.isNothingStyle
            ? _NothingSelect<T>(
                key: ValueKey<String>('nothing_dropdown_${T.toString()}'),
                value: current,
                entries: items,
                onSelected: onChanged,
              )
            : Md3AnchoredSelect<T>(
                key: ValueKey<String>('dropdown_${T.toString()}_$current'),
                value: current,
                width: controlWidth,
                entries: items,
                onSelected: onChanged,
              );

        if (stacked) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                titleBlock,
                const SizedBox(height: 8),
                Row(
                  children: [
                    ?actionButton,
                    ?resetButton,
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: control,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: titleBlock),
              ?actionButton,
              ?resetButton,
              const SizedBox(width: 8),
              control,
            ],
          ),
        );
      },
    );
  }

  Widget _buildSwitchRow(
    String title,
    String? subtitle,
    bool value,
    ValueChanged<bool> onChanged, {
    bool disabled = false,
    VoidCallback? onReset,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: _settingHeaderBlock(title, subtitle, disabled: disabled),
          ),
          if (onReset != null)
            AppState.isNothingStyle
                ? _nothingResetLink(
                    key: ValueKey('reset_${title}_switch'),
                    onPressed: onReset,
                  )
                : IconButton(
                    key: ValueKey('reset_${title}_switch'),
                    tooltip: '重置$title',
                    icon: const Icon(Icons.restart_alt_rounded),
                    onPressed: onReset,
                  ),
          if (AppState.isNothingStyle)
            _nothingSwitch(value: value, onChanged: disabled ? null : onChanged)
          else
            LiquidSettingsSwitch(
              value: value,
              onChanged: disabled ? null : onChanged,
              useGlass: AppState.navigationGlassActive,
              scheme: AppState.currentScheme,
            ),
        ],
      ),
    );
  }

  Widget _buildSegmentedRow<T>(
    String title,
    String? subtitle,
    List<ButtonSegment<T>> segments,
    T current,
    ValueChanged<T> onSelected, {
    bool disabled = false,
  }) {
    final Widget titleBlock = _settingHeaderBlock(
      title,
      subtitle,
      disabled: disabled,
    );

    final Widget control = AppState.isNothingStyle
        ? _nothingSegmented<T>(
            segments,
            current,
            onSelected,
            disabled: disabled,
          )
        : IgnorePointer(
            ignoring: disabled,
            child: Opacity(
              opacity: disabled ? 0.4 : 1.0,
              child: SegmentedButton<T>(
                segments: segments,
                selected: <T>{current},
                onSelectionChanged: (Set<T> newSelection) =>
                    onSelected(newSelection.first),
                style: ButtonStyle(
                  animationDuration: const Duration(milliseconds: 300),
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  side: const WidgetStatePropertyAll(BorderSide.none),
                  shape: WidgetStatePropertyAll(
                    SmoothSurfaceCorners.shape(SmoothSurfaceCorners.control),
                  ),
                  backgroundColor: WidgetStateProperty.resolveWith((states) {
                    return states.contains(WidgetState.selected)
                        ? AppState.currentScheme.secondaryContainer
                        : AppState.currentScheme.surfaceContainerHighest
                              .withValues(alpha: 0.56);
                  }),
                  foregroundColor: WidgetStateProperty.resolveWith((states) {
                    return states.contains(WidgetState.selected)
                        ? AppState.currentScheme.onSecondaryContainer
                        : AppState.currentScheme.onSurfaceVariant;
                  }),
                  textStyle: WidgetStatePropertyAll(
                    Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontFamilyFallback: AppState.textFontFallback,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          );

    
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            titleBlock,
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: control,
            ),
          ],
        ),
      ),
    );
  }
}
