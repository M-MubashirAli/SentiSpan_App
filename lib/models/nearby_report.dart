class NearbyReport {
  final String reportId;
  final String reportType;
  final String? address;
  final String? description;
  final String? status;
  final String? statusNotes;
  final String? agencyResponsible;
  final String? neighborhood;
  final String? mediaUrl;
  final double distanceMeters;
  final String dateReported;

  const NearbyReport({
    required this.reportId,
    required this.reportType,
    this.address,
    this.description,
    this.status,
    this.statusNotes,
    this.agencyResponsible,
    this.neighborhood,
    this.mediaUrl,
    required this.distanceMeters,
    required this.dateReported,
  });

  factory NearbyReport.fromJson(Map<String, dynamic> j) => NearbyReport(
        reportId: j['reportId'] ?? '',
        reportType: j['reportType'] ?? '311 Report',
        address: j['address'],
        description: j['description'],
        status: j['status'],
        statusNotes: j['statusNotes'],
        agencyResponsible: j['agencyResponsible'],
        neighborhood: j['neighborhood'],
        mediaUrl: j['mediaUrl'],
        distanceMeters: (j['distanceMeters'] as num?)?.toDouble() ?? 0,
        dateReported: j['dateReported'] ?? '',
      );
}