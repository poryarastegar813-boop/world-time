import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../data/cities_catalog.dart';
import '../models/city.dart';
import '../theme/app_theme.dart';

/// Monochrome-to-color grayscale matrix for inactive vs active thumbnails.
const List<double> _grayscaleMatrix = <double>[
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0, 0, 0, 1, 0,
];

const List<double> _identityMatrix = <double>[
  1, 0, 0, 0, 0,
  0, 1, 0, 0, 0,
  0, 0, 1, 0, 0,
  0, 0, 0, 1, 0,
];

/// Top header strip of rounded-square city landmark thumbnails + circular "+" add button.
/// The selected city highlights in warm full color (matching the Map View design).
class CityThumbnailStrip extends StatelessWidget {
  const CityThumbnailStrip({
    super.key,
    required this.cities,
    required this.selectedCity,
    required this.onSelectCity,
    required this.onAddTap,
    this.highlightActiveColor = false,
  });

  final List<City> cities;
  final City selectedCity;
  final ValueChanged<City> onSelectCity;
  final VoidCallback onAddTap;
  final bool highlightActiveColor;

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteOf(context);
    final visible = cities.take(5).toList();

    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: List.generate(visible.length, (index) {
                final city = visible[index];
                final isSelected = city.id == selectedCity.id;
                final asset = CitiesCatalog.thumbnailFor(city, index);
                final showColor = highlightActiveColor && isSelected;

                return Padding(
                  padding: EdgeInsets.only(right: index == visible.length - 1 ? 0 : 1),
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onSelectCity(city);
                    },
                    child: Tooltip(
                      message: city.name,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(11),
                          border: isSelected
                              ? Border.all(
                                  color: palette.textPrimary.withValues(alpha: 0.7),
                                  width: 1.5,
                                )
                              : null,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: ColorFiltered(
                            colorFilter: ColorFilter.matrix(
                              showColor ? _identityMatrix : _grayscaleMatrix,
                            ),
                            child: Image.asset(
                              asset,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                color: palette.mapLand,
                                alignment: Alignment.center,
                                child: Text(
                                  city.name.substring(0, 1),
                                  style: TextStyle(
                                    color: palette.onActive,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Semantics(
          button: true,
          label: 'Add city',
          child: GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              onAddTap();
            },
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: palette.surfaceButton,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: palette.shadowColor,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                Icons.add_rounded,
                size: 20,
                color: palette.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
