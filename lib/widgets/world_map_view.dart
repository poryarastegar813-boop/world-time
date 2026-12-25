import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../data/cities_catalog.dart';
import '../data/country_timezones.dart';
import '../l10n/app_strings.dart';
import '../models/city.dart';
import '../models/world_country.dart';
import '../services/solar_calculator.dart';
import '../services/time_service.dart';
import '../theme/app_theme.dart';

/// Interactive minimal monochrome vector world map powered by offline Natural Earth 110m polygons.
/// Supports tapping ANY of the 176 world countries (point-in-polygon hit testing), renders live
/// local clock badges across visible countries with collision avoidance, diagonal-hatches night zones
/// via a cached repeating ImageShader, and anchors the coral-red meridian line on the active country.
class WorldMapView extends StatefulWidget {
  const WorldMapView({
    super.key,
    required this.countries,
    required this.selectedCity,
    required this.savedCities,
    required this.utcNow,
    required this.use24Hour,
    required this.language,
    required this.onCitySelected,
  });

  final List<WorldCountry> countries;
  final City selectedCity;
  final List<City> savedCities;
  final DateTime utcNow;
  final bool use24Hour;
  final AppLanguage language;
  final ValueChanged<City> onCitySelected;

  @override
  State<WorldMapView> createState() => _WorldMapViewState();
}

class _WorldMapViewState extends State<WorldMapView>
    with SingleTickerProviderStateMixin {
  double _centerLon = 3.0;
  double _centerLat = 30.0;
  double _zoom = 1.95;

  late AnimationController _animController;
  Animation<double>? _lonAnim;
  Animation<double>? _latAnim;

  Offset? _dragStart;
  double _dragStartLon = 0;
  double _dragStartLat = 0;
  double _zoomStart = 1.95;

  final Map<WorldCountry, Offset> _centroidCache = {};
  ui.Image? _hatchTile;
  ui.ImageShader? _hatchShader;
  Color? _hatchTileColor;

  @override
  void initState() {
    super.initState();
    _centerLon = widget.selectedCity.longitude;
    _centerLat = widget.selectedCity.latitude.clamp(-35.0, 52.0);
    _buildCentroidCache();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    )..addListener(() {
        setState(() {
          if (_lonAnim != null && _lonAnim!.value.isFinite) {
            _centerLon = _lonAnim!.value;
          }
          if (_latAnim != null && _latAnim!.value.isFinite) {
            _centerLat = _latAnim!.value;
          }
        });
      });
  }

  void _buildCentroidCache() {
    _centroidCache.clear();
    for (final c in widget.countries) {
      if (c.polygons.isEmpty || c.polygons.first.isEmpty) continue;
      final ring = c.polygons.first.first;
      if (ring.isEmpty) continue;
      double sx = 0, sy = 0;
      for (final pt in ring) {
        sx += pt.dx;
        sy += pt.dy;
      }
      _centroidCache[c] = Offset(sx / ring.length, sy / ring.length);
    }
  }

  void _ensureHatchTile(Color color) {
    if (_hatchTileColor == color) return;
    _hatchTileColor = color;
    const size = 8.0;
    final recorder = ui.PictureRecorder();
    final c = Canvas(recorder);
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.25
      ..isAntiAlias = true;
    c.drawLine(const Offset(0, size), const Offset(size, 0), p);
    c.drawLine(const Offset(-size, size), const Offset(size, -size), p);
    c.drawLine(const Offset(0, size * 2), const Offset(size * 2, 0), p);
    final pic = recorder.endRecording();
    pic.toImage(size.toInt(), size.toInt()).then((img) {
      if (!mounted || _hatchTileColor != color) {
        img.dispose();
        return;
      }
      final shader = ui.ImageShader(
        img,
        TileMode.repeated,
        TileMode.repeated,
        Matrix4.identity().storage,
      );
      setState(() {
        _hatchTile?.dispose();
        _hatchTile = img;
        _hatchShader = shader;
      });
    });
  }

  @override
  void didUpdateWidget(covariant WorldMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.countries != widget.countries) {
      _buildCentroidCache();
    }
    if (oldWidget.selectedCity.id != widget.selectedCity.id) {
      _animateTo(
        widget.selectedCity.longitude,
        widget.selectedCity.latitude.clamp(-35.0, 52.0),
      );
    }
  }

  void _animateTo(double targetLon, double targetLat) {
    _animController.stop();
    var delta = targetLon - _centerLon;
    if (delta > 180) delta -= 360;
    if (delta < -180) delta += 360;

    _lonAnim = Tween<double>(
      begin: _centerLon,
      end: _centerLon + delta,
    ).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    _latAnim = Tween<double>(
      begin: _centerLat,
      end: targetLat,
    ).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    _animController.forward(from: 0);
  }

  @override
  void dispose() {
    _animController.dispose();
    _hatchShader?.dispose();
    _hatchTile?.dispose();
    super.dispose();
  }

  Offset _project(double lon, double lat, Size size) {
    final worldW = size.width * _zoom;
    final worldH = worldW * 0.56;
    var dLon = lon - _centerLon;
    while (dLon > 180) {
      dLon -= 360;
    }
    while (dLon < -180) {
      dLon += 360;
    }
    final x = size.width / 2 + (dLon / 360.0) * worldW;
    final y = size.height * 0.45 - ((lat - _centerLat) / 145.0) * worldH;
    return Offset(x, y);
  }

  (double lon, double lat) _unproject(Offset pt, Size size) {
    final worldW = size.width * _zoom;
    final worldH = worldW * 0.56;
    var lon = _centerLon + ((pt.dx - size.width / 2) / worldW) * 360.0;
    while (lon > 180) {
      lon -= 360;
    }
    while (lon < -180) {
      lon += 360;
    }
    final lat = _centerLat - ((pt.dy - size.height * 0.45) / worldH) * 145.0;
    return (lon, lat);
  }

  /// Standard ray-casting point-in-polygon check in geographic (lon, lat) space.
  bool _pointInRing(double lon, double lat, List<Offset> ring) {
    var inside = false;
    for (var i = 0, j = ring.length - 1; i < ring.length; j = i++) {
      final xi = ring[i].dx;
      final yi = ring[i].dy;
      final xj = ring[j].dx;
      final yj = ring[j].dy;
      final intersects = ((yi > lat) != (yj > lat)) &&
          (lon < (xj - xi) * (lat - yi) / ((yj - yi) == 0 ? 1e-9 : (yj - yi)) + xi);
      if (intersects) inside = !inside;
    }
    return inside;
  }

  void _handleTap(TapUpDetails details, Size size) {
    final tap = details.localPosition;

    // 1. Direct tap near a saved city dot takes priority for quick access.
    for (final city in widget.savedCities) {
      final p = _project(city.longitude, city.latitude, size);
      if ((p - tap).distance < 20.0) {
        HapticFeedback.selectionClick();
        widget.onCitySelected(city);
        return;
      }
    }

    // 2. Exact hit-test against ALL 176 world country polygons.
    final (lon, lat) = _unproject(tap, size);
    for (final country in widget.countries) {
      for (final poly in country.polygons) {
        for (final ring in poly) {
          if (_pointInRing(lon, lat, ring)) {
            final meta = CountryTimezones.forIso(country.isoA3);
            if (meta != null) {
              HapticFeedback.selectionClick();
              final catalogMatch = CitiesCatalog.all.cast<City?>().firstWhere(
                    (c) => c != null && c.countryIsoA3 == country.isoA3,
                    orElse: () => null,
                  );
              // Prefer City.fromCountryMeta so country capital/name displays accurately.
              widget.onCitySelected(
                catalogMatch != null &&
                        widget.savedCities.any((s) => s.id == catalogMatch.id)
                    ? catalogMatch
                    : City.fromCountryMeta(meta),
              );
              return;
            }
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteOf(context);
    final s = AppStrings(widget.language);
    _ensureHatchTile(palette.mapHatch);

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) => _handleTap(d, size),
          onScaleStart: (d) {
            _animController.stop();
            _dragStart = d.focalPoint;
            _dragStartLon = _centerLon;
            _dragStartLat = _centerLat;
            _zoomStart = _zoom;
          },
          onScaleUpdate: (d) {
            final worldW = size.width * _zoom;
            final worldH = worldW * 0.56;
            final delta = d.focalPoint - (_dragStart ?? d.focalPoint);
            setState(() {
              _zoom = (_zoomStart * d.scale).clamp(1.0, 5.5);
              var lon = _dragStartLon - (delta.dx / worldW) * 360.0;
              while (lon > 180) {
                lon -= 360;
              }
              while (lon < -180) {
                lon += 360;
              }
              _centerLon = lon;
              _centerLat = (_dragStartLat + (delta.dy / worldH) * 145.0)
                  .clamp(-50.0, 62.0);
            });
          },
          child: ClipRect(
            child: Stack(
              children: [
                RepaintBoundary(
                  child: CustomPaint(
                    size: size,
                    painter: _WorldMapPainter(
                      countries: widget.countries,
                      centroids: _centroidCache,
                      hatchShader: _hatchShader,
                      selectedCity: widget.selectedCity,
                      savedCities: widget.savedCities,
                      utcNow: widget.utcNow,
                      use24Hour: widget.use24Hour,
                      language: widget.language,
                      centerLon: _centerLon,
                      centerLat: _centerLat,
                      zoom: _zoom,
                      palette: palette,
                    ),
                  ),
                ),
                // Minimal hint pill at top-left
                Positioned(
                  top: 10,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: palette.surfaceButton.withValues(alpha: 0.90),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(color: palette.shadowColor, blurRadius: 8),
                      ],
                    ),
                    child: Text(
                      s.allCountriesHint,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: palette.textSecondary,
                      ),
                    ),
                  ),
                ),
                // Zoom controls (Zoom out to see whole globe / Reset)
                Positioned(
                  top: 10,
                  right: 12,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _mapMiniBtn(
                        icon: Icons.zoom_out_map_rounded,
                        palette: palette,
                        onTap: () {
                          HapticFeedback.lightImpact();
                          setState(() => _zoom = _zoom <= 1.25 ? 2.0 : 1.05);
                          if (_zoom <= 1.25) {
                            _animateTo(15, 22);
                          } else {
                            _animateTo(
                              widget.selectedCity.longitude,
                              widget.selectedCity.latitude.clamp(-35.0, 52.0),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _mapMiniBtn({
    required IconData icon,
    required AppPalette palette,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: palette.surfaceButton.withValues(alpha: 0.92),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: palette.shadowColor, blurRadius: 8),
          ],
        ),
        child: Icon(icon, size: 16, color: palette.textPrimary),
      ),
    );
  }
}

class _WorldMapPainter extends CustomPainter {
  _WorldMapPainter({
    required this.countries,
    required this.centroids,
    required this.hatchShader,
    required this.selectedCity,
    required this.savedCities,
    required this.utcNow,
    required this.use24Hour,
    required this.language,
    required this.centerLon,
    required this.centerLat,
    required this.zoom,
    required this.palette,
  });

  final List<WorldCountry> countries;
  final Map<WorldCountry, Offset> centroids;
  final ui.ImageShader? hatchShader;
  final City selectedCity;
  final List<City> savedCities;
  final DateTime utcNow;
  final bool use24Hour;
  final AppLanguage language;
  final double centerLon;
  final double centerLat;
  final double zoom;
  final AppPalette palette;

  Offset _project(double lon, double lat, Size size, double shiftWorldLon) {
    final worldW = size.width * zoom;
    final worldH = worldW * 0.56;
    final dLon = (lon + shiftWorldLon) - centerLon;
    final x = size.width / 2 + (dLon / 360.0) * worldW;
    final y = size.height * 0.45 - ((lat - centerLat) / 145.0) * worldH;
    return Offset(x, y);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = palette.mapOcean);
    canvas.drawLine(
      Offset.zero,
      Offset(size.width, 0),
      Paint()
        ..color = palette.divider
        ..strokeWidth = 0.8,
    );

    final landPaint = Paint()
      ..color = palette.mapLand
      ..style = PaintingStyle.fill;
    final Paint? hatchPaint =
        hatchShader != null ? (Paint()..shader = hatchShader!) : null;
    final selectedPaint = Paint()
      ..color = palette.activeSurface
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = palette.mapBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85;

    final selectedPaths = <Path>[];

    for (final shift in const [-360.0, 0.0, 360.0]) {
      for (final country in countries) {
        final isSelected = country.isoA3 == selectedCity.countryIsoA3;
        final centroid = centroids[country];
        final isNight = !isSelected &&
            centroid != null &&
            !SolarCalculator.isSunlit(utcNow, centroid.dy, centroid.dx);

        if (centroid != null) {
          final cx = _project(centroid.dx, centroid.dy, size, shift).dx;
          final pad = size.width * zoom * 0.35;
          if (cx < -pad || cx > size.width + pad) continue;
        }

        final path = Path();
        for (final poly in country.polygons) {
          for (final ring in poly) {
            if (ring.isEmpty) continue;
            final first = _project(ring.first.dx, ring.first.dy, size, shift);
            path.moveTo(first.dx, first.dy);
            for (var i = 1; i < ring.length; i++) {
              final p = _project(ring[i].dx, ring[i].dy, size, shift);
              path.lineTo(p.dx, p.dy);
            }
            path.close();
          }
        }

        if (isSelected) {
          selectedPaths.add(path);
        } else {
          canvas.drawPath(path, landPaint);
          if (isNight && hatchPaint != null) {
            canvas.drawPath(path, hatchPaint);
          }
          canvas.drawPath(path, borderPaint);
        }
      }
    }

    for (final sp in selectedPaths) {
      canvas.drawPath(sp, selectedPaint);
      canvas.drawPath(sp, borderPaint);
    }

    // Draw live HH:MM country clock pills across visible countries with collision avoidance.
    final placedRects = <Rect>[];
    final selectedPin =
        _project(selectedCity.longitude, selectedCity.latitude, size, 0);
    placedRects.add(Rect.fromCenter(center: selectedPin, width: 64, height: 28));

    // Order candidates: saved cities first, then all 176 countries so labels stay crisp and dense when zoomed in.
    final labelFont = language == AppLanguage.fa ? 'Vazirmatn' : 'Inter';
    final labelCandidates = <City>[
      ...savedCities,
      ...CountryTimezones.byIso.values.map(City.fromCountryMeta),
    ];

    final maxLabels = (zoom * 14).round().clamp(10, 42);
    var drawn = 0;

    for (final city in labelCandidates) {
      if (drawn >= maxLabels) break;
      if (city.countryIsoA3 == selectedCity.countryIsoA3) continue;
      final p = _project(city.longitude, city.latitude, size, 0);
      if (p.dx < 26 ||
          p.dx > size.width - 26 ||
          p.dy < 50 ||
          p.dy > size.height - 96) {
        continue;
      }

      final box = Rect.fromCenter(center: p, width: 46, height: 20);
      var overlaps = false;
      for (final r in placedRects) {
        if (r.inflate(4).overlaps(box)) {
          overlaps = true;
          break;
        }
      }
      if (overlaps) continue;
      placedRects.add(box);
      drawn++;

      final local = TimeService.nowInCity(city, utcNow);
      final timeStr = TimeService.formatClockTime(local, use24Hour: use24Hour);

      final tp = TextPainter(
        text: TextSpan(
          text: timeStr,
          style: TextStyle(
            fontFamily: labelFont,
            fontSize: 9.2,
            fontWeight: FontWeight.w600,
            color: palette.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final pillW = tp.width + 10;
      final pillH = tp.height + 4;
      final pillRect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: p, width: pillW, height: pillH),
        const Radius.circular(6),
      );
      canvas.drawRRect(
        pillRect,
        Paint()..color = palette.surfaceButton.withValues(alpha: 0.88),
      );
      tp.paint(canvas, Offset(p.dx - tp.width / 2, p.dy - tp.height / 2));
    }

    // Coral-red vertical meridian line anchored at selected country/city longitude.
    final meridianX = selectedPin.dx.clamp(12.0, size.width - 12.0);
    canvas.drawLine(
      Offset(meridianX, 0),
      Offset(meridianX, size.height),
      Paint()
        ..color = palette.meridianAccent.withValues(alpha: 0.78)
        ..strokeWidth = 1.05,
    );

    final topTri = Path()
      ..moveTo(meridianX - 5.5, 0)
      ..lineTo(meridianX + 5.5, 0)
      ..lineTo(meridianX, 7.5)
      ..close();
    canvas.drawPath(topTri, Paint()..color = palette.meridianAccent);

    final botTri = Path()
      ..moveTo(meridianX - 5.5, size.height)
      ..lineTo(meridianX + 5.5, size.height)
      ..lineTo(meridianX, size.height - 7.5)
      ..close();
    canvas.drawPath(botTri, Paint()..color = palette.meridianAccent);

    canvas.drawCircle(
      selectedPin,
      8.0,
      Paint()..color = palette.meridianAccent.withValues(alpha: 0.25),
    );
    canvas.drawCircle(
      selectedPin,
      4.5,
      Paint()
        ..color = palette.meridianAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    canvas.drawCircle(
      selectedPin,
      1.8,
      Paint()..color = palette.activeSurface,
    );
  }

  @override
  bool shouldRepaint(covariant _WorldMapPainter old) {
    return old.centerLon != centerLon ||
        old.centerLat != centerLat ||
        old.zoom != zoom ||
        old.hatchShader != hatchShader ||
        old.selectedCity.id != selectedCity.id ||
        old.utcNow.minute != utcNow.minute ||
        old.use24Hour != use24Hour ||
        old.language != language ||
        old.palette != palette ||
        old.savedCities.length != savedCities.length;
  }
}
