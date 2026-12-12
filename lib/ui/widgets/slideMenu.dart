import 'package:flutter/material.dart';
import '../../core/appState.dart';
import '../../core/appUiStyle.dart';
import '../animations/mediaMotionTokens.dart';
import 'smoothRoundedClip.dart';

class SlideMenu extends StatelessWidget {
  final Animation<double> animation;
  final String menuSide;
  final VoidCallback onSettingsTap;
  final VoidCallback onExitTap;

  const SlideMenu({
    super.key,
    required this.animation,
    required this.menuSide,
    required this.onSettingsTap,
    required this.onExitTap,
  });

  @override
  Widget build(BuildContext context) {
    final offsetBegin = MediaQuery.disableAnimationsOf(context)
        ? Offset.zero
        : menuSide == "left"
        ? const Offset(0.10, 0)
        : const Offset(-0.10, 0);
    final reveal = animation.drive(
      CurveTween(
        
        
        curve: AppState.isNothingStyle
            ? NothingMotion.curve
            : MediaMotionTokens.compactSurfaceCurve,
      ),
    );

    if (AppState.isNothingStyle) {
      final scheme = AppState.currentScheme;
      return FadeTransition(
        
        
        opacity: reveal,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: offsetBegin,
            end: Offset.zero,
          ).animate(reveal),
          
          
          
          child: Container(
            margin: const EdgeInsets.all(8),
            clipBehavior: Clip.antiAlias,
            
            
            decoration: ShapeDecoration(
              color: scheme.surfaceContainerHigh,
              shape: SmoothSurfaceCorners.shape(
                BorderRadius.circular(NothingTokens.controlRadius + 2),
                side: BorderSide(color: scheme.outline),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _nothingItem('01', '偏好设置中心', onSettingsTap, scheme),
                Container(height: 1, color: scheme.outlineVariant),
                _nothingItem('02', '完全退出组件', onExitTap, scheme, danger: true),
                Container(height: 1, color: scheme.outlineVariant),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Row(
                    children: [
                      Text(
                        'NOTHING',
                        style: NothingTokens.mono(
                          const TextStyle(),
                          fontSize: 8,
                          color: scheme.onSurfaceVariant,
                        ).copyWith(letterSpacing: 0.16),
                      ),
                      const Spacer(),
                      Text(
                        '02',
                        style: NothingTokens.mono(
                          const TextStyle(),
                          fontSize: 8,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return FadeTransition(
      opacity: reveal.drive(
        CurveTween(curve: MediaMotionTokens.surfaceOpacityCurve),
      ),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: offsetBegin,
          end: Offset.zero,
        ).animate(reveal),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          child: IntrinsicWidth(
            child: SmoothRoundedClip(
              borderRadius: SmoothSurfaceCorners.menu,
              side: BorderSide(
                width: RoundedRasterScale.hairline(context),
                color: AppState.currentScheme.outlineVariant.withValues(
                  alpha: 0.5,
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(SmoothSurfaceCorners.menuInset),
                color: AppState.currentScheme.surfaceContainerHigh,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMenuItem(
                      Icons.settings_rounded,
                      "偏好设置中心",
                      onSettingsTap,
                    ),
                    const SizedBox(height: 2),
                    _buildMenuItem(
                      Icons.power_settings_new_rounded,
                      "完全退出组件",
                      onExitTap,
                      isError: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _nothingItem(
    String index,
    String label,
    VoidCallback onClick,
    ColorScheme scheme, {
    bool danger = false,
  }) {
    
    
    final color = scheme.onSurface;
    return InkWell(
      onTap: onClick,
      child: SizedBox(
        height: 44,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Container(
                padding: danger
                    ? const EdgeInsets.symmetric(horizontal: 3, vertical: 1)
                    : null,
                color: danger ? scheme.onSurface : null,
                child: Text(
                  index,
                  style: NothingTokens.mono(
                    const TextStyle(),
                    fontSize: NothingTokens.labelSize,
                    color: danger ? scheme.surface : scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontFamily: NothingTokens.displayFont,
                    fontFamilyFallback: NothingTokens.fontFallback,
                    fontSize: NothingTokens.captionSize,
                    letterSpacing: 0.2,
                    fontWeight: FontWeight.w500,
                    color: color,
                  ),
                ),
              ),
              Text(
                '>',
                style: NothingTokens.mono(
                  const TextStyle(),
                  fontSize: NothingTokens.labelSize,
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    IconData icon,
    String label,
    VoidCallback onClick, {
    bool isError = false,
  }) {
    final color = isError
        ? AppState.currentScheme.error
        : AppState.currentScheme.onSurface;
    return InkWell(
      onTap: onClick,
      customBorder: SmoothSurfaceCorners.shape(SmoothSurfaceCorners.menuItem),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
