class CivicTicket {
  final String reportId;
  final String city;
  final String reportType;
  final String address;
  final String description;
  final double? latitude;
  final double? longitude;
  final DateTime? dateReported;
  final String status;
  final String? statusNotes;
  final String? agencyResponsible;
  final String? neighborhood;
  final String bucket;

  const CivicTicket({
    required this.reportId,
    required this.city,
    required this.reportType,
    required this.address,
    required this.description,
    this.latitude,
    this.longitude,
    this.dateReported,
    required this.status,
    this.statusNotes,
    this.agencyResponsible,
    this.neighborhood,
    required this.bucket,
  });

  factory CivicTicket.fromJson(Map<String, dynamic> json) {
    String readStr(List<String> keys, {String fallback = ''}) {
      for (final k in keys) {
        final v = json[k];
        if (v != null && v.toString().trim().isNotEmpty) {
          return v.toString().trim();
        }
      }
      return fallback;
    }

    double? readDouble(List<String> keys) {
      for (final k in keys) {
        final v = json[k];
        if (v is num) return v.toDouble();
        if (v != null) {
          final parsed = double.tryParse(v.toString());
          if (parsed != null) return parsed;
        }
      }
      return null;
    }

    return CivicTicket(
      reportId: readStr(['ReportId', 'reportId'], fallback: 'N/A'),
      city: readStr(['City', 'city']),
      reportType: readStr(['ReportType', 'reportType'], fallback: '311 Report'),
      address: readStr(['Address', 'address'], fallback: 'No address listed'),
      description: readStr(['Description', 'description']),
      latitude: readDouble(['Latitude', 'latitude']),
      longitude: readDouble(['Longitude', 'longitude']),
      dateReported: DateTime.tryParse(
        readStr(['DateReported', 'dateReported']),
      ),
      status: readStr(['Status', 'status'], fallback: 'Unknown'),
      statusNotes: readStr(['StatusNotes', 'statusNotes'], fallback: ''),
      agencyResponsible:
          readStr(['AgencyResponsible', 'agencyResponsible'], fallback: ''),
      neighborhood: readStr(['Neighborhood', 'neighborhood'], fallback: ''),
      bucket: readStr(['Bucket', 'bucket'], fallback: 'Active'),
    );
  }
}