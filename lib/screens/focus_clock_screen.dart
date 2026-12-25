import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../services/time_service.dart';
import '../state/world_time_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/rolling_seconds.dart';
import '../widgets/solar_icons.dart';

/// Shared minimal pill switcher for Focus Clock | City List | World Map.
class WorldViewSwitcher extends StatelessWidget {
  const WorldViewSwitcher({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final WorldViewMode mode;
  final ValueChanged<WorldViewMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteOf(context);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: palette.surfaceButton,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: palette.shadowColor,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _btn(Icons.schedule_rounded, WorldViewMode.focus, palette),
            _btn(Icons.view_agenda_outlined, WorldViewMode.list, palette),
            _btn(Icons.map_outlined, WorldViewMode.map, palette),
          ],
        ),
      ),
    );
  }

  Widget _btn(IconData icon, WorldViewMode target, AppPalette palette) {
    final active = mode == target;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onChanged(target);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 34,
        height: 30,
        decoration: BoxDecoration(
          color: active ? palette.activeSurface : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(
          icon,
          size: 16,
          color: active ? palette.onActive : palette.textSecondary,
        ),
      ),
    );
  }
}

/// Center screen: Focus Clock & Daylight Detail with language & view switchers.
class FocusClockScreen extends StatelessWidget {
  const FocusClockScreen({
    super.key,
    required this.controller,
  });

  final WorldTimeController controller;

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteOf(context);
    final s = controller.strings;
    final city = controller.selectedCity;
    final utcNow = controller.utcNow;
    final local = TimeService.nowInCity(city, utcNow);
    final use24Hour = controller.use24Hour;

    final hourText = TimeService.formatHourPart(local, use24Hour: use24Hour);
    final minText = TimeService.formatMinutePart(local);
    final dateText = s.formatDateStacked(local);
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
          final clockSize = math.min(w * 0.34, h * 0.19).clamp(64.0, 148.0);
          final locationSize =
              math.min(w * 0.106, h * 0.068).clamp(24.0, 46.0);
          final compactHeight = h < 660;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: compactHeight ? 8 : 14),
                // Top bar: radial logo (light/dark toggle), Focus/List/Map pill, 12h/24h toggle
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RadialDialLogo(
                      size: 44,
                      backgroundColor: palette.activeSurface,
                      markColor: palette.onActive,
                      tooltip: s.darkModeTooltip,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        controller.toggleThemeMode();
                      },
                    ),
                    WorldViewSwitcher(
                      mode: WorldViewMode.focus,
                      onChanged: controller.setWorldViewMode,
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

                // Hero stacked clock row (always LTR for crisp clock numerals)
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                                  fontFamily: 'Inter',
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
                                  fontFamily: 'Inter',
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
                      Flexible(
                        flex: 4,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: clockSize * 0.14),
                            Directionality(
                              textDirection: s.textDirection,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Flexible(
                                    child: Text(
                                      dateText,
                                      style: TextStyle(
                                        fontSize: (w * 0.064).clamp(20.0, 27.0),
                                        height: s.isFa ? 1.25 : 1.12,
                                        fontWeight: FontWeight.w400,
                                        letterSpacing: s.isFa ? 0 : -0.6,
                                        color: palette.textPrimary,
                                      ),
                                    ),
                                  ),
                                  if (!use24Hour) ...[
                                    const SizedBox(width: 6),
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 3),
                                      child: Text(
                                        local.hour < 12 ? s.am : s.pm,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: palette.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            SizedBox(height: clockSize * 0.14),
                            Center(
                              child: RollingSeconds(
                                second: local.second,
                                fontSize: (w * 0.104).clamp(30.0, 46.0),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Location multiline hero title + Daylight metadata
                Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 124),
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          controller.setWorldViewMode(WorldViewMode.list);
                        },
                        child: Text(
                          city.localizedDisplayLines(controller.language).join('\n'),
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: locationSize,
                            height: s.isFa ? 1.18 : 1.04,
                            fontWeight: FontWeight.w500,
                            letterSpacing: s.isFa ? 0 : -1.3,
                            color: palette.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    Positioned.directional(
                      textDirection: s.textDirection,
                      top: 8,
                      end: 0,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${s.sunLabel} ',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: palette.textSecondary,
                                ),
                              ),
                              SunDotIcon(color: palette.sunColor, size: 13),
                              const SizedBox(width: 4),
                              Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  solar.formatDuration(),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: palette.textPrimary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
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
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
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
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: active ? palette.activeSurface : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: active ? palette.onActive : palette.textSecondary,
          ),
        ),
      ),
    );
  }
}
