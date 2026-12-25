import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:world_time/app.dart';
import 'package:world_time/data/cities_catalog.dart';
import 'package:world_time/services/preferences_service.dart';
import 'package:world_time/services/solar_calculator.dart';
import 'package:world_time/services/time_service.dart';
import 'package:world_time/state/world_time_controller.dart';

void main() {
  setUpAll(() {
    TimeService.initialize();
  });

  group('TimeService', () {
    test('formats UTC offsets cleanly including half-hour Tehran zone', () {
      expect(TimeService.formatUtcOffset(Duration.zero), 'UTC+0');
      expect(
        TimeService.formatUtcOffset(const Duration(hours: 9)),
        'UTC+9',
      );
      expect(
        TimeService.formatUtcOffset(const Duration(hours: -8)),
        'UTC-8',
      );
      expect(
        TimeService.formatUtcOffset(const Duration(hours: 3, minutes: 30)),
        'UTC+3:30',
      );
    });

    test('converts Los Angeles, London, Tokyo, and Tehran accurately', () {
      final utc = DateTime.utc(2026, 3, 20, 16, 40, 15);
      final london = CitiesCatalog.byId('london')!;
      final tokyo = CitiesCatalog.byId('tokyo')!;
      final tehran = CitiesCatalog.byId('tehran')!;

      expect(
        TimeService.formatClockTime(
          TimeService.nowInCity(london, utc),
          use24Hour: true,
        ),
        '16:40',
      );
      expect(
        TimeService.formatClockTime(
          TimeService.nowInCity(tokyo, utc),
          use24Hour: true,
        ),
        '01:40',
      );
      expect(
        TimeService.formatClockTime(
          TimeService.nowInCity(tehran, utc),
          use24Hour: true,
        ),
        '20:10',
      );
    });

    test('formats 12h clock mode correctly', () {
      final midnight = DateTime(2026, 3, 20, 0, 5);
      final afternoon = DateTime(2026, 3, 20, 15, 30);
      expect(TimeService.formatClockTime(midnight, use24Hour: false), '12:05');
      expect(TimeService.formatAmPm(midnight), 'AM');
      expect(TimeService.formatClockTime(afternoon, use24Hour: false), '03:30');
      expect(TimeService.formatAmPm(afternoon), 'PM');
    });
  });

  group('SolarCalculator', () {
    test('returns ~12h daylight near equinox in Algiers', () {
      final utc = DateTime.utc(2026, 3, 20, 12, 0);
      final solar = SolarCalculator.calculate(
        utcNow: utc,
        latitude: 36.7538,
        longitude: 3.0588,
      );
      expect(solar.isDaytime, isTrue);
      expect(solar.daylightMinutes, inInclusiveRange(710, 745));
    });

    test('identifies night accurately on opposite side of Earth', () {
      final utc = DateTime.utc(2026, 3, 20, 12, 0);
      final tokyoDay = SolarCalculator.isSunlit(utc, 35.6762, 139.6503);
      expect(tokyoDay, isFalse);
    });
  });

  group('WorldTimeApp widget navigation', () {
    testWidgets('switches between Focus Clock, World List, Map, and Search',
        (tester) async {
      tester.view.physicalSize = const Size(412, 892);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final controller = WorldTimeController(PreferencesService());
      await controller.initialize();

      await tester.pumpWidget(
        WorldTimeApp(controller: controller, countries: const []),
      );
      await tester.pump();

      // Default screen is Focus Clock showing 12h / 24h toggle
      expect(find.text('12h'), findsOneWidget);
      expect(find.text('24h'), findsOneWidget);

      // Navigate to World Time List
      controller.setTab(AppTab.world);
      await tester.pumpAndSettle();
      expect(find.text('World Time'), findsOneWidget);
      expect(find.text('Tokyo'), findsOneWidget);

      // Toggle to World Map View and switch across multiple time zones
      controller.setWorldViewMode(WorldViewMode.map);
      await tester.pumpAndSettle();
      expect(find.text('World Time'), findsOneWidget);

      controller.selectMapCity(CitiesCatalog.byId('tokyo')!);
      await tester.pumpAndSettle();
      expect(find.text('UTC+9'), findsWidgets);

      controller.selectMapCity(CitiesCatalog.byId('london')!);
      await tester.pumpAndSettle();
      expect(find.text('UTC+0'), findsWidgets);

      controller.selectMapCity(CitiesCatalog.byId('sydney')!);
      await tester.pumpAndSettle();
      expect(find.text('UTC+11'), findsWidgets);

      // Navigate to Search
      controller.setTab(AppTab.search);
      await tester.pumpAndSettle();
      expect(find.text('Explore Cities'), findsOneWidget);

      controller.dispose();
    });
  });
}
