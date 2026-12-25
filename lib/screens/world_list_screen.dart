import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../state/world_time_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/city_thumbnail_strip.dart';
import '../widgets/city_time_card.dart';
import 'focus_clock_screen.dart';

/// World Time tracked city list.
class WorldListScreen extends StatelessWidget {
  const WorldListScreen({
    super.key,
    required this.controller,
  });

  final WorldTimeController controller;

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteOf(context);
    final s = controller.strings;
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
                  mode: WorldViewMode.list,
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
                  padding: const EdgeInsets.only(bottom: 112),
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
                        alignment: AlignmentDirectional.centerEnd,
                        padding: const EdgeInsets.symmetric(horizontal: 22),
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
                        language: controller.language,
                        isSelected: isSelected,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          controller.selectCity(city, openFocus: isSelected);
                        },
                        onDoubleTap: () {
                          HapticFeedback.selectionClick();
                          controller.selectCity(city, openFocus: true);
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
