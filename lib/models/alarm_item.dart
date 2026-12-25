class AlarmItem {
  const AlarmItem({
    required this.id,
    required this.hour,
    required this.minute,
    this.label = '',
    this.enabled = true,
    this.repeatDays = const [],
    this.vibrate = true,
  });

  final String id;
  final int hour;
  final int minute;
  final String label;
  final bool enabled;

  /// Weekday numbers matching Dart `DateTime.weekday` (1 = Mon .. 7 = Sun).
  final List<int> repeatDays;
  final bool vibrate;

  AlarmItem copyWith({
    int? hour,
    int? minute,
    String? label,
    bool? enabled,
    List<int>? repeatDays,
    bool? vibrate,
  }) {
    return AlarmItem(
      id: id,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      label: label ?? this.label,
      enabled: enabled ?? this.enabled,
      repeatDays: repeatDays ?? this.repeatDays,
      vibrate: vibrate ?? this.vibrate,
    );
  }

  DateTime? nextOccurrence(DateTime now) {
    if (!enabled) return null;
    for (var dayOffset = 0; dayOffset <= 7; dayOffset++) {
      final candidate = DateTime(
        now.year,
        now.month,
        now.day + dayOffset,
        hour,
        minute,
      );
      if (candidate.isAfter(now)) {
        if (repeatDays.isEmpty || repeatDays.contains(candidate.weekday)) {
          return candidate;
        }
      }
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'h': hour,
        'm': minute,
        'l': label,
        'e': enabled,
        'r': repeatDays,
        'v': vibrate,
      };

  factory AlarmItem.fromJson(Map<String, dynamic> json) {
    return AlarmItem(
      id: json['id'] as String,
      hour: (json['h'] as num).toInt().clamp(0, 23),
      minute: (json['m'] as num).toInt().clamp(0, 59),
      label: (json['l'] as String?) ?? '',
      enabled: (json['e'] as bool?) ?? true,
      repeatDays: ((json['r'] as List<dynamic>?) ?? const [])
          .map((e) => (e as num).toInt())
          .toList(),
      vibrate: (json['v'] as bool?) ?? true,
    );
  }
}
