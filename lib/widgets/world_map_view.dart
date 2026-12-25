import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../data/cities_catalog.dart';
import '../models/city.dart';
import '../models/world_country.dart';
import '../services/solar_calculator.dart';
import '../theme/app_theme.dart';

/// Interactive minimal monochrome vector world map powered by offline Natural Earth 110m polygons.
/// Uses a cached repeating diagonal-hatch ImageShader for silky 120fps panning and city transitions.
class WorldMapView extends StatefulWidget {
  const WorldMapView({
    super.key,
    required this.countries,
    required this.selectedCity,
    required this.savedCities,
    required this.utcNow,
    required this.onCitySelected,
    this.showAllPins = true,
  });

  final List<WorldCountry> countries;
  final City selectedCity;
  final List<City> savedCities;
  final DateTime utcNow;
  final ValueChanged<City> onCitySelected;
  final bool showAllPins;

  @override
  State<WorldMapView> createState() => _WorldMapViewState();
}

class _WorldMapViewState extends State<WorldMapView>
    with SingleTickerProviderStateMixin {
  double _centerLon = 3.0;
  double _centerLat = 30.0;
  double _zoom = 2.05;

  late AnimationController _animController;
  Animation<double>? _lonAnim;
  Animation<double>? _latAnim;

  Offset? _dragStart;
  double _dragStartLon = 0;
  double _dragStartLat = 0;
  double _zoomStart = 2.05;

  // Cached centroids per country to avoid iterating all rings every frame.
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
    final y = size.height * 0.48 - ((lat - _centerLat) / 145.0) * worldH;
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
    final lat = _centerLat - ((pt.dy - size.height * 0.48) / worldH) * 145.0;
    return (lon, lat);
  }

  void _handleTap(TapUpDetails details, Size size) {
    final tap = details.localPosition;
    City? nearest;
    double bestDist = 30.0;
    final candidates = [
      ...widget.savedCities,
      if (widget.showAllPins) ...CitiesCatalog.all,
    ];
    for (final city in candidates) {
      final p = _project(city.longitude, city.latitude, size);
      final d = (p - tap).distance;
      if (d < bestDist) {
        bestDist = d;
        nearest = city;
      }
    }
    if (nearest != null) {
      HapticFeedback.selectionClick();
      widget.onCitySelected(nearest);
      return;
    }

    final (lon, lat) = _unproject(tap, size);
    City? closest;
    double closestDeg = 22.0;
    for (final city in CitiesCatalog.all) {
      final dLon = (city.longitude - lon).abs();
      final dLat = (city.latitude - lat).abs();
      final d = math.sqrt(dLon * dLon + dLat * dLat);
      if (d < closestDeg) {
        closestDeg = d;
        closest = city;
      }
    }
    if (closest != null) {
      HapticFeedback.selectionClick();
      widget.onCitySelected(closest);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteOf(context);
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
              _zoom = (_zoomStart * d.scale).clamp(1.0, 5.2);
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
                      centerLon: _centerLon,
                      centerLat: _centerLat,
                      zoom: _zoom,
                      palette: palette,
                    ),
                  ),
                ),
                if ((_zoom - 2.05).abs() > 0.35)
                  Positioned(
                    top: 12,
                    right: 16,
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        setState(() => _zoom = 2.05);
                        _animateTo(
                          widget.selectedCity.longitude,
                          widget.selectedCity.latitude.clamp(-35.0, 52.0),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: palette.surfaceButton.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: palette.shadowColor,
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Text(
                          'Reset view',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: palette.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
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
  final double centerLon;
  final double centerLat;
  final double zoom;
  final AppPalette palette;

  Offset _project(double lon, double lat, Size size, double shiftWorldLon) {
    final worldW = size.width * zoom;
    final worldH = worldW * 0.56;
    final dLon = (lon + shiftWorldLon) - centerLon;
    final x = size.width / 2 + (dLon / 360.0) * worldW;
    final y = size.height * 0.48 - ((lat - centerLat) / 145.0) * worldH;
    return Offset(x, y);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = palette.mapOcean,
    );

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

    final Paint? hatchPaint = hatchShader != null
        ? (Paint()..shader = hatchShader!)
        : null;

    final selectedPaint = Paint()
      ..color = palette.activeSurface
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = palette.mapBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    final selectedPaths = <Path>[];

    // Render central and adjacent wrapped tiles for seamless dateline panning.
    for (final shift in const [-360.0, 0.0, 360.0]) {
      for (final country in countries) {
        final isSelected = country.isoA3 == selectedCity.countryIsoA3;
        final centroid = centroids[country];
        final isNight = !isSelected &&
            centroid != null &&
            !SolarCalculator.isSunlit(utcNow, centroid.dy, centroid.dx);

        // Quick horizontal cull by centroid (±90° covers wide countries like Russia/USA).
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

    final dotPaint = Paint()
      ..color = palette.onActive.withValues(alpha: 0.72)
      ..style = PaintingStyle.fill;
    for (final city in savedCities) {
      if (city.id == selectedCity.id) continue;
      for (final shift in const [-360.0, 0.0, 360.0]) {
        final p = _project(city.longitude, city.latitude, size, shift);
        if (p.dx >= -10 && p.dx <= size.width + 10) {
          canvas.drawCircle(p, 2.5, dotPaint);
        }
      }
    }

    final pin = _project(selectedCity.longitude, selectedCity.latitude, size, 0);
    final meridianX = pin.dx.clamp(12.0, size.width - 12.0);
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
      pin,
      7.5,
      Paint()..color = palette.meridianAccent.withValues(alpha: 0.25),
    );
    canvas.drawCircle(
      pin,
      4.5,
      Paint()
        ..color = palette.meridianAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    canvas.drawCircle(
      pin,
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
        old.palette != palette ||
        old.savedCities.length != savedCities.length;
  }
}
