import 'package:material_ui/material_ui.dart';
import 'package:sentispan_app/services/Houston/houston_api_service.dart';

class HoustonRiskBadge extends StatelessWidget {
  final JsonMap? riskData;
  final bool isLoading;
  final VoidCallback onRefresh;

  const HoustonRiskBadge({
    super.key,
    required this.riskData,
    required this.isLoading,
    required this.onRefresh,
  });

  Color _scoreColor(int score) {
    if (score >= 70) return const Color(0xFFEF4444); // High - Red
    if (score >= 40) return const Color(0xFFF59E0B); // Moderate - Amber
    return const Color(0xFF10B981); // Low - Emerald
  }

  String _scoreLabel(int score) {
    if (score >= 70) return 'HIGH RISK';
    if (score >= 40) return 'ELEVATED';
    return 'LOW RISK';
  }

  @override
  Widget build(BuildContext context) {
    final score = (riskData?['riskScore'] as num?)?.toInt() ?? 0;
    final floodingGages = (riskData?['floodingGages'] as num?)?.toInt() ?? 0;
    final roadwayAlerts = (riskData?['activeRoadwayAlerts'] as num?)?.toInt() ?? 0;
    final civic311 = (riskData?['recent311Last72h'] as num?)?.toInt() ?? 0;
    final color = _scoreColor(score);

    return Material(
      color: const Color(0xFF0F172A).withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(14),
      elevation: 4,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _showBreakdown(
          context,
          score,
          floodingGages,
          roadwayAlerts,
          civic311,
          color,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 2),
                ),
                child: isLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        '$score',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'HOUSTON RISK • ${_scoreLabel(score)}',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 2),
                 Text(
  '$civic311 311 (72h) • ${floodingGages == 0 ? 'Bayous Normal' : '$floodingGages Flooding'}',
  style: const TextStyle(color: Colors.white70, fontSize: 12),
),
                ],
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white70, size: 18),
                onPressed: onRefresh,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBreakdown(
    BuildContext context,
    int score,
    int gages,
    int roadways,
    int civic311,
    Color color,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0F172A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Houston Composite Risk: $score / 100',
                    style: TextStyle(
                      color: color,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _metricRow(Icons.water, 'Elevated / Flooding Bayou Gages', '$gages'),
              _metricRow(Icons.warning_amber, 'Active Roadway / High-Water Alerts', '$roadways'),
              _metricRow(Icons.report_problem, 'Houston 311 Reports (Last 72h)', '$civic311'),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metricRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: Colors.white70, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label, style: const TextStyle(color: Colors.white)),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}