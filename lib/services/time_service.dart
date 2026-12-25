import 'package:intl/intl.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../models/city.dart';
import 'solar_calculator.dart';

class TimeService {
  TimeService._();

  static bool _initialized = false;

  static void initialize() {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    _initialized = true;
  }

  static tz.Location locationFor(String timezoneId) {
    initialize();
    try {
      return tz.getLocation(timezoneId);
    } catch (_) {
      return tz.UTC;
    }
  }

  static tz.TZDateTime nowInCity(City city, DateTime utcNow) {
    final loc = locationFor(city.timezoneId);
    return tz.TZDateTime.from(utcNow, loc);
  }

  static Duration offsetOf(City city, DateTime utcNow) {
    final local = nowInCity(city, utcNow);
    return local.timeZoneOffset;
  }

  /// Formats UTC offset cleanly like "UTC+9", "UTC-8", "UTC+0", "UTC+3:30".
  static String formatUtcOffset(Duration offset, {bool spaceForZero = false}) {
    final totalMinutes = offset.inMinutes;
    if (totalMinutes == 0) {
      return spaceForZero ? 'UTC +0' : 'UTC+0';
    }
    final sign = totalMinutes >= 0 ? '+' : '-';
    final absMin = totalMinutes.abs();
    final hours = absMin ~/ 60;
    final mins = absMin % 60;
    if (mins == 0) {
      return 'UTC$sign$hours';
    }
    return 'UTC$sign$hours:${mins.toString().padLeft(2, '0')}';
  }

  static String formatUtcHour(int hourOffset) {
    if (hourOffset == 0) return 'UTC 0';
    final sign = hourOffset > 0 ? '+' : '-';
    return 'UTC $sign${hourOffset.abs()}';
  }

  static String formatHourPart(DateTime dt, {required bool use24Hour}) {
    if (use24Hour) {
      return dt.hour.toString().padLeft(2, '0');
    }
    final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    return h12.toString().padLeft(2, '0');
  }

  static String formatMinutePart(DateTime dt) {
    return dt.minute.toString().padLeft(2, '0');
  }

  static String formatClockTime(DateTime dt, {required bool use24Hour}) {
    final h = formatHourPart(dt, use24Hour: use24Hour);
    final m = formatMinutePart(dt);
    return '$h:$m';
  }

  static String formatAmPm(DateTime dt) => dt.hour < 12 ? 'AM' : 'PM';

  static String formatDayMonth(DateTime dt) {
    final weekday = DateFormat('EEE').format(dt);
    final day = dt.day;
    final month = DateFormat('MMM').format(dt);
    return '$weekday,\n$day $month';
  }

  static String formatRelativeDay(DateTime cityLocal, DateTime referenceLocal) {
    final cityDate = DateTime(cityLocal.year, cityLocal.month, cityLocal.day);
    final refDate =
        DateTime(referenceLocal.year, referenceLocal.month, referenceLocal.day);
    final diff = cityDate.difference(refDate).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';
    return diff > 0 ? '+${diff}d' : '${diff}d';
  }

  static String formatMinutesFromUtcMidnight(
    double utcMinutes,
    Duration cityOffset, {
    required bool use24Hour,
  }) {
    var localMinutes = (utcMinutes + cityOffset.inMinutes).round() % 1440;
    if (localMinutes < 0) localMinutes += 1440;
    final h = localMinutes ~/ 60;
    final m = localMinutes % 60;
    if (use24Hour) {
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
    }
    final h12 = h % 12 == 0 ? 12 : h % 12;
    final suffix = h < 12 ? 'a' : 'p';
    return '${h12.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}$suffix';
  }

  static (String sunrise, String sunset, SolarInfo info) solarSummaryForCity(
    City city,
    DateTime utcNow, {
    required bool use24Hour,
  }) {
    final offset = offsetOf(city, utcNow);
    final info = SolarCalculator.calculate(
      utcNow: utcNow,
      latitude: city.latitude,
      longitude: city.longitude,
    );
    if (info.isPolarDay) return ('00:00', '24:00', info);
    if (info.isPolarNight) return ('--:--', '--:--', info);
    return (
      formatMinutesFromUtcMidnight(
        info.sunriseUtcMinutes,
        offset,
        use24Hour: use24Hour,
      ),
      formatMinutesFromUtcMidnight(
        info.sunsetUtcMinutes,
        offset,
        use24Hour: use24Hour,
      ),
      info,
    );
  }
}
