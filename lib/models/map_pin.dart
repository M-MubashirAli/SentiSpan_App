class MapPin {
  final int assetId;
  final String displayName;
  final double latitude;
  final double longitude;
  final int totalRiskScore;
  final String riskLevel;
  final int nearbyComplaints30Days;

  const MapPin({
    required this.assetId,
    required this.displayName,
    required this.latitude,
    required this.longitude,
    required this.totalRiskScore,
    required this.riskLevel,
    required this.nearbyComplaints30Days,
  });

  factory MapPin.fromJson(Map<String, dynamic> j) => MapPin(
        assetId: j['AssetId'] ?? j['assetId'],
        displayName: j['DisplayName'] ?? j['displayName'] ?? 'Bridge',
        latitude: (j['Latitude'] ?? j['latitude'] as num).toDouble(),
        longitude: (j['Longitude'] ?? j['longitude'] as num).toDouble(),
        totalRiskScore: j['TotalRiskScore'] ?? j['totalRiskScore'] ?? 0,
        riskLevel: j['RiskLevel'] ?? j['riskLevel'] ?? 'Low',
        nearbyComplaints30Days:
            j['NearbyComplaints30Days'] ?? j['nearbyComplaints30Days'] ?? 0,
      );
}