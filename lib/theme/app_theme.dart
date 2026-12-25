import 'package:material_ui/material_ui.dart';

class AppPalette {
  const AppPalette({
    required this.background,
    required this.surfaceCard,
    required this.surfaceCardBorder,
    required this.surfaceButton,
    required this.activeSurface,
    required this.onActive,
    required this.onActiveMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.mapLand,
    required this.mapBorder,
    required this.mapHatch,
    required this.mapOcean,
    required this.meridianAccent,
    required this.sunColor,
    required this.moonColor,
    required this.divider,
    required this.shadowColor,
  });

  final Color background;
  final Color surfaceCard;
  final Color surfaceCardBorder;
  final Color surfaceButton;
  final Color activeSurface;
  final Color onActive;
  final Color onActiveMuted;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color mapLand;
  final Color mapBorder;
  final Color mapHatch;
  final Color mapOcean;
  final Color meridianAccent;
  final Color sunColor;
  final Color moonColor;
  final Color divider;
  final Color shadowColor;

  /// Exact Dribbble minimal monochrome light palette.
  static const light = AppPalette(
    background: Color(0xFFEDEDED),
    surfaceCard: Color(0xFFECECEC),
    surfaceCardBorder: Color(0xFFFFFFFF),
    surfaceButton: Color(0xFFFFFFFF),
    activeSurface: Color(0xFF000000),
    onActive: Color(0xFFFFFFFF),
    onActiveMuted: Color(0xFFA0A0A0),
    textPrimary: Color(0xFF000000),
    textSecondary: Color(0xFF6B6B6B),
    textTertiary: Color(0xFF9C9C9C),
    mapLand: Color(0xFF818181),
    mapBorder: Color(0xFFEDEDED),
    mapHatch: Color(0xFFB5B5B5),
    mapOcean: Color(0xFFEDEDED),
    meridianAccent: Color(0xFFEC5A5A),
    sunColor: Color(0xFFF6C618),
    moonColor: Color(0xFFF6D94C),
    divider: Color(0xFFD9D9D9),
    shadowColor: Color(0x14000000),
  );

  /// Inverted OLED monochrome dark palette.
  static const dark = AppPalette(
    background: Color(0xFF0D0D0F),
    surfaceCard: Color(0xFF17171A),
    surfaceCardBorder: Color(0xFF2A2A2F),
    surfaceButton: Color(0xFF1E1E22),
    activeSurface: Color(0xFFFFFFFF),
    onActive: Color(0xFF000000),
    onActiveMuted: Color(0xFF5A5A60),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF9B9BA3),
    textTertiary: Color(0xFF63636B),
    mapLand: Color(0xFF3E3E44),
    mapBorder: Color(0xFF0D0D0F),
    mapHatch: Color(0xFF27272C),
    mapOcean: Color(0xFF0D0D0F),
    meridianAccent: Color(0xFFFF6464),
    sunColor: Color(0xFFF8CE2C),
    moonColor: Color(0xFFF6DE64),
    divider: Color(0xFF242429),
    shadowColor: Color(0x45000000),
  );
}

class AppTheme {
  AppTheme._();

  static const fontFamily = 'Inter';

  static ThemeData build(Brightness brightness, {String fontFamily = fontFamily}) {
    final isDark = brightness == Brightness.dark;
    final p = isDark ? AppPalette.dark : AppPalette.light;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: p.background,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: p.activeSurface,
        onPrimary: p.onActive,
        secondary: p.meridianAccent,
        onSecondary: Colors.white,
        error: p.meridianAccent,
        onError: Colors.white,
        surface: p.background,
        onSurface: p.textPrimary,
      ),
      splashFactory: InkRipple.splashFactory,
      textTheme: TextTheme(
        displayLarge: TextStyle(
          fontFamily: fontFamily,
          color: p.textPrimary,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        headlineMedium: TextStyle(
          fontFamily: fontFamily,
          color: p.textPrimary,
          fontWeight: FontWeight.w400,
          letterSpacing: fontFamily == 'Vazirmatn' ? 0 : -0.5,
        ),
        titleLarge: TextStyle(
          fontFamily: fontFamily,
          color: p.textPrimary,
          fontWeight: FontWeight.w500,
        ),
        bodyMedium: TextStyle(
          fontFamily: fontFamily,
          color: p.textPrimary,
        ),
      ),
    );
  }

  static AppPalette paletteOf(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppPalette.dark
        : AppPalette.light;
  }
}
