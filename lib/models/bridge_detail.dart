import 'nearby_report.dart';

class BridgeDetailResponse {
  final Map<String, dynamic> bridge;
  final double detectionRadiusMeters;
  final List<NearbyReport> nearbyReports;

  const BridgeDetailResponse({
    required this.bridge,
    required this.detectionRadiusMeters,
    required this.nearbyReports,
  });

  factory BridgeDetailResponse.fromJson(Map<String, dynamic> j) =>
      BridgeDetailResponse(
        bridge: Map<String, dynamic>.from(j['bridge'] ?? {}),
        detectionRadiusMeters:
            (j['detectionRadiusMeters'] as num?)?.toDouble() ?? 100,
        nearbyReports: (j['nearbyReports'] as List? ?? [])
            .map((e) => NearbyReport.fromJson(e))
            .toList(),
      );
}