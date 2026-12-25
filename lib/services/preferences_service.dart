import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const _kSavedCityIds = 'saved_city_ids';
  static const _kSelectedCityId = 'selected_city_id';
  static const _kUse24Hour = 'use_24_hour';
  static const _kIsDarkMode = 'is_dark_mode';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  List<String>? getSavedCityIds() => _prefs?.getStringList(_kSavedCityIds);

  Future<void> setSavedCityIds(List<String> ids) async {
    await _prefs?.setStringList(_kSavedCityIds, ids);
  }

  String? getSelectedCityId() => _prefs?.getString(_kSelectedCityId);

  Future<void> setSelectedCityId(String id) async {
    await _prefs?.setString(_kSelectedCityId, id);
  }

  bool getUse24Hour() => _prefs?.getBool(_kUse24Hour) ?? true;

  Future<void> setUse24Hour(bool value) async {
    await _prefs?.setBool(_kUse24Hour, value);
  }

  bool getIsDarkMode() => _prefs?.getBool(_kIsDarkMode) ?? false;

  Future<void> setIsDarkMode(bool value) async {
    await _prefs?.setBool(_kIsDarkMode, value);
  }
}
