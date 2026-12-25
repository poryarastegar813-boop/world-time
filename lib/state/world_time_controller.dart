import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/cities_catalog.dart';
import '../models/city.dart';
import '../services/preferences_service.dart';
import '../services/time_service.dart';

enum AppTab { search, clock, world }

enum WorldViewMode { list, map }

class WorldTimeController extends ChangeNotifier {
  WorldTimeController(this._prefs);

  final PreferencesService _prefs;
  Timer? _ticker;

  DateTime _utcNow = DateTime.now().toUtc();
  List<City> _savedCities = [];
  late City _selectedCity;
  City? _mapCity;
  int _scrubbedUtcHour = 0;

  bool _use24Hour = true;
  bool _isDarkMode = false;
  AppTab _currentTab = AppTab.clock;
  WorldViewMode _worldViewMode = WorldViewMode.list;

  DateTime get utcNow => _utcNow;
  List<City> get savedCities => List.unmodifiable(_savedCities);
  City get selectedCity => _selectedCity;
  City get mapCity => _mapCity ?? _selectedCity;
  int get scrubbedUtcHour => _scrubbedUtcHour;
  bool get use24Hour => _use24Hour;
  bool get isDarkMode => _isDarkMode;
  AppTab get currentTab => _currentTab;
  WorldViewMode get worldViewMode => _worldViewMode;

  Future<void> initialize() async {
    TimeService.initialize();
    await _prefs.init();

    _use24Hour = _prefs.getUse24Hour();
    _isDarkMode = _prefs.getIsDarkMode();

    final savedIds = _prefs.getSavedCityIds() ?? CitiesCatalog.defaultCityIds;
    _savedCities = savedIds
        .map(CitiesCatalog.byId)
        .whereType<City>()
        .toList();

    if (_savedCities.isEmpty) {
      _savedCities = CitiesCatalog.defaultCityIds
          .map(CitiesCatalog.byId)
          .whereType<City>()
          .toList();
    }

    final selectedId = _prefs.getSelectedCityId();
    _selectedCity = (selectedId != null ? CitiesCatalog.byId(selectedId) : null) ??
        _savedCities.firstWhere(
          (c) => c.id == CitiesCatalog.defaultSelectedCityId,
          orElse: () => _savedCities.first,
        );

    // Ensure Algiers is easily accessible as the signature map showcase city when switching first time
    _mapCity = _selectedCity;
    _syncScrubbedUtcToCity(_mapCity!);

    _startTicker();
    notifyListeners();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      _utcNow = DateTime.now().toUtc();
      notifyListeners();
    });
  }

  void _syncScrubbedUtcToCity(City city) {
    final offset = TimeService.offsetOf(city, _utcNow);
    _scrubbedUtcHour = (offset.inMinutes / 60.0).round().clamp(-12, 14);
  }

  void setTab(AppTab tab) {
    if (tab == AppTab.world && _currentTab == AppTab.world) {
      // Pressing Globe while on World toggles between List & Map smoothly.
      _worldViewMode = _worldViewMode == WorldViewMode.list
          ? WorldViewMode.map
          : WorldViewMode.list;
    } else {
      _currentTab = tab;
    }
    notifyListeners();
  }

  void setWorldViewMode(WorldViewMode mode) {
    if (_worldViewMode == mode && _currentTab == AppTab.world) return;
    _worldViewMode = mode;
    _currentTab = AppTab.world;
    if (mode == WorldViewMode.map) {
      _mapCity ??= _selectedCity;
      _syncScrubbedUtcToCity(_mapCity!);
    }
    notifyListeners();
  }

  void selectCity(City city, {bool openClock = false}) {
    _selectedCity = city;
    _mapCity = city;
    _syncScrubbedUtcToCity(city);
    _prefs.setSelectedCityId(city.id);
    if (openClock) {
      _currentTab = AppTab.clock;
    }
    notifyListeners();
  }

  void selectMapCity(City city) {
    _mapCity = city;
    _syncScrubbedUtcToCity(city);
    notifyListeners();
  }

  void scrubToUtcHour(int hourOffset) {
    final clamped = hourOffset.clamp(-12, 14);
    if (clamped == _scrubbedUtcHour) return;
    _scrubbedUtcHour = clamped;

    // Pick best matching city in that UTC hour offset: prefer saved city, then catalog city.
    City? match;
    for (final c in _savedCities) {
      final h = (TimeService.offsetOf(c, _utcNow).inMinutes / 60.0).round();
      if (h == clamped) {
        match = c;
        break;
      }
    }
    if (match == null) {
      // Prefer Algiers for UTC+1 so it showcases the signature map aesthetic!
      if (clamped == 1) {
        match = CitiesCatalog.byId('algiers');
      }
      match ??= CitiesCatalog.all.cast<City?>().firstWhere(
        (c) =>
            c != null &&
            (TimeService.offsetOf(c, _utcNow).inMinutes / 60.0).round() ==
                clamped,
        orElse: () => null,
      );
    }
    if (match != null) {
      _mapCity = match;
    }
    notifyListeners();
  }

  void toggleTimeFormat(bool use24Hour) {
    if (_use24Hour == use24Hour) return;
    _use24Hour = use24Hour;
    _prefs.setUse24Hour(use24Hour);
    notifyListeners();
  }

  void toggleThemeMode() {
    _isDarkMode = !_isDarkMode;
    _prefs.setIsDarkMode(_isDarkMode);
    notifyListeners();
  }

  bool isSaved(City city) => _savedCities.any((c) => c.id == city.id);

  void toggleSaveCity(City city) {
    if (isSaved(city)) {
      removeCity(city);
    } else {
      addCity(city);
    }
  }

  void addCity(City city, {bool select = false}) {
    if (!isSaved(city)) {
      _savedCities = [..._savedCities, city];
      _prefs.setSavedCityIds(_savedCities.map((c) => c.id).toList());
    }
    if (select) {
      _selectedCity = city;
      _mapCity = city;
      _syncScrubbedUtcToCity(city);
      _prefs.setSelectedCityId(city.id);
    }
    notifyListeners();
  }

  void removeCity(City city) {
    if (_savedCities.length <= 1) return; // Always keep at least 1 city.
    _savedCities = _savedCities.where((c) => c.id != city.id).toList();
    if (_selectedCity.id == city.id) {
      _selectedCity = _savedCities.first;
      _prefs.setSelectedCityId(_selectedCity.id);
    }
    if (_mapCity?.id == city.id) {
      _mapCity = _selectedCity;
      _syncScrubbedUtcToCity(_selectedCity);
    }
    _prefs.setSavedCityIds(_savedCities.map((c) => c.id).toList());
    notifyListeners();
  }

  void reorderCities(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex--;
    final list = [..._savedCities];
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);
    _savedCities = list;
    _prefs.setSavedCityIds(_savedCities.map((c) => c.id).toList());
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
