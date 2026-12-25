import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../state/world_time_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/city_thumbnail_strip.dart';
import '../widgets/city_time_card.dart';

/// Left screen: World Time tracked city list.
class WorldListScreen extends StatelessWidget {
  const WorldListScreen({
    super.key,
    required this.controller,
  });

  final WorldTimeController controller;

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteOf(context);
    final cities = controller.savedCities;
    final selected = controller.selectedCity;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 14),
            CityThumbnailStrip(
              cities: cities,
              selectedCity: selected,
              highlightActiveColor: false,
              onSelectCity: (city) => controller.selectCity(city),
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
                _WorldModeToggle(
                  mode: WorldViewMode.list,
                  palette: palette,
                  onChanged: controller.setWorldViewMode,
                ),
              ],
            ),
            const SizedBox(height: 18),
            Expanded(
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context)
                    .copyWith(scrollbars: false),
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 110),
                itemCount: cities.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final city = cities[index];
                  final isSelected = city.id == selected.id;
                  return Dismissible(
                    key: ValueKey(city.id),
                    direction: cities.length > 1
                        ? DismissDirection.endToStart
                        : DismissDirection.none,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 22),
                      decoration: BoxDecoration(
                        color: palette.meridianAccent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Icon(
                        Icons.delete_outline_rounded,
                        color: palette.meridianAccent,
                      ),
                    ),
                    onDismissed: (_) {
                      HapticFeedback.mediumImpact();
                      controller.removeCity(city);
                    },
                    child: CityTimeCard(
                      city: city,
                      utcNow: controller.utcNow,
                      use24Hour: controller.use24Hour,
                      isSelected: isSelected,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        // Tapping the already-selected card opens Focus Clock.
                        controller.selectCity(city, openClock: isSelected);
                      },
                      onDoubleTap: () {
                        HapticFeedback.selectionClick();
                        controller.selectCity(city, openClock: true);
                      },
                    ),
                  );
                },
              ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WorldModeToggle extends StatelessWidget {
  const _WorldModeToggle({
    required this.mode,
    required this.palette,
    required this.onChanged,
  });

  final WorldViewMode mode;
  final AppPalette palette;
  final ValueChanged<WorldViewMode> onChanged;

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
          _btn(
            Icons.view_agenda_outlined,
            tooltip: 'List view',
            active: mode == WorldViewMode.list,
            onTap: () {
              HapticFeedback.selectionClick();
              onChanged(WorldViewMode.list);
            },
          ),
          _btn(
            Icons.map_outlined,
            tooltip: 'Map view',
            active: mode == WorldViewMode.map,
            onTap: () {
              HapticFeedback.selectionClick();
              onChanged(WorldViewMode.map);
            },
          ),
        ],
      ),
    );
  }

  Widget _btn(
    IconData icon, {
    required String tooltip,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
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
      ),
    );
  }
}
