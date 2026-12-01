class ReportTypeCount {
  final String reportType;
  final int count;

  const ReportTypeCount({required this.reportType, required this.count});

  factory ReportTypeCount.fromJson(Map<String, dynamic> json) =>
      ReportTypeCount(
        reportType: (json['reportType'] ?? json['ReportType'] ?? 'Unknown')
            .toString(),
        count: (json['count'] ?? json['Count'] ?? 0) as int,
      );
}

class CityComparisonRow {
  final String city;
  final int totalTickets;
  final int completedTickets;

  const CityComparisonRow({
    required this.city,
    required this.totalTickets,
    required this.completedTickets,
  });

  double get resolutionRate =>
      totalTickets > 0 ? (completedTickets * 100.0 / totalTickets) : 0;

  factory CityComparisonRow.fromJson(Map<String, dynamic> json) =>
      CityComparisonRow(
        city: (json['city'] ?? json['City'] ?? '').toString(),
        totalTickets: (json['totalTickets'] ?? json['TotalTickets'] ?? 0) as int,
        completedTickets:
            (json['completedTickets'] ?? json['CompletedTickets'] ?? 0) as int,
      );
}

class CityAnalytics {
  final String city;
  final int? daysBack;
  final int totalTickets;
  final int completedTickets;
  final double resolutionRate;
  final int oldestOpenDays;
  final List<ReportTypeCount> topReportTypes;
  final List<CityComparisonRow> cityComparison;

  const CityAnalytics({
    required this.city,
    required this.daysBack,
    required this.totalTickets,
    required this.completedTickets,
    required this.resolutionRate,
    required this.oldestOpenDays,
    required this.topReportTypes,
    required this.cityComparison,
  });

  factory CityAnalytics.fromJson(Map<String, dynamic> json) => CityAnalytics(
        city: (json['city'] ?? '').toString(),
        daysBack: json['daysBack'] as int?,
        totalTickets: (json['totalTickets'] ?? 0) as int,
        completedTickets: (json['completedTickets'] ?? 0) as int,
        resolutionRate: ((json['resolutionRate'] ?? 0) as num).toDouble(),
        oldestOpenDays: (json['oldestOpenDays'] ?? 0) as int,
        topReportTypes: (json['topReportTypes'] as List<dynamic>? ?? [])
            .map((e) => ReportTypeCount.fromJson(e as Map<String, dynamic>))
            .toList(),
        cityComparison: (json['cityComparison'] as List<dynamic>? ?? [])
            .map((e) => CityComparisonRow.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}