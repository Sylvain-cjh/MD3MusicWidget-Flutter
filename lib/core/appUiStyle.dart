import 'package:flutter/material.dart';

import '../ui/widgets/continuousSurfaceBorder.dart';




enum AppUiStyle {
  material,
  nothing;

  String get storageName => name;

  static AppUiStyle fromStorage(Object? value) {
    if (value is String) {
      for (final style in values) {
        if (style.name == value) return style;
      }
    }
    return AppUiStyle.material;
  }
}







abstract final class NothingMotion {
  
  static const Duration instant = Duration(milliseconds: 90);

  
  static const Duration quick = Duration(milliseconds: 140);

  
  static const Duration content = Duration(milliseconds: 220);

  
  static const Duration section = Duration(milliseconds: 240);

  
  static const Duration surface = Duration(milliseconds: 260);

  
  
  static const Duration spectrum = Duration(milliseconds: 90);

  
  static const Duration spin = Duration(seconds: 14);

  
  static const Curve curve = Cubic(0.2, 0, 0, 1);

  
  static const Curve enter = Cubic(0.16, 1, 0.3, 1);

  
  static const Curve exit = Cubic(0.4, 0, 1, 1);

  
  static Duration scale(Duration value, {required bool reduceMotion}) =>
      reduceMotion ? Duration.zero : value;
}






abstract final class NothingTokens {
  static const String displayFont = 'Space Grotesk';
  static const String monoFont = 'Space Mono';

  
  static const String dotFont = 'Doto';

  
  
  static const List<String> fontFallback = [
    'MiSans',
    'Segoe UI Variable Text',
    'Segoe UI',
    'Microsoft YaHei UI',
    'Microsoft YaHei',
  ];

  
  static const Color black = Color(0xFF000000);
  static const Color surfaceDark = Color(0xFF111111);
  static const Color surfaceRaisedDark = Color(0xFF1A1A1A);
  static const Color borderDark = Color(0xFF222222);
  static const Color borderVisibleDark = Color(0xFF333333);
  static const Color textDisabledDark = Color(0xFF666666);
  static const Color textSecondaryDark = Color(0xFF999999);
  static const Color textPrimaryDark = Color(0xFFE8E8E8);
  static const Color textDisplayDark = Color(0xFFFFFFFF);

  
  static const Color paperLight = Color(0xFFF5F5F5);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceRaisedLight = Color(0xFFF0F0F0);
  static const Color borderLight = Color(0xFFE8E8E8);
  static const Color borderVisibleLight = Color(0xFFCCCCCC);
  static const Color textDisabledLight = Color(0xFF999999);
  static const Color textSecondaryLight = Color(0xFF666666);
  static const Color textPrimaryLight = Color(0xFF1A1A1A);
  static const Color textDisplayLight = Color(0xFF000000);

  
  static const Color accent = Color(0xFFD71921);
  static const Color success = Color(0xFF4A9E5C);
  static const Color warning = Color(0xFFD4A843);
  static const Color interactiveDark = Color(0xFF5B9BF6);
  static const Color interactiveLight = Color(0xFF007AFF);

  
  static const double displayXl = 72;
  static const double displayLg = 48;
  static const double displayMd = 36;
  static const double headingSize = 24;
  static const double subheadingSize = 18;
  static const double bodySize = 16;
  static const double bodySmSize = 14;
  static const double captionSize = 12;
  static const double captionTracking = 0.04;
  static const double labelSize = 11;
  static const double labelTracking = 0.08;

  
  static const double space2xs = 2;
  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 16;
  static const double spaceLg = 24;
  static const double spaceXl = 32;
  static const double space2xl = 48;
  static const double space3xl = 64;
  static const double space4xl = 96;

  
  static const double buttonHeight = 44;
  static const double rowHeight = 44;

  static const double cardRadius = 12;

  
  
  
  static const double windowRadius = 18;
  static const double controlRadius = 8;
  static const double technicalRadius = 4;
  static const double pillRadius = 999;

  static bool isDark(Brightness brightness) => brightness == Brightness.dark;

  
  
  static ColorScheme colorScheme(Brightness brightness) {
    final dark = isDark(brightness);
    final surface = dark ? black : paperLight;
    final containerLow = dark ? const Color(0xFF0A0A0A) : surfaceLight;
    final container = dark ? surfaceDark : surfaceLight;
    final containerHigh = dark ? surfaceRaisedDark : surfaceRaisedLight;
    final outline = dark ? borderVisibleDark : borderVisibleLight;
    final outlineVariant = dark ? borderDark : borderLight;
    final onSurface = dark ? textDisplayDark : textDisplayLight;
    final onSurfaceVariant = dark ? textSecondaryDark : textSecondaryLight;
    return ColorScheme.fromSeed(
      seedColor: dark ? textDisplayDark : textDisplayLight,
      brightness: brightness,
    ).copyWith(
      primary: onSurface,
      onPrimary: surface,
      primaryContainer: containerHigh,
      onPrimaryContainer: dark ? textPrimaryDark : textPrimaryLight,
      secondary: onSurfaceVariant,
      onSecondary: surface,
      secondaryContainer: containerHigh,
      onSecondaryContainer: dark ? textPrimaryDark : textPrimaryLight,
      tertiary: accent,
      onTertiary: surface,
      tertiaryContainer: containerHigh,
      onTertiaryContainer: accent,
      error: accent,
      onError: surface,
      errorContainer: dark ? const Color(0xFF2A0E0F) : const Color(0xFFFBE9E9),
      onErrorContainer: accent,
      surface: surface,
      onSurface: onSurface,
      onSurfaceVariant: onSurfaceVariant,
      surfaceDim: dark ? black : const Color(0xFFE0E0E0),
      surfaceBright: dark ? surfaceRaisedDark : surfaceLight,
      surfaceContainerLowest: dark ? black : surfaceLight,
      surfaceContainerLow: containerLow,
      surfaceContainer: container,
      surfaceContainerHigh: containerHigh,
      surfaceContainerHighest: containerHigh,
      outline: outline,
      outlineVariant: outlineVariant,
      shadow: black,
      scrim: black,
      inverseSurface: dark ? textPrimaryDark : textPrimaryLight,
      onInverseSurface: surface,
      inversePrimary: surface,
      surfaceTint: Colors.transparent,
    );
  }

  
  static TextStyle mono(TextStyle? base, {double? fontSize, Color? color}) {
    
    
    final style = base ?? const TextStyle(fontSize: 12, inherit: false);
    return style.copyWith(
      fontFamily: monoFont,
      fontFamilyFallback: fontFallback,
      fontSize: fontSize,
      color: color,
      letterSpacing: 0.08,
      height: 1.2,
      fontVariations: const [],
    );
  }

  
  static TextStyle dot(
    TextStyle? base, {
    double fontSize = displayMd,
    Color? color,
  }) {
    final style = base ?? const TextStyle(inherit: false);
    return style.copyWith(
      fontFamily: dotFont,
      fontFamilyFallback: fontFallback,
      fontSize: fontSize,
      color: color,
      letterSpacing: -0.02,
      
      
      height: 0.85,
      fontWeight: FontWeight.w900,
      fontVariations: const [
        FontVariation('ROND', 100),
        FontVariation('wght', 900),
      ],
    );
  }

  static ThemeData apply(ThemeData base) {
    final scheme = base.colorScheme;
    final dark = isDark(scheme.brightness);
    final textTheme = _textTheme(base.textTheme, scheme);
    final pill = const StadiumBorder();
    
    
    
    final technical = ContinuousSurfaceBorder(
      borderRadius: BorderRadius.circular(controlRadius),
    );
    final card = ContinuousSurfaceBorder(
      borderRadius: BorderRadius.circular(cardRadius),
      side: BorderSide(color: scheme.outlineVariant),
    );
    return base.copyWith(
      textTheme: textTheme,
      primaryTextTheme: _textTheme(base.primaryTextTheme, scheme),
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,
      splashFactory: NoSplash.splashFactory,
      highlightColor: scheme.onSurface.withValues(alpha: 0.06),
      hoverColor: scheme.onSurface.withValues(alpha: 0.05),
      focusColor: scheme.onSurface.withValues(alpha: 0.08),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      iconTheme: IconThemeData(color: scheme.onSurfaceVariant, size: 20),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: card,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: ContinuousSurfaceBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: BorderSide(color: scheme.outline),
        ),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: ContinuousSurfaceBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          side: BorderSide(color: scheme.outline),
        ),
        textStyle: textTheme.bodySmall,
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainerHigh),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(0),
          shape: WidgetStatePropertyAll(
            ContinuousSurfaceBorder(
              borderRadius: BorderRadius.circular(controlRadius),
              side: BorderSide(color: scheme.outline),
            ),
          ),
        ),
        inputDecorationTheme: _inputDecoration(scheme, textTheme),
        textStyle: textTheme.bodySmall,
      ),
      inputDecorationTheme: _inputDecoration(scheme, textTheme),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.onSurface,
          foregroundColor: scheme.surface,
          disabledBackgroundColor: scheme.surfaceContainerHigh,
          disabledForegroundColor: scheme.outline,
          elevation: 0,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: pill,
          textStyle: _locked(mono(textTheme.labelLarge, fontSize: 13))!,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outline),
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: pill,
          textStyle: _locked(mono(textTheme.labelLarge, fontSize: 13))!,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.onSurface,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: technical,
          textStyle: _locked(mono(textTheme.labelLarge, fontSize: 13))!,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.onSurface
                : Colors.transparent,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.surface
                : scheme.onSurfaceVariant,
          ),
          side: WidgetStatePropertyAll(BorderSide(color: scheme.outline)),
          elevation: const WidgetStatePropertyAll(0),
          shape: WidgetStatePropertyAll(technical),
          textStyle: WidgetStatePropertyAll(
            mono(textTheme.labelMedium, fontSize: 12),
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.surface
              : (dark ? textSecondaryDark : textDisabledLight),
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.onSurface
              : Colors.transparent,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.onSurface
              : scheme.outline,
        ),
        trackOutlineWidth: const WidgetStatePropertyAll(1),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.onSurface,
        inactiveTrackColor: scheme.outlineVariant,
        thumbColor: scheme.onSurface,
        overlayColor: Colors.transparent,
        trackHeight: 2,
        activeTickMarkColor: Colors.transparent,
        inactiveTickMarkColor: Colors.transparent,
        valueIndicatorColor: scheme.surfaceContainerHigh,
        valueIndicatorTextStyle: mono(
          textTheme.labelMedium,
          color: scheme.onSurface,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.transparent,
        selectedColor: scheme.onSurface,
        disabledColor: Colors.transparent,
        labelStyle: _locked(
          mono(textTheme.labelMedium, color: scheme.onSurface),
        ),
        secondaryLabelStyle: _locked(
          mono(textTheme.labelMedium, color: scheme.surface),
        ),
        side: BorderSide(color: scheme.outline),
        shape: pill,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(technicalRadius),
          border: Border.all(color: scheme.outline),
        ),
        textStyle: mono(
          textTheme.labelSmall,
          fontSize: 11,
          color: scheme.onSurface,
        ),
        waitDuration: const Duration(milliseconds: 500),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.onSurface,
        linearTrackColor: scheme.outlineVariant,
        circularTrackColor: scheme.outlineVariant,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        selectedColor: scheme.onSurface,
      ),
    );
  }

  static InputDecorationTheme _inputDecoration(
    ColorScheme scheme,
    TextTheme textTheme,
  ) => InputDecorationTheme(
    filled: false,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 12),
    labelStyle: _locked(
      mono(textTheme.labelMedium, color: scheme.onSurfaceVariant),
    ),
    hintStyle: mono(textTheme.bodySmall, color: scheme.outline),
    helperStyle: mono(textTheme.labelSmall, color: scheme.onSurfaceVariant),
    errorStyle: mono(textTheme.labelSmall, color: accent),
    border: UnderlineInputBorder(
      borderSide: BorderSide(color: scheme.outlineVariant),
    ),
    enabledBorder: UnderlineInputBorder(
      borderSide: BorderSide(color: scheme.outlineVariant),
    ),
    focusedBorder: UnderlineInputBorder(
      borderSide: BorderSide(color: scheme.onSurface),
    ),
    errorBorder: UnderlineInputBorder(borderSide: BorderSide(color: accent)),
    focusedErrorBorder: UnderlineInputBorder(
      borderSide: BorderSide(color: accent),
    ),
  );

  
  
  
  static TextStyle? _locked(TextStyle? style) {
    if (style == null) return null;
    return TextStyle(
      inherit: false,
      color: style.color,
      backgroundColor: style.backgroundColor,
      fontSize: style.fontSize,
      fontWeight: style.fontWeight,
      fontStyle: style.fontStyle,
      letterSpacing: style.letterSpacing,
      wordSpacing: style.wordSpacing,
      textBaseline: style.textBaseline,
      height: style.height,
      leadingDistribution: style.leadingDistribution,
      decoration: style.decoration,
      decorationColor: style.decorationColor,
      decorationStyle: style.decorationStyle,
      decorationThickness: style.decorationThickness,
      fontFamily: style.fontFamily,
      fontFamilyFallback: style.fontFamilyFallback,
      fontFeatures: style.fontFeatures,
      fontVariations: style.fontVariations,
    );
  }

  static TextTheme _textTheme(TextTheme base, ColorScheme scheme) {
    TextStyle? display(TextStyle? style) => style?.copyWith(
      fontFamily: displayFont,
      fontFamilyFallback: fontFallback,
      letterSpacing: -0.02,
      fontVariations: const [],
    );
    TextStyle? body(TextStyle? style) => style?.copyWith(
      fontFamily: displayFont,
      fontFamilyFallback: fontFallback,
      letterSpacing: 0,
      fontVariations: const [],
    );
    TextStyle? label(TextStyle? style) =>
        mono(style, color: scheme.onSurfaceVariant);
    return TextTheme(
      displayLarge: display(base.displayLarge),
      displayMedium: display(base.displayMedium),
      displaySmall: display(base.displaySmall),
      headlineLarge: display(base.headlineLarge),
      headlineMedium: display(base.headlineMedium),
      headlineSmall: display(base.headlineSmall),
      titleLarge: body(base.titleLarge),
      titleMedium: body(base.titleMedium),
      titleSmall: body(base.titleSmall),
      bodyLarge: body(base.bodyLarge),
      bodyMedium: body(base.bodyMedium),
      bodySmall: label(base.bodySmall),
      labelLarge: label(base.labelLarge),
      labelMedium: label(base.labelMedium),
      labelSmall: label(base.labelSmall),
    );
  }
}
