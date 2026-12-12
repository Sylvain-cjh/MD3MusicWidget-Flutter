part of 'appState.dart';





const double _standardDisplayScale = 0.90;
const double _minimumSizeRatio = 0.72;
const double _maximumSizeRatio = 1.50;
const double _minimumComponentScale = _minimumSizeRatio * _standardDisplayScale;
const double _maximumComponentScale = _maximumSizeRatio * _standardDisplayScale;

double _scaleForSizeMode(ComponentSizeMode mode, double custom) =>
    switch (mode) {
      ComponentSizeMode.small => 0.82,
      ComponentSizeMode.standard => 1.0,
      ComponentSizeMode.large => 1.22,
      ComponentSizeMode.custom => custom.clamp(
        _minimumSizeRatio,
        _maximumSizeRatio,
      ),
    };

const double _menuExtraSpace = 200.0;
const double _cardMargin = 0.0;

double _innerPlayerWidthOf(WidgetLayout l) =>
    l == WidgetLayout.vertical ? 340.0 : 480.0;

double _corePlayerHeightOf(WidgetLayout l) => AppState.showPlaybackControls
    ? (l == WidgetLayout.vertical ? 520.0 : 176.0)
    : (l == WidgetLayout.vertical ? 448.0 : 140.0);

double _spectrumPanelExtentOf(WidgetLayout l) =>
    AppState.spectrumMode == SpectrumMode.off &&
        !AppState.performanceMonitorVisible
    ? 0.0
    : 64.0;

double _lyricsPanelExtentOf(WidgetLayout l) =>
    AppState.showLyrics ? AppState.lyricsReservedExtent : 0.0;

const double _nextUpReservedExtent = 64.0;

double _nextUpPanelExtentOf(WidgetLayout l) =>
    AppState.nextUpPanelOccupied ? _nextUpReservedExtent : 0.0;

double _innerPlayerHeightOf(WidgetLayout l) =>
    _corePlayerHeightOf(l) +
    _spectrumPanelExtentOf(l) +
    _lyricsPanelExtentOf(l) +
    _nextUpPanelExtentOf(l);

double _unscaledBaseWindowWidthOf(WidgetLayout l) =>
    _innerPlayerWidthOf(l) + _cardMargin * 2;
double _unscaledBaseWindowHeightOf(WidgetLayout l) =>
    _innerPlayerHeightOf(l) + _cardMargin * 2;
double _baseWindowWidthOf(WidgetLayout l) => _unscaledBaseWindowWidthOf(l);
double _baseWindowHeightOf(WidgetLayout l) => _unscaledBaseWindowHeightOf(l);

const double _innerSettingsPanelHeight = 460.0;
const double _innerSettingsSideWidth = 360.0;

double _expandedWindowWidthOf(WidgetLayout l) =>
    _unscaledExpandedWindowWidthOf(l);
double _expandedWindowHeightOf(WidgetLayout l) =>
    _unscaledExpandedWindowHeightOf(l);
double _unscaledExpandedWindowWidthOf(WidgetLayout l) =>
    l == WidgetLayout.vertical
    ? _innerPlayerWidthOf(l) + _innerSettingsSideWidth + _cardMargin * 2
    : _unscaledBaseWindowWidthOf(l);
double _unscaledExpandedWindowHeightOf(WidgetLayout l) =>
    l == WidgetLayout.vertical
    ? _unscaledBaseWindowHeightOf(l)
    : _innerPlayerHeightOf(l) + _innerSettingsPanelHeight + _cardMargin * 2;

double _windowBaseWidthOf(WidgetLayout l) =>
    _baseWindowWidthOf(l) * AppState.componentScale;
double _windowBaseHeightOf(WidgetLayout l) =>
    _baseWindowHeightOf(l) * AppState.componentScale;
double _windowExpandedWidthOf(WidgetLayout l) =>
    _expandedWindowWidthOf(l) * AppState.componentScale;
double _windowExpandedHeightOf(WidgetLayout l) =>
    _expandedWindowHeightOf(l) * AppState.componentScale;

const double _settingsPanelHeight = _innerSettingsPanelHeight;
const double _settingsSideWidth = _innerSettingsSideWidth;


const double _canvasWidth = 700.0;
const double _canvasHeight = 800.0;

double _glowHeaderHeightOf(WidgetLayout l) =>
    l == WidgetLayout.vertical ? 360.0 : _corePlayerHeightOf(l);
Offset _revealCenterOf(WidgetLayout l) =>
    l == WidgetLayout.vertical ? const Offset(170, 170) : const Offset(80, 80);

BorderRadius _shapeRadius(MD3Shape shape, double height) {
  switch (shape) {
    case MD3Shape.circle:
      return BorderRadius.circular(height / 2);
    case MD3Shape.stadium:
      return BorderRadius.circular(999);
    case MD3Shape.roundedExtraSmall:
      return BorderRadius.circular(4);
    case MD3Shape.roundedSmall:
      return BorderRadius.circular(8);
    case MD3Shape.roundedMedium:
      return BorderRadius.circular(12);
    case MD3Shape.roundedLarge:
      return BorderRadius.circular(20);
    case MD3Shape.roundedExtraLarge:
      return BorderRadius.circular(28);
  }
}
