class WeatherAlert {
  final String id;
  final String event;
  final String severity;
  final String urgency;
  final String headline;
  final String description;
  final String? instruction;
  final DateTime? expiresUtc;

  const WeatherAlert({
    required this.id,
    required this.event,
    required this.severity,
    required this.urgency,
    required this.headline,
    required this.description,
    this.instruction,
    this.expiresUtc,
  });

  factory WeatherAlert.fromJson(Map<String, dynamic> json) => WeatherAlert(
        id: (json['id'] ?? '').toString(),
        event: (json['event'] ?? 'Weather Alert').toString(),
        severity: (json['severity'] ?? 'Unknown').toString(),
        urgency: (json['urgency'] ?? 'Unknown').toString(),
        headline: (json['headline'] ?? '').toString(),
        description: (json['description'] ?? '').toString(),
        instruction: json['instruction']?.toString(),
        expiresUtc: json['expiresUtc'] != null
            ? DateTime.tryParse(json['expiresUtc'].toString())
            : null,
      );
}

class CityHazardStatus {
  final String city;
  final String threatLevel;
  final int weatherRiskBoost;
  final int criticalHazards72h;
  final int previous72hHazards;
  final double spikePercent;
  final List<WeatherAlert> activeAlerts;

  const CityHazardStatus({
    required this.city,
    required this.threatLevel,
    required this.weatherRiskBoost,
    required this.criticalHazards72h,
    required this.previous72hHazards,
    required this.spikePercent,
    required this.activeAlerts,
  });

  bool get hasWeatherAlerts => activeAlerts.isNotEmpty;
  bool get isElevated => threatLevel.toLowerCase() != 'normal';

  factory CityHazardStatus.fromJson(Map<String, dynamic> json) =>
      CityHazardStatus(
        city: (json['city'] ?? '').toString(),
        threatLevel: (json['threatLevel'] ?? 'Normal').toString(),
        weatherRiskBoost: (json['weatherRiskBoost'] ?? 0) as int,
        criticalHazards72h: (json['criticalHazards72h'] ?? 0) as int,
        previous72hHazards: (json['previous72hHazards'] ?? 0) as int,
        spikePercent: ((json['spikePercent'] ?? 0) as num).toDouble(),
        activeAlerts: (json['activeAlerts'] as List<dynamic>? ?? [])
            .map((e) => WeatherAlert.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}