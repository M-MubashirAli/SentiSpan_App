import '../map_pin.dart';

class FieldReport {
  final String city;
  final String hazardType;
  final String severity;
  final String notes;
  final double latitude;
  final double longitude;
  final String? address;
  final String? photoPath;
  final MapPin? nearestBridge;
  final double? distanceToBridgeMiles;
  final DateTime createdAt;

  const FieldReport({
    required this.city,
    required this.hazardType,
    required this.severity,
    required this.notes,
    required this.latitude,
    required this.longitude,
    this.address,
    this.photoPath,
    this.nearestBridge,
    this.distanceToBridgeMiles,
    required this.createdAt,
  });
}