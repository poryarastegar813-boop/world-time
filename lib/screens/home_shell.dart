import 'package:material_ui/material_ui.dart';
import '../models/world_country.dart';
import '../state/world_time_controller.dart';
import '../widgets/floating_nav_bar.dart';
import 'focus_clock_screen.dart';
import 'search_screen.dart';
import 'world_list_screen.dart';
import 'world_map_screen.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({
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
        final tab = controller.currentTab;
        final worldMode = controller.worldViewMode;

        Widget activeScreen;
        Key screenKey;
        switch (tab) {
          case AppTab.search:
            activeScreen = SearchScreen(controller: controller);
            screenKey = const ValueKey('search');
          case AppTab.clock:
            activeScreen = FocusClockScreen(controller: controller);
            screenKey = const ValueKey('clock');
          case AppTab.world:
            if (worldMode == WorldViewMode.list) {
              activeScreen = WorldListScreen(controller: controller);
              screenKey = const ValueKey('world_list');
            } else {
              activeScreen = WorldMapScreen(
                controller: controller,
                countries: countries,
              );
              screenKey = const ValueKey('world_map');
            }
        }

        return Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: child,
                    );
                  },
                  child: KeyedSubtree(
                    key: screenKey,
                    child: activeScreen,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: FloatingNavBar(
                  currentTab: tab,
                  onSelect: controller.setTab,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
