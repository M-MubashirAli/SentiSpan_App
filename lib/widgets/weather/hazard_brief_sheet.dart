import 'package:material_ui/material_ui.dart';
import 'package:sentispan_app/models/weather/city_hazard_status.dart';

class HazardBriefSheet extends StatelessWidget {
  final CityHazardStatus status;

  const HazardBriefSheet({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(Icons.shield_outlined, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${status.city} Live Hazard Brief',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _metricTile(
                      context,
                      label: 'Threat Level',
                      value: status.threatLevel,
                      sub: '+${status.weatherRiskBoost} DIRE boost',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _metricTile(
                      context,
                      label: '72h Critical 311s',
                      value: '${status.criticalHazards72h}',
                      sub: 'Prior 72h: ${status.previous72hHazards}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Active NWS Weather Alerts (${status.activeAlerts.length})',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              if (status.activeAlerts.isEmpty)
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.wb_sunny_outlined,
                      color: Colors.teal.shade700,
                    ),
                    title: const Text('No Active Severe Weather'),
                    subtitle: const Text(
                      'Bridge DIRE scores are running at baseline structural + 311 levels.',
                    ),
                  ),
                )
              else
                ...status.activeAlerts.map(
                  (alert) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  alert.event,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Chip(
                                label: Text(
                                  alert.severity,
                                  style: const TextStyle(fontSize: 11),
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            alert.headline,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (alert.instruction != null &&
                              alert.instruction!.trim().isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              alert.instruction!.trim(),
                              style: TextStyle(
                                fontSize: 12,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metricTile(
    BuildContext context, {
    required String label,
    required String value,
    required String sub,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            Text(sub, style: const TextStyle(fontSize: 11.5)),
          ],
        ),
      ),
    );
  }
}