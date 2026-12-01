import 'package:maplibre/maplibre.dart';

class CityPreset {
  final String name;
  final String stateAbbr;
  final Geographic center;

  const CityPreset({
    required this.name,
    required this.stateAbbr,
    required this.center,
  });
}

class CityPresets {
  static const List<CityPreset> all = [
    CityPreset(
      name: 'Houston',
      stateAbbr: 'TX',
      center: Geographic(lon: -95.3698, lat: 29.7604),
    ),
    // CityPreset(
    //   name: 'Chicago',
    //   stateAbbr: 'IL',
    //   center: Geographic(lon: -87.6298, lat: 41.8781),
    // ),
    // CityPreset(
    //   name: 'San Francisco',
    //   stateAbbr: 'CA',
    //   center: Geographic(lon: -122.4194, lat: 37.7749),
    // ),
  ];
}