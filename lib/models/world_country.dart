import 'dart:ui';

/// Simplified polygon representation of a world country loaded from Natural Earth 110m JSON.
class WorldCountry {
  WorldCountry({
    required this.isoA3,
    required this.name,
    required this.polygons,
  });

  final String isoA3;
  final String name;

  /// List of polygons, each containing rings of (lon, lat) Offset points.
  final List<List<List<Offset>>> polygons;

  factory WorldCountry.fromJson(Map<String, dynamic> json) {
    final rawPolys = json['p'] as List<dynamic>;
    final polys = <List<List<Offset>>>[];
    for (final poly in rawPolys) {
      final rings = <List<Offset>>[];
      for (final ring in (poly as List<dynamic>)) {
        final pts = <Offset>[];
        for (final pt in (ring as List<dynamic>)) {
          final pair = pt as List<dynamic>;
          pts.add(
            Offset((pair[0] as num).toDouble(), (pair[1] as num).toDouble()),
          );
        }
        rings.add(pts);
      }
      polys.add(rings);
    }
    return WorldCountry(
      isoA3: (json['i'] as String?) ?? '',
      name: (json['n'] as String?) ?? '',
      polygons: polys,
    );
  }
}
