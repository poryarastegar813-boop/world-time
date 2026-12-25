import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../state/world_time_controller.dart';
import '../theme/app_theme.dart';

/// Signature floating cluster of three circular buttons (Search | Clock | Globe)
/// matching the bottom navigation bar across all screens of the design.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.currentTab,
    required this.onSelect,
  });

  final AppTab currentTab;
  final ValueChanged<AppTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteOf(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _NavCircleButton(
              icon: Icons.search_rounded,
              label: 'Search cities',
              active: currentTab == AppTab.search,
              palette: palette,
              onTap: () {
                HapticFeedback.selectionClick();
                onSelect(AppTab.search);
              },
            ),
            const SizedBox(width: 2),
            _NavCircleButton(
              icon: Icons.schedule_rounded,
              label: 'Focus clock',
              active: currentTab == AppTab.clock,
              palette: palette,
              onTap: () {
                HapticFeedback.selectionClick();
                onSelect(AppTab.clock);
              },
            ),
            const SizedBox(width: 2),
            _NavCircleButton(
              icon: Icons.language_rounded,
              label: 'World time',
              active: currentTab == AppTab.world,
              palette: palette,
              onTap: () {
                HapticFeedback.selectionClick();
                onSelect(AppTab.world);
              },
            ),
          ],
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
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          width: 58,
          height: 58,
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
            size: 24,
            color: active ? palette.onActive : palette.textPrimary.withValues(alpha: 0.72),
          ),
        ),
      ),
    );
  }
}
