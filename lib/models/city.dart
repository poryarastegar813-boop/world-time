import '../data/country_timezones.dart';
import '../l10n/app_strings.dart';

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
    this.nameFaOverride,
    this.countryFaOverride,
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
  final String? nameFaOverride;
  final String? countryFaOverride;

  /// Creates a selectable City representation for any of the 176 world countries.
  factory City.fromCountryMeta(CountryMeta meta) {
    return City(
      id: 'country_${meta.isoA3}',
      name: meta.capitalEn,
      region: '',
      country: meta.nameEn,
      countryIsoA3: meta.isoA3,
      timezoneId: meta.timezoneId,
      latitude: meta.lat,
      longitude: meta.lon,
      nameFaOverride: meta.capitalFa,
      countryFaOverride: meta.nameFa,
    );
  }

  String localizedName(AppLanguage lang) {
    if (lang == AppLanguage.fa) {
      return nameFaOverride ?? CountryTimezones.cityFaForId(id) ?? name;
    }
    return name;
  }

  String localizedCountry(AppLanguage lang) {
    if (lang == AppLanguage.fa) {
      return countryFaOverride ??
          CountryTimezones.nameFaForIso(countryIsoA3) ??
          country;
    }
    return country;
  }

  /// Multiline display location for the Focus Clock hero header.
  List<String> localizedDisplayLines(AppLanguage lang) {
    if (lang == AppLanguage.fa) {
      final cityFa = localizedName(lang);
      final countryFa = localizedCountry(lang);
      if (countryFa.isNotEmpty && countryFa != cityFa) {
        return ['$cityFa،', countryFa];
      }
      return [cityFa];
    }
    return displayLines;
  }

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
