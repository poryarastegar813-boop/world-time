import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../l10n/app_strings.dart';
import '../state/world_time_controller.dart';
import '../theme/app_theme.dart';

/// Signature floating cluster of four circular buttons (Clock | Alarm | Timer | Explore)
/// matching the minimal monochrome design system.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.currentTab,
    required this.strings,
    required this.onSelect,
  });

  final AppTab currentTab;
  final AppStrings strings;
  final ValueChanged<AppTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteOf(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _NavCircleButton(
                icon: Icons.schedule_rounded,
                label: strings.navClock,
                active: currentTab == AppTab.clock,
                palette: palette,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelect(AppTab.clock);
                },
              ),
              const SizedBox(width: 4),
              _NavCircleButton(
                icon: Icons.alarm_rounded,
                label: strings.navAlarm,
                active: currentTab == AppTab.alarm,
                palette: palette,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelect(AppTab.alarm);
                },
              ),
              const SizedBox(width: 4),
              _NavCircleButton(
                icon: Icons.timer_outlined,
                label: strings.navTimer,
                active: currentTab == AppTab.timer,
                palette: palette,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelect(AppTab.timer);
                },
              ),
              const SizedBox(width: 4),
              _NavCircleButton(
                icon: Icons.search_rounded,
                label: strings.navSearch,
                active: currentTab == AppTab.search,
                palette: palette,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelect(AppTab.search);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavCircleButton extends StatelessWidget {
  const _NavCircleButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.palette,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final AppPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: Tooltip(
        message: label,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: active ? palette.activeSurface : palette.surfaceButton,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: palette.shadowColor,
                  blurRadius: active ? 16 : 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              icon,
              size: 23,
              color: active
                  ? palette.onActive
                  : palette.textPrimary.withValues(alpha: 0.72),
            ),
          ),
        ),
      ),
    );
  }
}
