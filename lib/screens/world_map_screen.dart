import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/world_country.dart';
import '../state/world_time_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/city_thumbnail_strip.dart';
import '../widgets/city_time_card.dart';
import '../widgets/utc_ruler_scrubber.dart';
import '../widgets/world_map_view.dart';
import 'focus_clock_screen.dart';

/// Interactive World Time Map View showing live times for all 176 countries.
class WorldMapScreen extends StatelessWidget {
  const WorldMapScreen({
    super.key,
    required this.controller,
    required this.countries,
  });

  final WorldTimeController controller;
  final List<WorldCountry> countries;

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteOf(context);
    final s = controller.strings;
    final cities = controller.savedCities;
    final mapCity = controller.mapCity;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 14),
                CityThumbnailStrip(
                  cities: cities,
                  selectedCity: mapCity,
                  highlightActiveColor: true,
                  onSelectCity: (city) => controller.selectMapCity(city),
                  onAddTap: () => controller.setTab(AppTab.search),
                ),
                const SizedBox(height: 22),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          s.worldTime,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w500,
                            letterSpacing: s.isFa ? 0 : -0.8,
                            color: palette.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    WorldViewSwitcher(
                      mode: WorldViewMode.map,
                      onChanged: controller.setWorldViewMode,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: WorldMapView(
                    countries: countries,
                    selectedCity: mapCity,
                    savedCities: cities,
                    utcNow: controller.utcNow,
                    use24Hour: controller.use24Hour,
                    language: controller.language,
                    onCitySelected: (city) => controller.selectMapCity(city),
                  ),
                ),
                Positioned(
                  left: 22,
                  right: 22,
                  bottom: 18,
                  child: CityTimeCard(
                    city: mapCity,
                    utcNow: controller.utcNow,
                    use24Hour: controller.use24Hour,
                    language: controller.language,
                    isSelected: true,
                    elevated: true,
                    compact: true,
                    showCountry: true,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      controller.selectCity(mapCity, openFocus: true);
                    },
                  ),
                ),
              ],
            ),
          ),

          UtcRulerScrubber(
            selectedHour: controller.scrubbedUtcHour,
            onHourChanged: controller.scrubToUtcHour,
          ),
          const SizedBox(height: 78),
        ],
      ),
    );
  }
}
