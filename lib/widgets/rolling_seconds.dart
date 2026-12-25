import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Vertical rolling seconds indicator showing previous (faded), current (bold),
/// and next (faded) seconds with a smooth vertical slide animation.
class RollingSeconds extends StatelessWidget {
  const RollingSeconds({
    super.key,
    required this.second,
    this.fontSize = 44,
  });

  final int second;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteOf(context);
    final prev = (second - 1 + 60) % 60;
    final next = (second + 1) % 60;

    return SizedBox(
      width: fontSize * 1.65,
      height: fontSize * 2.55,
      child: ShaderMask(
        shaderCallback: (bounds) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.white,
            Colors.white,
            Colors.transparent,
          ],
          stops: [0.0, 0.24, 0.76, 1.0],
        ).createShader(bounds),
        blendMode: BlendMode.dstIn,
        child: ClipRect(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 360),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              final slide = Tween<Offset>(
                begin: const Offset(0, 0.28),
                end: Offset.zero,
              ).animate(animation);
              return SlideTransition(
                position: slide,
                child: FadeTransition(opacity: animation, child: child),
              );
            },
            child: FittedBox(
              key: ValueKey<int>(second),
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                _digit(
                  prev.toString().padLeft(2, '0'),
                  color: palette.textTertiary.withValues(alpha: 0.45),
                  weight: FontWeight.w400,
                ),
                _digit(
                  second.toString().padLeft(2, '0'),
                  color: palette.textPrimary,
                  weight: FontWeight.w500,
                ),
                _digit(
                  next.toString().padLeft(2, '0'),
                  color: palette.textTertiary.withValues(alpha: 0.45),
                  weight: FontWeight.w400,
                ),
              ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _digit(
    String value, {
    required Color color,
    required FontWeight weight,
  }) {
    return Text(
      value,
      style: TextStyle(
        fontSize: fontSize,
        height: 0.90,
        fontWeight: weight,
        letterSpacing: -1.5,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
