import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../models/world_country.dart';
import '../state/world_time_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/city_thumbnail_strip.dart';
import '../widgets/city_time_card.dart';
import '../widgets/utc_ruler_scrubber.dart';
import '../widgets/world_map_view.dart';

/// Right screen: Interactive World Time Map View with floating black city card & UTC ruler scrubber.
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
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'World Time',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w400,
                        letterSpacing: -0.8,
                        color: palette.textPrimary,
                      ),
                    ),
                    _MapModeToggle(
                      palette: palette,
                      onSelectList: () =>
                          controller.setWorldViewMode(WorldViewMode.list),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Edge-to-edge interactive map canvas with floating selected city card
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: WorldMapView(
                    countries: countries,
                    selectedCity: mapCity,
                    savedCities: cities,
                    utcNow: controller.utcNow,
                    onCitySelected: (city) => controller.selectMapCity(city),
                  ),
                ),
                // Floating active city card anchored near the bottom of the map
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 22,
                  child: CityTimeCard(
                    city: mapCity,
                    utcNow: controller.utcNow,
                    use24Hour: controller.use24Hour,
                    isSelected: true,
                    elevated: true,
                    compact: true,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      controller.selectCity(mapCity, openClock: true);
                    },
                  ),
                ),
              ],
            ),
          ),

          // Bottom horizontal UTC scrubber ruler
          UtcRulerScrubber(
            selectedHour: controller.scrubbedUtcHour,
            onHourChanged: controller.scrubToUtcHour,
          ),
          // Reserve clean breathing room for the floating circular nav cluster
          const SizedBox(height: 82),
        ],
      ),
    );
  }
}

class _MapModeToggle extends StatelessWidget {
  const _MapModeToggle({
    required this.palette,
    required this.onSelectList,
  });

  final AppPalette palette;
  final VoidCallback onSelectList;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: palette.surfaceButton,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: palette.shadowColor,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Tooltip(
            message: 'List view',
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                onSelectList();
              },
              child: Container(
                width: 34,
                height: 30,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.view_agenda_outlined,
                  size: 16,
                  color: palette.textSecondary,
                ),
              ),
            ),
          ),
          Tooltip(
            message: 'Map view',
            child: Container(
              width: 34,
              height: 30,
              decoration: BoxDecoration(
                color: palette.activeSurface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.map_outlined,
                size: 16,
                color: palette.onActive,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
