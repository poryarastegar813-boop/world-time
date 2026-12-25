import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_strings.dart';
import '../models/alarm_item.dart';

class PreferencesService {
  static const _kSavedCityIds = 'saved_city_ids';
  static const _kSelectedCityId = 'selected_city_id';
  static const _kUse24Hour = 'use_24_hour';
  static const _kIsDarkMode = 'is_dark_mode';
  static const _kLanguage = 'app_language';
  static const _kOnboardingDone = 'onboarding_done';
  static const _kAlarmsJson = 'alarms_json';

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

  AppLanguage getLanguage() {
    final raw = _prefs?.getString(_kLanguage);
    return raw == 'fa' ? AppLanguage.fa : AppLanguage.en;
  }

  Future<void> setLanguage(AppLanguage lang) async {
    await _prefs?.setString(_kLanguage, lang == AppLanguage.fa ? 'fa' : 'en');
  }

  bool getOnboardingDone() => _prefs?.getBool(_kOnboardingDone) ?? false;

  Future<void> setOnboardingDone(bool value) async {
    await _prefs?.setBool(_kOnboardingDone, value);
  }

  List<AlarmItem>? getAlarms() {
    final raw = _prefs?.getString(_kAlarmsJson);
    if (raw == null || raw.isEmpty) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => AlarmItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> setAlarms(List<AlarmItem> alarms) async {
    await _prefs?.setString(
      _kAlarmsJson,
      jsonEncode(alarms.map((a) => a.toJson()).toList()),
    );
  }
}
