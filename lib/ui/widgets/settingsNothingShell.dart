part of 'settingsPanel.dart';



extension _SettingsNothingShell on _SettingsPanelState {
  Widget _buildNothingSettingsShell() {
    final scheme = AppState.currentScheme;
    final sections = _SettingsSection.values;
    final index = _selectedSection.index;
    final sectionWidgets = _buildSettingsSectionWidgets();
    _panelDebug(
      'shell section=${_selectedSection.name} '
      'children=${sectionWidgets.length} '
      'types=${sectionWidgets.map((w) => w.runtimeType).toSet()}',
    );
    return ColoredBox(
      color: scheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Row(
              children: [
                Text(
                  'SETTINGS',
                  style: NothingTokens.mono(
                    const TextStyle(),
                    fontSize: NothingTokens.labelSize,
                    color: scheme.onSurface,
                  ).copyWith(letterSpacing: 0.18),
                ),
                const Spacer(),
                
                
                
                Text(
                  (index + 1).toString().padLeft(2, '0'),
                  style: NothingTokens.dot(
                    const TextStyle(),
                    fontSize: NothingTokens.displayMd,
                    color: scheme.onSurface,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6, left: 4),
                  child: Text(
                    '/ ${sections.length.toString().padLeft(2, '0')}',
                    style: NothingTokens.mono(
                      const TextStyle(),
                      fontSize: NothingTokens.labelSize,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _nothingHairline(scheme),
          Expanded(
            child: Flex(
              
              
              direction: widget.nothingWideLayout
                  ? Axis.vertical
                  : Axis.horizontal,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              textDirection: widget.nothingNavOnRight
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              children: [
                if (widget.nothingWideLayout)
                  _buildNothingNavRail(horizontal: true)
                else
                  SizedBox(width: 96, child: _buildNothingNavRail()),
                widget.nothingWideLayout
                    ? _nothingHairline(scheme)
                    : _nothingHairline(scheme, axis: Axis.horizontal),
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      
                      
                      
                      IgnorePointer(
                        
                        
                        
                        child: RepaintBoundary(
                          child: CustomPaint(
                            isComplex: true,
                            willChange: false,
                            painter: _NothingSheetPainter(
                              color: scheme.outlineVariant.withValues(
                                alpha: 0.55,
                              ),
                              accent: scheme.outline.withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                      ),
                      
                      
                      
                      
                      SettingsScrollViewport(
                        key: ValueKey('nothing_$_selectedSection'),
                        child: ScrollConfiguration(
                          behavior: ScrollConfiguration.of(
                            context,
                          ).copyWith(scrollbars: false),
                          child: ListView(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                            children: sectionWidgets,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _nothingHairline(scheme),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Text(
                  'NOTHING',
                  style: NothingTokens.mono(
                    const TextStyle(),
                    fontSize: 9,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                Text(
                  'SPACE GROTESK · MONO',
                  style: NothingTokens.mono(
                    const TextStyle(),
                    fontSize: 7.5,
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  
  Widget _nothingHairline(ColorScheme scheme, {Axis axis = Axis.vertical}) =>
      axis == Axis.vertical
      ? Container(height: 1, color: scheme.outlineVariant)
      : Container(width: 1, color: scheme.outlineVariant);

  
  
  Widget _buildNothingNavRail({bool horizontal = false}) {
    final scheme = AppState.currentScheme;
    final sections = _SettingsSection.values;
    final index = _selectedSection.index;
    final duration = NothingMotion.scale(
      NothingMotion.section,
      reduceMotion: MediaQuery.disableAnimationsOf(context),
    );

    if (horizontal) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = constraints.maxWidth / sections.length;
          return SizedBox(
            height: 46,
            child: Stack(
              children: [
                Positioned.fill(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: index.toDouble()),
                    duration: duration,
                    curve: NothingMotion.curve,
                    builder: (context, value, _) => Transform.translate(
                      offset: Offset(value * itemWidth, 0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          width: itemWidth,
                          height: 46,
                          child: ColoredBox(color: scheme.onSurface),
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final section in sections)
                      Expanded(
                        child: _buildNothingIndexEntry(
                          section,
                          selected: section == _selectedSection,
                          horizontal: true,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    }

    return Stack(
      alignment: Alignment.topLeft,
      children: [
        Positioned.fill(
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: index.toDouble()),
            duration: duration,
            curve: NothingMotion.curve,
            builder: (context, value, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 4 + value * 46),
                SizedBox(
                  height: 46,
                  child: ColoredBox(color: scheme.onSurface),
                ),
              ],
            ),
          ),
        ),
        Positioned.fill(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 4),
              for (final section in sections)
                _buildNothingIndexEntry(
                  section,
                  selected: section == _selectedSection,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNothingIndexEntry(
    _SettingsSection section, {
    required bool selected,
    bool horizontal = false,
  }) {
    final scheme = AppState.currentScheme;
    final number = (section.index + 1).toString().padLeft(2, '0');
    return InkWell(
      key: ValueKey('settings_section_${section.name}'),
      onTap: () => _selectSection(section),
      child: Container(
        height: 46,
        padding: EdgeInsets.symmetric(horizontal: horizontal ? 4 : 10),
        alignment: horizontal ? Alignment.center : Alignment.centerLeft,
        child: Row(
          mainAxisAlignment: horizontal
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          children: [
            Text(
              number,
              style: NothingTokens.mono(
                const TextStyle(),
                fontSize: NothingTokens.labelSize,
                color: selected
                    ? scheme.surface.withValues(alpha: 0.7)
                    : scheme.onSurfaceVariant.withValues(alpha: 0.72),
              ),
            ),
            SizedBox(width: horizontal ? 5 : 8),
            Flexible(
              child: Text(
                section.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: NothingTokens.displayFont,
                  fontFamilyFallback: NothingTokens.fontFallback,
                  fontSize: horizontal
                      ? NothingTokens.labelSize + 1
                      : NothingTokens.captionSize,
                  letterSpacing: 0.2,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? scheme.surface : scheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class _NothingSheetPainter extends CustomPainter {
  _NothingSheetPainter({required this.color, required this.accent});

  final Color color;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final fine = Paint()
      ..color = color
      ..strokeWidth = 1;
    final tick = Paint()
      ..color = accent
      ..strokeWidth = 1;
    for (double x = 16; x < size.width; x += 16) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), fine);
    }
    for (double y = 16; y < size.height; y += 16) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), fine);
    }
    for (double y = 0; y < size.height; y += 64) {
      canvas.drawLine(Offset(0, y), Offset(8, y), tick);
    }
  }

  @override
  bool shouldRepaint(_NothingSheetPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.accent != accent;
}
