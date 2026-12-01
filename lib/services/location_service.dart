import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class UserCoords {
  final double latitude;
  final double longitude;
  final double? accuracyMeters;

  const UserCoords({
    required this.latitude,
    required this.longitude,
    this.accuracyMeters,
  });

  String get formatted =>
      '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';
}

class LocationService {
  LocationService._();

  static final Geocoding _geocoding = Geocoding();
  static final Map<String, String> _addressCache = {};

  /// Returns current GPS coordinates with a 10s timeout and last-known fallback.
  static Future<UserCoords?> getCurrentLocation({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled on this device.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Location permission is permanently denied. Enable it in device settings.',
      );
    }

    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: timeout,
        ),
      );
      return UserCoords(
        latitude: pos.latitude,
        longitude: pos.longitude,
        accuracyMeters: pos.accuracy,
      );
    } on TimeoutException {
      final last = await Geolocator.getLastKnownPosition();
      if (last == null) {
        throw Exception('Unable to acquire GPS lock. Try moving near a window.');
      }
      return UserCoords(
        latitude: last.latitude,
        longitude: last.longitude,
        accuracyMeters: last.accuracy,
      );
    }
  }

  /// Converts coordinates into a clean, deduplicated street address (cached).
  static Future<String?> reverseGeocode({
    required double lat,
    required double lon,
  }) async {
    final cacheKey = '${lat.toStringAsFixed(4)},${lon.toStringAsFixed(4)}';
    final cached = _addressCache[cacheKey];
    if (cached != null) return cached;

    try {
      if (Platform.isAndroid) {
        final available = await _geocoding.isPresent();
        if (!available) return null;
      }

      final placemarks = await _geocoding
          .placemarkFromCoordinates(lat, lon)
          .timeout(const Duration(seconds: 6));

      if (placemarks.isEmpty) return null;

      final p = placemarks.first;
      final streetLine = _buildStreetLine(p);
      final city = _clean(p.locality) ?? _clean(p.subAdministrativeArea);
      final state = _clean(p.administrativeArea);
      final zip = _clean(p.postalCode);

      final stateZip = [
        ?state,
        ?zip,
      ].join(' ');

      final parts = <String>[
        ?streetLine,
        ?city,
        if (stateZip.isNotEmpty) stateZip,
      ];

      if (parts.isEmpty) return null;

      final fullAddress = parts.join(', ');
      _addressCache[cacheKey] = fullAddress;
      return fullAddress;
    } catch (_) {
      return null;
    }
  }

  /// Great-circle Haversine distance in statute miles.
  static double distanceMiles({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
  }) {
    const earthRadiusMiles = 3958.8;
    final dLat = _degToRad(lat2 - lat1);
    final dLon = _degToRad(lon2 - lon1);

    final a = pow(sin(dLat / 2), 2) +
        cos(_degToRad(lat1)) *
            cos(_degToRad(lat2)) *
            pow(sin(dLon / 2), 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadiusMiles * c;
  }

  /// Friendly distance label for UI badges (e.g., "< 0.1 mi" or "2.4 mi").
  static String formatDistance(double miles) {
    if (miles < 0.1) return '< 0.1 mi';
    if (miles < 10) return '${miles.toStringAsFixed(1)} mi';
    return '${miles.toStringAsFixed(0)} mi';
  }

  static String? _buildStreetLine(Placemark p) {
    final street = _clean(p.street);
    if (street != null) return street;

    final number = _clean(p.subThoroughfare);
    final road = _clean(p.thoroughfare);
    final combined = [
      ?number,
      ?road,
    ].join(' ');

    return combined.isNotEmpty ? combined : _clean(p.name);
  }

  static String? _clean(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  static double _degToRad(double deg) => deg * (pi / 180.0);
}