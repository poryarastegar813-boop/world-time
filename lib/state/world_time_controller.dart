import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../data/cities_catalog.dart';
import '../data/country_timezones.dart';
import '../l10n/app_strings.dart';
import '../models/alarm_item.dart';
import '../models/city.dart';
import '../services/preferences_service.dart';
import '../services/time_service.dart';

enum AppTab { clock, alarm, timer, search }

enum WorldViewMode { focus, list, map }

enum TimerMode { stopwatch, countUp, countdown }

class LapEntry {
  const LapEntry({
    required this.index,
    required this.lapDuration,
    required this.totalDuration,
  });

  final int index;
  final Duration lapDuration;
  final Duration totalDuration;
}

class WorldTimeController extends ChangeNotifier {
  WorldTimeController(this._prefs);

  final PreferencesService _prefs;
  Timer? _secondTicker;
  Timer? _highFreqTicker;

  DateTime _utcNow = DateTime.now().toUtc();
  List<City> _savedCities = [];
  late City _selectedCity;
  City? _mapCity;
  int _scrubbedUtcHour = 0;

  bool _use24Hour = true;
  bool _isDarkMode = false;
  AppLanguage _language = AppLanguage.en;
  bool _onboardingDone = false;

  AppTab _currentTab = AppTab.clock;
  WorldViewMode _worldViewMode = WorldViewMode.focus;
  TimerMode _timerMode = TimerMode.stopwatch;

  // --- Alarms state ---
  List<AlarmItem> _alarms = [];
  AlarmItem? _ringingAlarm;
  final Set<String> _firedMinuteKeys = {};

  // --- Stopwatch state ---
  final Stopwatch _stopwatch = Stopwatch();
  Duration _stopwatchElapsed = Duration.zero;
  final List<LapEntry> _laps = [];
  Duration _lastLapTotal = Duration.zero;

  // --- Count-Up (Session Timer) state ---
  final Stopwatch _countUpWatch = Stopwatch();
  Duration _countUpElapsed = Duration.zero;
  String _countUpTitle = '';
  Duration? _countUpGoal; // optional goal
  bool _countUpGoalNotified = false;
  final List<Duration> _countUpCheckpoints = [];

  // --- Countdown Timer state ---
  Duration _countdownInitial = const Duration(minutes: 5);
  Duration _countdownRemaining = const Duration(minutes: 5);
  DateTime? _countdownEndTime;
  bool _countdownRunning = false;
  bool _countdownFinished = false;

  // Getters
  DateTime get utcNow => _utcNow;
  List<City> get savedCities => List.unmodifiable(_savedCities);
  City get selectedCity => _selectedCity;
  City get mapCity => _mapCity ?? _selectedCity;
  int get scrubbedUtcHour => _scrubbedUtcHour;
  bool get use24Hour => _use24Hour;
  bool get isDarkMode => _isDarkMode;
  AppLanguage get language => _language;
  AppStrings get strings => AppStrings(_language);
  bool get onboardingDone => _onboardingDone;
  AppTab get currentTab => _currentTab;
  WorldViewMode get worldViewMode => _worldViewMode;
  TimerMode get timerMode => _timerMode;

  List<AlarmItem> get alarms => List.unmodifiable(_alarms);
  AlarmItem? get ringingAlarm => _ringingAlarm;

  Duration get stopwatchElapsed => _stopwatchElapsed;
  bool get stopwatchRunning => _stopwatch.isRunning;
  List<LapEntry> get laps => List.unmodifiable(_laps);

  Duration get countUpElapsed => _countUpElapsed;
  bool get countUpRunning => _countUpWatch.isRunning;
  String get countUpTitle => _countUpTitle;
  Duration? get countUpGoal => _countUpGoal;
  bool get countUpGoalReached =>
      _countUpGoal != null && _countUpElapsed >= _countUpGoal!;
  List<Duration> get countUpCheckpoints =>
      List.unmodifiable(_countUpCheckpoints);

  Duration get countdownInitial => _countdownInitial;
  Duration get countdownRemaining => _countdownRemaining;
  bool get countdownRunning => _countdownRunning;
  bool get countdownFinished => _countdownFinished;
  DateTime? get countdownEndTime => _countdownEndTime;

  Future<void> initialize() async {
    TimeService.initialize();
    await _prefs.init();

    _use24Hour = _prefs.getUse24Hour();
    _isDarkMode = _prefs.getIsDarkMode();
    _language = _prefs.getLanguage();
    _onboardingDone = _prefs.getOnboardingDone();

    final savedIds = _prefs.getSavedCityIds() ?? CitiesCatalog.defaultCityIds;
    _savedCities = savedIds
        .map(_resolveCityById)
        .whereType<City>()
        .toList();

    if (_savedCities.isEmpty) {
      _savedCities = CitiesCatalog.defaultCityIds
          .map(CitiesCatalog.byId)
          .whereType<City>()
          .toList();
    }

    final selectedId = _prefs.getSelectedCityId();
    _selectedCity =
        (selectedId != null ? _resolveCityById(selectedId) : null) ??
            _savedCities.firstWhere(
              (c) => c.id == CitiesCatalog.defaultSelectedCityId,
              orElse: () => _savedCities.first,
            );

    _mapCity = _selectedCity;
    _syncScrubbedUtcToCity(_mapCity!);

    final storedAlarms = _prefs.getAlarms();
    if (storedAlarms != null) {
      _alarms = storedAlarms;
    } else {
      _alarms = [
        const AlarmItem(
          id: 'alarm_morning',
          hour: 7,
          minute: 0,
          label: 'Morning',
          enabled: true,
          repeatDays: [1, 2, 3, 4, 5],
        ),
        const AlarmItem(
          id: 'alarm_focus',
          hour: 9,
          minute: 30,
          label: 'Standup',
          enabled: false,
          repeatDays: [1, 3, 5],
        ),
      ];
    }

    _startSecondTicker();
    notifyListeners();
  }

  City? _resolveCityById(String id) {
    final fromCatalog = CitiesCatalog.byId(id);
    if (fromCatalog != null) return fromCatalog;
    if (id.startsWith('country_')) {
      final iso = id.substring('country_'.length);
      final meta = CountryTimezones.forIso(iso);
      if (meta != null) return City.fromCountryMeta(meta);
    }
    return null;
  }

  void _startSecondTicker() {
    _secondTicker?.cancel();
    _secondTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      _utcNow = DateTime.now().toUtc();
      _checkAlarms();
      notifyListeners();
    });
  }

  void _syncHighFreqTicker() {
    final needsTicks =
        _stopwatch.isRunning || _countUpWatch.isRunning || _countdownRunning;
    if (needsTicks && _highFreqTicker == null) {
      _highFreqTicker = Timer.periodic(const Duration(milliseconds: 33), (_) {
        var changed = false;
        if (_stopwatch.isRunning) {
          _stopwatchElapsed = _stopwatch.elapsed;
          changed = true;
        }
        if (_countUpWatch.isRunning) {
          _countUpElapsed = _countUpWatch.elapsed;
          if (_countUpGoal != null &&
              _countUpElapsed >= _countUpGoal! &&
              !_countUpGoalNotified) {
            _countUpGoalNotified = true;
            HapticFeedback.heavyImpact();
            SystemSound.play(SystemSoundType.alert);
          }
          changed = true;
        }
        if (_countdownRunning && _countdownEndTime != null) {
          final rem = _countdownEndTime!.difference(DateTime.now());
          if (rem <= Duration.zero) {
            _countdownRemaining = Duration.zero;
            _countdownRunning = false;
            _countdownFinished = true;
            _countdownEndTime = null;
            HapticFeedback.heavyImpact();
            SystemSound.play(SystemSoundType.alert);
          } else {
            _countdownRemaining = rem;
          }
          changed = true;
        }
        if (changed) notifyListeners();
        if (!_stopwatch.isRunning &&
            !_countUpWatch.isRunning &&
            !_countdownRunning) {
          _highFreqTicker?.cancel();
          _highFreqTicker = null;
        }
      });
    } else if (!needsTicks && _highFreqTicker != null) {
      _highFreqTicker?.cancel();
      _highFreqTicker = null;
    }
  }

  void _checkAlarms() {
    if (_ringingAlarm != null) return;
    final now = DateTime.now();
    if (now.second > 2) return;
    final minuteKey =
        '${now.year}-${now.month}-${now.day}-${now.hour}-${now.minute}';
    for (final alarm in _alarms) {
      if (!alarm.enabled) continue;
      if (alarm.hour == now.hour && alarm.minute == now.minute) {
        final dayMatches = alarm.repeatDays.isEmpty ||
            alarm.repeatDays.contains(now.weekday);
        final key = '${alarm.id}_$minuteKey';
        if (dayMatches && !_firedMinuteKeys.contains(key)) {
          _firedMinuteKeys.add(key);
          _ringingAlarm = alarm;
          if (alarm.vibrate) HapticFeedback.heavyImpact();
          SystemSound.play(SystemSoundType.alert);
          if (alarm.repeatDays.isEmpty) {
            // One-shot alarm auto-disables after firing.
            _alarms = _alarms
                .map((a) => a.id == alarm.id ? a.copyWith(enabled: false) : a)
                .toList();
            _prefs.setAlarms(_alarms);
          }
          break;
        }
      }
    }
  }

  // --- Language & Onboarding ---
  void setLanguage(AppLanguage lang) {
    if (_language == lang) return;
    _language = lang;
    _prefs.setLanguage(lang);
    notifyListeners();
  }

  void toggleLanguage() {
    setLanguage(_language == AppLanguage.en ? AppLanguage.fa : AppLanguage.en);
  }

  void completeOnboarding(AppLanguage lang) {
    _language = lang;
    _onboardingDone = true;
    _prefs.setLanguage(lang);
    _prefs.setOnboardingDone(true);
    notifyListeners();
  }

  // --- Navigation ---
  void setTab(AppTab tab) {
    _currentTab = tab;
    notifyListeners();
  }

  void setWorldViewMode(WorldViewMode mode) {
    _worldViewMode = mode;
    _currentTab = AppTab.clock;
    if (mode == WorldViewMode.map) {
      _mapCity ??= _selectedCity;
      _syncScrubbedUtcToCity(_mapCity!);
    }
    notifyListeners();
  }

  void setTimerMode(TimerMode mode) {
    if (_timerMode == mode) return;
    _timerMode = mode;
    notifyListeners();
  }

  // --- World Clock & Map ---
  void _syncScrubbedUtcToCity(City city) {
    final offset = TimeService.offsetOf(city, _utcNow);
    _scrubbedUtcHour = (offset.inMinutes / 60.0).round().clamp(-12, 14);
  }

  void selectCity(City city, {bool openFocus = false}) {
    _selectedCity = city;
    _mapCity = city;
    _syncScrubbedUtcToCity(city);
    _prefs.setSelectedCityId(city.id);
    if (openFocus) {
      _currentTab = AppTab.clock;
      _worldViewMode = WorldViewMode.focus;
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

    City? match;
    for (final c in _savedCities) {
      final h = (TimeService.offsetOf(c, _utcNow).inMinutes / 60.0).round();
      if (h == clamped) {
        match = c;
        break;
      }
    }
    if (match == null && clamped == 1) {
      match = CitiesCatalog.byId('algiers');
    }
    match ??= CitiesCatalog.all.cast<City?>().firstWhere(
      (c) =>
          c != null &&
          (TimeService.offsetOf(c, _utcNow).inMinutes / 60.0).round() ==
              clamped,
      orElse: () => null,
    );
    if (match == null) {
      for (final meta in CountryTimezones.byIso.values) {
        final candidate = City.fromCountryMeta(meta);
        final h =
            (TimeService.offsetOf(candidate, _utcNow).inMinutes / 60.0).round();
        if (h == clamped) {
          match = candidate;
          break;
        }
      }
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
    if (_savedCities.length <= 1) return;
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

  // --- Alarms CRUD ---
  Duration? nextAlarmDuration() {
    final now = DateTime.now();
    Duration? soonest;
    for (final a in _alarms) {
      final next = a.nextOccurrence(now);
      if (next == null) continue;
      final diff = next.difference(now);
      if (soonest == null || diff < soonest) soonest = diff;
    }
    return soonest;
  }

  void addAlarm(AlarmItem alarm) {
    _alarms = [..._alarms, alarm]..sort(_compareAlarms);
    _prefs.setAlarms(_alarms);
    notifyListeners();
  }

  void updateAlarm(AlarmItem alarm) {
    _alarms = _alarms.map((a) => a.id == alarm.id ? alarm : a).toList()
      ..sort(_compareAlarms);
    _prefs.setAlarms(_alarms);
    notifyListeners();
  }

  void toggleAlarm(String id, bool enabled) {
    _alarms = _alarms
        .map((a) => a.id == id ? a.copyWith(enabled: enabled) : a)
        .toList();
    _prefs.setAlarms(_alarms);
    notifyListeners();
  }

  void deleteAlarm(String id) {
    _alarms = _alarms.where((a) => a.id != id).toList();
    _prefs.setAlarms(_alarms);
    notifyListeners();
  }

  void triggerTestAlarm(AlarmItem alarm) {
    _ringingAlarm = alarm;
    HapticFeedback.heavyImpact();
    SystemSound.play(SystemSoundType.alert);
    notifyListeners();
  }

  void dismissRingingAlarm() {
    _ringingAlarm = null;
    notifyListeners();
  }

  void snoozeRingingAlarm() {
    final current = _ringingAlarm;
    _ringingAlarm = null;
    if (current != null) {
      final target = DateTime.now().add(const Duration(minutes: 5));
      addAlarm(
        AlarmItem(
          id: 'snooze_${DateTime.now().millisecondsSinceEpoch}',
          hour: target.hour,
          minute: target.minute,
          label: current.label,
          enabled: true,
          repeatDays: const [],
          vibrate: current.vibrate,
        ),
      );
    }
    notifyListeners();
  }

  int _compareAlarms(AlarmItem a, AlarmItem b) {
    final ta = a.hour * 60 + a.minute;
    final tb = b.hour * 60 + b.minute;
    return ta.compareTo(tb);
  }

  // --- Stopwatch ---
  void toggleStopwatch() {
    if (_stopwatch.isRunning) {
      _stopwatch.stop();
      _stopwatchElapsed = _stopwatch.elapsed;
    } else {
      _stopwatch.start();
    }
    _syncHighFreqTicker();
    notifyListeners();
  }

  void resetStopwatch() {
    _stopwatch.stop();
    _stopwatch.reset();
    _stopwatchElapsed = Duration.zero;
    _lastLapTotal = Duration.zero;
    _laps.clear();
    _syncHighFreqTicker();
    notifyListeners();
  }

  void recordLap() {
    if (!_stopwatch.isRunning && _stopwatchElapsed == Duration.zero) return;
    final total = _stopwatch.elapsed;
    final lap = total - _lastLapTotal;
    _lastLapTotal = total;
    _laps.insert(
      0,
      LapEntry(index: _laps.length + 1, lapDuration: lap, totalDuration: total),
    );
    HapticFeedback.lightImpact();
    notifyListeners();
  }

  // --- Count-Up Session Timer ---
  void setCountUpTitle(String title) {
    _countUpTitle = title;
    notifyListeners();
  }

  void setCountUpGoal(Duration? goal) {
    _countUpGoal = goal;
    _countUpGoalNotified = false;
    notifyListeners();
  }

  void toggleCountUp() {
    if (_countUpWatch.isRunning) {
      _countUpWatch.stop();
      _countUpElapsed = _countUpWatch.elapsed;
    } else {
      _countUpWatch.start();
    }
    _syncHighFreqTicker();
    notifyListeners();
  }

  void resetCountUp() {
    _countUpWatch.stop();
    _countUpWatch.reset();
    _countUpElapsed = Duration.zero;
    _countUpGoalNotified = false;
    _countUpCheckpoints.clear();
    _syncHighFreqTicker();
    notifyListeners();
  }

  void markCountUpCheckpoint() {
    if (_countUpElapsed == Duration.zero && !_countUpWatch.isRunning) return;
    _countUpCheckpoints.insert(0, _countUpWatch.elapsed);
    HapticFeedback.lightImpact();
    notifyListeners();
  }

  // --- Countdown Timer ---
  void setCountdownDuration(Duration duration) {
    final safe = duration < const Duration(seconds: 1)
        ? const Duration(seconds: 1)
        : duration;
    _countdownRunning = false;
    _countdownFinished = false;
    _countdownEndTime = null;
    _countdownInitial = safe;
    _countdownRemaining = safe;
    _syncHighFreqTicker();
    notifyListeners();
  }

  void toggleCountdown() {
    if (_countdownFinished) {
      restartCountdown();
      return;
    }
    if (_countdownRunning) {
      if (_countdownEndTime != null) {
        final rem = _countdownEndTime!.difference(DateTime.now());
        _countdownRemaining = rem > Duration.zero ? rem : Duration.zero;
      }
      _countdownRunning = false;
      _countdownEndTime = null;
    } else {
      if (_countdownRemaining <= Duration.zero) {
        _countdownRemaining = _countdownInitial;
      }
      _countdownEndTime = DateTime.now().add(_countdownRemaining);
      _countdownRunning = true;
      _countdownFinished = false;
    }
    _syncHighFreqTicker();
    notifyListeners();
  }

  void addOneMinuteCountdown() {
    _countdownInitial += const Duration(minutes: 1);
    _countdownRemaining += const Duration(minutes: 1);
    if (_countdownRunning && _countdownEndTime != null) {
      _countdownEndTime = _countdownEndTime!.add(const Duration(minutes: 1));
    }
    _countdownFinished = false;
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  void resetCountdown() {
    _countdownRunning = false;
    _countdownFinished = false;
    _countdownEndTime = null;
    _countdownRemaining = _countdownInitial;
    _syncHighFreqTicker();
    notifyListeners();
  }

  void restartCountdown() {
    _countdownRemaining = _countdownInitial;
    _countdownEndTime = DateTime.now().add(_countdownInitial);
    _countdownRunning = true;
    _countdownFinished = false;
    _syncHighFreqTicker();
    notifyListeners();
  }

  void dismissCountdownFinished() {
    _countdownFinished = false;
    _countdownRemaining = _countdownInitial;
    notifyListeners();
  }

  @override
  void dispose() {
    _secondTicker?.cancel();
    _highFreqTicker?.cancel();
    _stopwatch.stop();
    _countUpWatch.stop();
    super.dispose();
  }
}
