import 'dart:math' as math;

class SolarInfo {
  const SolarInfo({
    required this.sunriseUtcMinutes,
    required this.sunsetUtcMinutes,
    required this.daylightMinutes,
    required this.isDaytime,
    required this.isPolarDay,
    required this.isPolarNight,
  });

  final double sunriseUtcMinutes;
  final double sunsetUtcMinutes;
  final int daylightMinutes;
  final bool isDaytime;
  final bool isPolarDay;
  final bool isPolarNight;

  String formatDuration() {
    if (isPolarDay) return '24h 00m';
    if (isPolarNight) return '0h 00m';
    final h = daylightMinutes ~/ 60;
    final m = daylightMinutes % 60;
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }
}

/// Offline NOAA-approximate solar position, sunrise/sunset, and day/night calculator.
class SolarCalculator {
  SolarCalculator._();

  static double _degToRad(double d) => d * math.pi / 180.0;
  static double _radToDeg(double r) => r * 180.0 / math.pi;

  static int _dayOfYear(DateTime utc) {
    final start = DateTime.utc(utc.year, 1, 1);
    return utc.difference(start).inDays + 1;
  }

  /// Solar declination angle in degrees for a UTC date.
  static double declinationDeg(DateTime utc) {
    final doy = _dayOfYear(utc);
    final gamma = 2 * math.pi / 365.0 * (doy - 1);
    final decl = 0.006918 -
        0.399912 * math.cos(gamma) +
        0.070257 * math.sin(gamma) -
        0.006758 * math.cos(2 * gamma) +
        0.000907 * math.sin(2 * gamma) -
        0.002697 * math.cos(3 * gamma) +
        0.00148 * math.sin(3 * gamma);
    return _radToDeg(decl);
  }

  /// Equation of time in minutes.
  static double equationOfTimeMin(DateTime utc) {
    final doy = _dayOfYear(utc);
    final gamma = 2 * math.pi / 365.0 * (doy - 1);
    return 229.18 *
        (0.000075 +
            0.001868 * math.cos(gamma) -
            0.032077 * math.sin(gamma) -
            0.014615 * math.cos(2 * gamma) -
            0.040849 * math.sin(2 * gamma));
  }

  /// Subsolar point longitude in degrees [-180, 180].
  static double subsolarLonDeg(DateTime utc) {
    final minutesUtc = utc.hour * 60 + utc.minute + utc.second / 60.0;
    final eqTime = equationOfTimeMin(utc);
    double lon = (720.0 - minutesUtc - eqTime) / 4.0;
    while (lon > 180) {
      lon -= 360;
    }
    while (lon < -180) {
      lon += 360;
    }
    return lon;
  }

  /// Returns true if the given lat/lon is currently in sunlight at [utc].
  static bool isSunlit(DateTime utc, double latitude, double longitude) {
    final declRad = _degToRad(declinationDeg(utc));
    final latRad = _degToRad(latitude);
    final subLon = subsolarLonDeg(utc);
    final hourAngleRad = _degToRad(longitude - subLon);
    final cosZenith = math.sin(latRad) * math.sin(declRad) +
        math.cos(latRad) * math.cos(declRad) * math.cos(hourAngleRad);
    return cosZenith >= -0.0145; // civil sunrise/sunset refraction ~90.833 deg
  }

  static SolarInfo calculate({
    required DateTime utcNow,
    required double latitude,
    required double longitude,
  }) {
    final declRad = _degToRad(declinationDeg(utcNow));
    final latRad = _degToRad(latitude.clamp(-89.5, 89.5));
    final eqTime = equationOfTimeMin(utcNow);
    final zenithRad = _degToRad(90.833);

    final cosH = (math.cos(zenithRad) / (math.cos(latRad) * math.cos(declRad))) -
        math.tan(latRad) * math.tan(declRad);

    if (cosH > 1.0) {
      return const SolarInfo(
        sunriseUtcMinutes: 0,
        sunsetUtcMinutes: 0,
        daylightMinutes: 0,
        isDaytime: false,
        isPolarDay: false,
        isPolarNight: true,
      );
    }
    if (cosH < -1.0) {
      return const SolarInfo(
        sunriseUtcMinutes: 0,
        sunsetUtcMinutes: 1440,
        daylightMinutes: 1440,
        isDaytime: true,
        isPolarDay: true,
        isPolarNight: false,
      );
    }

    final haDeg = _radToDeg(math.acos(cosH));
    final solarNoonUtc = 720.0 - 4.0 * longitude - eqTime;
    final sunriseUtc = solarNoonUtc - 4.0 * haDeg;
    final sunsetUtc = solarNoonUtc + 4.0 * haDeg;
    final daylightMin = (8.0 * haDeg).round().clamp(0, 1440);

    final isDay = isSunlit(utcNow, latitude, longitude);

    return SolarInfo(
      sunriseUtcMinutes: sunriseUtc,
      sunsetUtcMinutes: sunsetUtc,
      daylightMinutes: daylightMin,
      isDaytime: isDay,
      isPolarDay: false,
      isPolarNight: false,
    );
  }
}
