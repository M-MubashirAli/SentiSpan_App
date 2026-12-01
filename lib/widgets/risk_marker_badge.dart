import 'package:material_ui/material_ui.dart';
import 'package:sentispan_app/utils/risk_helpers.dart';
import '../models/map_pin.dart';

class RiskMarkerBadge extends StatelessWidget {
  final MapPin pin;
  final VoidCallback onTap;

  const RiskMarkerBadge({
    super.key,
    required this.pin,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = RiskHelpers.colorForLevel(pin.riskLevel);
    final isCritical = pin.riskLevel.toLowerCase() == 'critical';

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (isCritical)
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.24),
              ),
            ),
          Container(
            width: isCritical ? 34 : 30,
            height: isCritical ? 34 : 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.2),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.45),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Text(
              '${pin.totalRiskScore}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}