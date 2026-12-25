import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../l10n/app_strings.dart';
import '../state/world_time_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/solar_icons.dart';

/// Minimal monochrome first-launch language selector shown before entering the app.
class LanguageOnboardingScreen extends StatefulWidget {
  const LanguageOnboardingScreen({
    super.key,
    required this.controller,
  });

  final WorldTimeController controller;

  @override
  State<LanguageOnboardingScreen> createState() =>
      _LanguageOnboardingScreenState();
}

class _LanguageOnboardingScreenState extends State<LanguageOnboardingScreen> {
  late AppLanguage _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.controller.language;
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteOf(context);
    final isFa = _selected == AppLanguage.fa;
    final s = AppStrings(_selected);

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Align(
                alignment:
                    isFa ? Alignment.centerRight : Alignment.centerLeft,
                child: RadialDialLogo(
                  size: 54,
                  backgroundColor: palette.activeSurface,
                  markColor: palette.onActive,
                ),
              ),
              const Spacer(),
              Directionality(
                textDirection: s.textDirection,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isFa ? 'ساعت جهانی' : 'World Time',
                      style: TextStyle(
                        fontFamily: s.fontFamily,
                        fontSize: 44,
                        fontWeight: FontWeight.w600,
                        letterSpacing: isFa ? 0 : -1.6,
                        height: 1.08,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      s.welcomeSubtitle,
                      style: TextStyle(
                        fontFamily: s.fontFamily,
                        fontSize: 15.5,
                        height: 1.55,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),
              _LanguageCard(
                title: 'فارسی',
                subtitle: 'ساعت، آلارم، کرنومتر، تایمر و نقشه جهان (راست‌به‌چپ)',
                fontFamily: 'Vazirmatn',
                isRtl: true,
                selected: _selected == AppLanguage.fa,
                palette: palette,
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _selected = AppLanguage.fa);
                },
              ),
              const SizedBox(height: 12),
              _LanguageCard(
                title: 'English',
                subtitle: 'World Clock, Alarm, Stopwatch, Timer & Map (LTR)',
                fontFamily: 'Inter',
                isRtl: false,
                selected: _selected == AppLanguage.en,
                palette: palette,
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _selected = AppLanguage.en);
                },
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  widget.controller.completeOnboarding(_selected);
                },
                child: Container(
                  height: 60,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: palette.activeSurface,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: palette.shadowColor,
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Text(
                    s.continueBtn,
                    style: TextStyle(
                      fontFamily: s.fontFamily,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: palette.onActive,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.title,
    required this.subtitle,
    required this.fontFamily,
    required this.isRtl,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String fontFamily;
  final bool isRtl;
  final bool selected;
  final AppPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected ? palette.activeSurface : palette.surfaceCard;
    final fg = selected ? palette.onActive : palette.textPrimary;
    final sub = selected ? palette.onActiveMuted : palette.textSecondary;

    return GestureDetector(
      onTap: onTap,
      child: Directionality(
        textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(24),
            border: selected
                ? null
                : Border.all(color: palette.surfaceCardBorder, width: 1.2),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: fg,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 12.5,
                        color: sub,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? palette.onActive : Colors.transparent,
                  border: selected
                      ? null
                      : Border.all(color: palette.textTertiary, width: 1.5),
                ),
                child: selected
                    ? Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: palette.activeSurface,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
