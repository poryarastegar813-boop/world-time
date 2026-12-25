import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/world_country.dart';
import '../screens/home_shell.dart';
import '../screens/language_onboarding_screen.dart';
import '../state/world_time_controller.dart';
import '../theme/app_theme.dart';

class WorldTimeApp extends StatelessWidget {
  const WorldTimeApp({
    super.key,
    required this.controller,
    required this.countries,
  });

  final WorldTimeController controller;
  final List<WorldCountry> countries;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final isDark = controller.isDarkMode;
        final s = controller.strings;
        final overlayStyle = isDark
            ? SystemUiOverlayStyle.light.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: AppPalette.dark.background,
              )
            : SystemUiOverlayStyle.dark.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: AppPalette.light.background,
              );

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlayStyle,
          child: MaterialApp(
            title: s.appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.build(Brightness.light, fontFamily: s.fontFamily),
            darkTheme:
                AppTheme.build(Brightness.dark, fontFamily: s.fontFamily),
            themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
            home: Directionality(
              textDirection: s.textDirection,
              child: controller.onboardingDone
                  ? HomeShell(controller: controller, countries: countries)
                  : LanguageOnboardingScreen(controller: controller),
            ),
            builder: (context, child) {
              if (!kIsWeb) return child!;
              return LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth <= 540) return child!;
                  final backdrop =
                      isDark ? const Color(0xFF040405) : const Color(0xFF808080);
                  return ColoredBox(
                    color: backdrop,
                    child: Center(
                      child: Container(
                        width: 412,
                        height: constraints.maxHeight.clamp(680.0, 892.0),
                        margin: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(38),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.28),
                              blurRadius: 48,
                              offset: const Offset(0, 20),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: child,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
