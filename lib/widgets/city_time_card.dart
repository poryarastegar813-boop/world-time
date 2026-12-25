import 'package:material_ui/material_ui.dart';
import '../l10n/app_strings.dart';
import '../models/city.dart';
import '../services/solar_calculator.dart';
import '../services/time_service.dart';
import '../theme/app_theme.dart';
import 'solar_icons.dart';

/// Rounded city time card used in the World Time List and Map floating overlay.
class CityTimeCard extends StatelessWidget {
  const CityTimeCard({
    super.key,
    required this.city,
    required this.utcNow,
    required this.use24Hour,
    required this.isSelected,
    this.language = AppLanguage.en,
    this.onTap,
    this.onDoubleTap,
    this.elevated = false,
    this.compact = false,
    this.showCountry = false,
  });

  final City city;
  final DateTime utcNow;
  final bool use24Hour;
  final bool isSelected;
  final AppLanguage language;
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;
  final bool elevated;
  final bool compact;
  final bool showCountry;

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteOf(context);
    final s = AppStrings(language);
    final local = TimeService.nowInCity(city, utcNow);
    final offset = TimeService.offsetOf(city, utcNow);
    final utcLabel = TimeService.formatUtcOffset(offset);
    final timeLabel = TimeService.formatClockTime(local, use24Hour: use24Hour);
    final isDay = SolarCalculator.isSunlit(utcNow, city.latitude, city.longitude);

    final bgColor = isSelected ? palette.activeSurface : palette.surfaceCard;
    final primaryText = isSelected ? palette.onActive : palette.textPrimary;
    final secondaryText =
        isSelected ? palette.onActiveMuted : palette.textSecondary;

    final cityTitle = city.localizedName(language);
    final subtitle = showCountry
        ? '$utcLabel · ${city.localizedCountry(language)}'
        : utcLabel;

    return GestureDetector(
      onTap: onTap,
      onDoubleTap: onDoubleTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 18 : 20,
          vertical: compact ? 14 : 18,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(22),
          border: isSelected
              ? null
              : Border.all(
                  color: palette.surfaceCardBorder,
                  width: 1.2,
                ),
          boxShadow: elevated
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.22),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: secondaryText,
                          letterSpacing: 0.1,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        cityTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: primaryText,
                          letterSpacing: s.isFa ? 0 : -0.2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 18, top: 4),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          timeLabel,
                          style: TextStyle(
                            fontSize: compact ? 34 : 38,
                            fontWeight: FontWeight.w400,
                            letterSpacing: -1.4,
                            height: 1.0,
                            color: primaryText,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (!use24Hour) ...[
                          const SizedBox(width: 4),
                          Text(
                            local.hour < 12 ? s.am : s.pm,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: secondaryText,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Positioned.directional(
              textDirection: s.textDirection,
              top: -2,
              end: -4,
              child: isDay
                  ? SunDotIcon(color: palette.sunColor, size: 15)
                  : CrescentMoonIcon(color: palette.moonColor, size: 15),
            ),
          ],
        ),
      ),
    );
  }
}
