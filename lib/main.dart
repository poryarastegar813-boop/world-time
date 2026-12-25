import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'app.dart';
import 'data/world_map_loader.dart';
import 'services/preferences_service.dart';
import 'state/world_time_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final controller = WorldTimeController(PreferencesService());
  final results = await Future.wait([
    controller.initialize(),
    WorldMapLoader.loadCountries(),
  ]);

  final countries = results[1] as List<dynamic>;

  runApp(
    WorldTimeApp(
      controller: controller,
      countries: countries.cast(),
    ),
  );
}
