import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:world_time/app.dart';
import 'package:world_time/data/cities_catalog.dart';
import 'package:world_time/data/country_timezones.dart';
import 'package:world_time/l10n/app_strings.dart';
import 'package:world_time/models/alarm_item.dart';
import 'package:world_time/models/city.dart';
import 'package:world_time/services/preferences_service.dart';
import 'package:world_time/services/solar_calculator.dart';
import 'package:world_time/services/time_service.dart';
import 'package:world_time/state/world_time_controller.dart';

void main() {
  setUpAll(() {
    TimeService.initialize();
  });

  group('TimeService & SolarCalculator', () {
    test('formats UTC offsets cleanly including half-hour Tehran zone', () {
      expect(TimeService.formatUtcOffset(Duration.zero), 'UTC+0');
      expect(TimeService.formatUtcOffset(const Duration(hours: 9)), 'UTC+9');
      expect(TimeService.formatUtcOffset(const Duration(hours: -8)), 'UTC-8');
      expect(
        TimeService.formatUtcOffset(const Duration(hours: 3, minutes: 30)),
        'UTC+3:30',
      );
    });

    test('converts London, Tokyo, and Tehran accurately', () {
      final utc = DateTime.utc(2026, 3, 20, 16, 40, 15);
      expect(
        TimeService.formatClockTime(
          TimeService.nowInCity(CitiesCatalog.byId('london')!, utc),
          use24Hour: true,
        ),
        '16:40',
      );
      expect(
        TimeService.formatClockTime(
          TimeService.nowInCity(CitiesCatalog.byId('tokyo')!, utc),
          use24Hour: true,
        ),
        '01:40',
      );
      expect(
        TimeService.formatClockTime(
          TimeService.nowInCity(CitiesCatalog.byId('tehran')!, utc),
          use24Hour: true,
        ),
        '20:10',
      );
    });

    test('returns ~12h daylight near equinox in Algiers', () {
      final solar = SolarCalculator.calculate(
        utcNow: DateTime.utc(2026, 3, 20, 12, 0),
        latitude: 36.7538,
        longitude: 3.0588,
      );
      expect(solar.isDaytime, isTrue);
      expect(solar.daylightMinutes, inInclusiveRange(710, 745));
    });

    test('CountryTimezones maps Iran and major countries accurately', () {
      final irn = CountryTimezones.forIso('IRN');
      expect(irn, isNotNull);
      expect(irn!.nameFa, 'ایران');
      expect(irn.timezoneId, 'Asia/Tehran');
      final city = City.fromCountryMeta(irn);
      expect(city.localizedName(AppLanguage.fa), 'تهران');
      expect(CountryTimezones.byIso.length, greaterThanOrEqualTo(170));
    });
  });

  group('AlarmItem', () {
    test('calculates next occurrence properly', () {
      const alarm = AlarmItem(
        id: 'test_a',
        hour: 9,
        minute: 0,
        enabled: true,
        repeatDays: [],
      );
      final before = DateTime(2026, 12, 25, 8, 30);
      expect(alarm.nextOccurrence(before), DateTime(2026, 12, 25, 9, 0));
      final after = DateTime(2026, 12, 25, 10, 0);
      expect(alarm.nextOccurrence(after), DateTime(2026, 12, 26, 9, 0));
    });
  });

  group('WorldTimeApp v2.0.0 flows', () {
    testWidgets(
        'onboarding language selection + full navigation across EN/FA screens',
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

      // First launch shows language selector
      expect(find.text('فارسی'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);

      // Complete onboarding in Persian
      controller.completeOnboarding(AppLanguage.fa);
      await tester.pumpAndSettle();
      expect(find.text('12h'), findsOneWidget);
      expect(find.text('24h'), findsOneWidget);

      // Switch to World List & Map (all countries)
      controller.setWorldViewMode(WorldViewMode.list);
      await tester.pumpAndSettle();
      expect(find.text('ساعت جهانی'), findsOneWidget);

      controller.setWorldViewMode(WorldViewMode.map);
      await tester.pumpAndSettle();
      controller.selectMapCity(
        City.fromCountryMeta(CountryTimezones.forIso('IRN')!),
      );
      await tester.pumpAndSettle();
      expect(find.text('UTC+3:30 · ایران'), findsOneWidget);

      controller.selectMapCity(CitiesCatalog.byId('london')!);
      await tester.pumpAndSettle();
      expect(find.text('UTC+0'), findsWidgets);

      // Alarms tab
      controller.setTab(AppTab.alarm);
      await tester.pumpAndSettle();
      expect(find.text('آلارم‌ها'), findsOneWidget);

      // Timer Hub: Stopwatch / Count-Up / Countdown
      controller.setTab(AppTab.timer);
      await tester.pumpAndSettle();
      expect(find.text('کرنومتر'), findsOneWidget);
      expect(find.text('تایم‌شمار'), findsOneWidget);
      expect(find.text('معکوس'), findsOneWidget);

      controller.setTimerMode(TimerMode.countUp);
      await tester.pumpAndSettle();
      expect(find.text('بدون هدف'), findsOneWidget);

      controller.setTimerMode(TimerMode.countdown);
      await tester.pumpAndSettle();
      expect(find.text('5m'), findsOneWidget);

      // Explore tab & switch to English
      controller.setTab(AppTab.search);
      await tester.pumpAndSettle();
      expect(find.text('کاوش شهرها'), findsOneWidget);
      controller.toggleLanguage();
      await tester.pumpAndSettle();
      expect(find.text('Explore Cities'), findsOneWidget);

      controller.dispose();
    });
  });
}
