import 'package:material_ui/material_ui.dart';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import '../services/time_service.dart';
import '../state/world_time_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/rolling_seconds.dart';
import '../widgets/solar_icons.dart';

/// Center screen: Focus Clock & Daylight Detail.
class FocusClockScreen extends StatelessWidget {
  const FocusClockScreen({
    super.key,
    required this.controller,
  });

  final WorldTimeController controller;

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteOf(context);
    final city = controller.selectedCity;
    final utcNow = controller.utcNow;
    final local = TimeService.nowInCity(city, utcNow);
    final use24Hour = controller.use24Hour;

    final hourText = TimeService.formatHourPart(local, use24Hour: use24Hour);
    final minText = TimeService.formatMinutePart(local);
    final dateText = TimeService.formatDayMonth(local);
    final (sunrise, sunset, solar) = TimeService.solarSummaryForCity(
      city,
      utcNow,
      use24Hour: use24Hour,
    );

    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          // Responsive giant typography scaled gracefully for both width and height.
          final clockSize = math.min(w * 0.34, h * 0.19).clamp(64.0, 148.0);
          final locationSize =
              math.min(w * 0.112, h * 0.068).clamp(24.0, 48.0);
          final compactHeight = h < 660;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: compactHeight ? 8 : 14),
                // Top bar: radial logo (toggles light/dark) + 12h/24h segmented pill
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RadialDialLogo(
                      size: 46,
                      backgroundColor: palette.activeSurface,
                      markColor: palette.onActive,
                      tooltip: controller.isDarkMode
                          ? 'Switch to light mode'
                          : 'Switch to dark mode',
                      onTap: () {
                        HapticFeedback.lightImpact();
                        controller.toggleThemeMode();
                      },
                    ),
                    _TimeFormatToggle(
                      use24Hour: use24Hour,
                      palette: palette,
                      onChanged: (v) {
                        HapticFeedback.selectionClick();
                        controller.toggleTimeFormat(v);
                      },
                    ),
                  ],
                ),
                SizedBox(height: compactHeight ? 16 : 30),

                // Hero stacked clock row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Massive stacked HH / MM
                    Flexible(
                      flex: 6,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.topLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              hourText,
                              style: TextStyle(
                                fontSize: clockSize,
                                height: 0.88,
                                fontWeight: FontWeight.w500,
                                letterSpacing: -5.5,
                                color: palette.textPrimary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            Text(
                              minText,
                              style: TextStyle(
                                fontSize: clockSize,
                                height: 0.90,
                                fontWeight: FontWeight.w500,
                                letterSpacing: -5.5,
                                color: palette.textPrimary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    // Right meta column: Date aligned with HH, RollingSeconds aligned with MM
                    Flexible(
                      flex: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: clockSize * 0.14),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Flexible(
                                child: Text(
                                  dateText,
                                  style: TextStyle(
                                    fontSize: (w * 0.068).clamp(21.0, 29.0),
                                    height: 1.12,
                                    fontWeight: FontWeight.w400,
                                    letterSpacing: -0.6,
                                    color: palette.textPrimary,
                                  ),
                                ),
                              ),
                              if (!use24Hour) ...[
                                const SizedBox(width: 6),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 3),
                                  child: Text(
                                    TimeService.formatAmPm(local),
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: palette.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          SizedBox(height: clockSize * 0.14),
                          Center(
                            child: RollingSeconds(
                              second: local.second,
                              fontSize: (w * 0.108).clamp(32.0, 48.0),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const Spacer(),

                // Location multiline hero title + Daylight metadata
                Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 112),
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          controller.setWorldViewMode(WorldViewMode.list);
                        },
                        child: Text(
                          city.displayLines.join('\n'),
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: locationSize,
                            height: 1.04,
                            fontWeight: FontWeight.w400,
                            letterSpacing: -1.3,
                            color: palette.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 0,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Sun ',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: palette.textSecondary,
                                ),
                              ),
                              SunDotIcon(color: palette.sunColor, size: 13),
                              Text(
                                ' : ${solar.formatDuration()}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: palette.textPrimary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '$sunrise - $sunset',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: palette.textSecondary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: compactHeight ? 88 : 104),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TimeFormatToggle extends StatelessWidget {
  const _TimeFormatToggle({
    required this.use24Hour,
    required this.palette,
    required this.onChanged,
  });

  final bool use24Hour;
  final AppPalette palette;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: palette.surfaceButton,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: palette.shadowColor,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _option('12h', active: !use24Hour, onTap: () => onChanged(false)),
          _option('24h', active: use24Hour, onTap: () => onChanged(true)),
        ],
      ),
    );
  }

  Widget _option(
    String label, {
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? palette.activeSurface : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: active ? palette.onActive : palette.textSecondary,
          ),
        ),
      ),
    );
  }
}
