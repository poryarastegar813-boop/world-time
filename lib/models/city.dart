class City {
  const City({
    required this.id,
    required this.name,
    required this.region,
    required this.country,
    required this.countryIsoA3,
    required this.timezoneId,
    required this.latitude,
    required this.longitude,
    this.thumbnailAsset,
    this.continent = 'Global',
  });

  final String id;
  final String name;
  final String region;
  final String country;
  final String countryIsoA3;
  final String timezoneId;
  final double latitude;
  final double longitude;
  final String? thumbnailAsset;
  final String continent;

  /// Multiline display location for the Focus Clock hero header,
  /// e.g. ["Los", "Angeles,", "California,", "USA"]
  List<String> get displayLines {
    final lines = <String>[];
    final nameWords = name.split(' ');
    if (nameWords.length >= 2) {
      for (var i = 0; i < nameWords.length; i++) {
        final isLast = i == nameWords.length - 1;
        lines.add(isLast ? '${nameWords[i]},' : nameWords[i]);
      }
    } else {
      lines.add('$name,');
    }
    if (region.isNotEmpty && region.toLowerCase() != name.toLowerCase()) {
      lines.add('$region,');
    }
    lines.add(country);
    return lines;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is City && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
