import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/world_country.dart';

class WorldMapLoader {
  WorldMapLoader._();

  static List<WorldCountry>? _cache;

  static Future<List<WorldCountry>> loadCountries() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString('assets/data/world_countries.json');
    final decoded = jsonDecode(raw) as List<dynamic>;
    _cache = decoded
        .map((e) => WorldCountry.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return _cache!;
  }
}
