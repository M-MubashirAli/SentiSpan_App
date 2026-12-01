import 'package:material_ui/material_ui.dart';
import 'package:sentispan_app/models/weather/city_hazard_status.dart';

class HazardAlertBanner extends StatelessWidget {
  final CityHazardStatus status;
  final VoidCallback onTap;

  const HazardAlertBanner({
    super.key,
    required this.status,
    required this.onTap,
  });

  Color _accentColor(ColorScheme scheme) {
    switch (status.threatLevel.toLowerCase()) {
      case 'severe':
        return Colors.red.shade700;
      case 'high':
        return Colors.deepOrange.shade700;
      case 'elevated':
        return Colors.amber.shade800;
      default:
        return Colors.teal.shade700;
    }
  }

  IconData _icon() {
    if (status.hasWeatherAlerts) return Icons.thunderstorm_rounded;
    if (status.isElevated) return Icons.trending_up_rounded;
    return Icons.verified_user_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = _accentColor(scheme);

    final subtitle = status.hasWeatherAlerts
        ? '${status.activeAlerts.first.event} • +${status.weatherRiskBoost} DIRE boost'
        : '${status.criticalHazards72h} critical road/flood reports (72h)';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Material(
        elevation: 3,
        borderRadius: BorderRadius.circular(16),
        color: scheme.surface.withValues(alpha: 0.94),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: accent.withValues(alpha: 0.45)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(_icon(), size: 17, color: accent),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Text(
                            '${status.threatLevel.toUpperCase()} THREAT',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                              color: accent,
                            ),
                          ),
                          if (status.spikePercent > 0) ...[
                            const SizedBox(width: 6),
                            Text(
                              '+${status.spikePercent.toStringAsFixed(0)}% spike',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 1),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}