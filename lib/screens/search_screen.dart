import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../data/cities_catalog.dart';
import '../models/city.dart';
import '../services/solar_calculator.dart';
import '../services/time_service.dart';
import '../state/world_time_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/solar_icons.dart';

/// Monochrome search & add-city screen supporting search by city, region, country, or UTC offset.
class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.controller,
  });

  final WorldTimeController controller;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _queryController = TextEditingController();
  String _query = '';
  String _continent = 'All';

  static const _continents = [
    'All',
    'Americas',
    'Europe',
    'Asia',
    'Africa',
    'Oceania',
  ];

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  List<City> _filteredCities() {
    final q = _query.trim().toLowerCase();
    final utcNow = widget.controller.utcNow;
    return CitiesCatalog.all.where((city) {
      if (_continent != 'All' && city.continent != _continent) {
        return false;
      }
      if (q.isEmpty) return true;
      final utc = TimeService.formatUtcOffset(
        TimeService.offsetOf(city, utcNow),
        spaceForZero: false,
      ).toLowerCase();
      return city.name.toLowerCase().contains(q) ||
          city.region.toLowerCase().contains(q) ||
          city.country.toLowerCase().contains(q) ||
          utc.contains(q.replaceAll(' ', ''));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteOf(context);
    final results = _filteredCities();
    final utcNow = widget.controller.utcNow;
    final refLocal = TimeService.nowInCity(widget.controller.selectedCity, utcNow);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 18),
            Text(
              'Explore Cities',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w400,
                letterSpacing: -0.8,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            // Minimal monochrome search field
            Container(
              decoration: BoxDecoration(
                color: palette.surfaceButton,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: palette.shadowColor,
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _queryController,
                onChanged: (v) => setState(() => _query = v),
                style: TextStyle(
                  color: palette.textPrimary,
                  fontSize: 15,
                ),
                decoration: InputDecoration(
                  hintText: 'City, country, or UTC offset...',
                  hintStyle: TextStyle(color: palette.textTertiary),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: palette.textSecondary,
                    size: 20,
                  ),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.close_rounded,
                            color: palette.textSecondary,
                            size: 18,
                          ),
                          onPressed: () {
                            _queryController.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            // Continent chips
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: _continents.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final c = _continents[i];
                  final active = c == _continent;
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _continent = c);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? palette.activeSurface
                            : palette.surfaceCard,
                        borderRadius: BorderRadius.circular(18),
                        border: active
                            ? null
                            : Border.all(
                                color: palette.surfaceCardBorder,
                                width: 1.0,
                              ),
                      ),
                      child: Text(
                        c,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: active
                              ? palette.onActive
                              : palette.textSecondary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: results.isEmpty
                  ? Center(
                      child: Text(
                        'No matching cities found',
                        style: TextStyle(
                          color: palette.textSecondary,
                          fontSize: 15,
                        ),
                      ),
                    )
                  : ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white,
                          Colors.white,
                          Colors.transparent,
                        ],
                        stops: [0.0, 0.84, 1.0],
                      ).createShader(bounds),
                      blendMode: BlendMode.dstIn,
                      child: ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 132),
                      itemCount: results.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final city = results[index];
                        final saved = widget.controller.isSaved(city);
                        final local = TimeService.nowInCity(city, utcNow);
                        final offset = TimeService.offsetOf(city, utcNow);
                        final utcText = TimeService.formatUtcOffset(offset);
                        final relDay = TimeService.formatRelativeDay(
                          local,
                          refLocal,
                        );
                        final timeText = TimeService.formatClockTime(
                          local,
                          use24Hour: widget.controller.use24Hour,
                        );
                        final isDay = SolarCalculator.isSunlit(
                          utcNow,
                          city.latitude,
                          city.longitude,
                        );

                        return GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            widget.controller.addCity(city, select: true);
                            widget.controller.setTab(AppTab.clock);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: palette.surfaceCard,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: palette.surfaceCardBorder,
                                width: 1.0,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        city.name,
                                        style: TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w500,
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${city.country} · $utcText · $relDay',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: palette.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  children: [
                                    isDay
                                        ? SunDotIcon(
                                            color: palette.sunColor,
                                            size: 13,
                                          )
                                        : CrescentMoonIcon(
                                            color: palette.moonColor,
                                            size: 13,
                                          ),
                                    const SizedBox(width: 6),
                                    Text(
                                      timeText,
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w400,
                                        letterSpacing: -0.6,
                                        color: palette.textPrimary,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    GestureDetector(
                                      onTap: () {
                                        HapticFeedback.lightImpact();
                                        widget.controller.toggleSaveCity(city);
                                      },
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 200),
                                        width: 34,
                                        height: 34,
                                        decoration: BoxDecoration(
                                          color: saved
                                              ? palette.activeSurface
                                              : palette.surfaceButton,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          saved
                                              ? Icons.check_rounded
                                              : Icons.add_rounded,
                                          size: 18,
                                          color: saved
                                              ? palette.onActive
                                              : palette.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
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
