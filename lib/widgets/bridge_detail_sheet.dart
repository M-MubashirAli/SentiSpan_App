import 'package:material_ui/material_ui.dart';
import 'package:sentispan_app/utils/map_actions.dart';
import 'package:sentispan_app/utils/risk_helpers.dart';

import '../models/bridge_detail.dart';
import '../models/map_pin.dart';
import '../services/sentispan_api_service.dart';
import 'report_card.dart';

class BridgeDetailSheet extends StatelessWidget {
  final MapPin pin;
  final SentiSpanApiService api;

  const BridgeDetailSheet({
    super.key,
    required this.pin,
    required this.api,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<BridgeDetailResponse>(
      future: api.getBridgeDetails(pin.assetId),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 220,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snap.hasError || !snap.hasData) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Text('Error loading details: ${snap.error}'),
          );
        }

        final data = snap.data!;
        final b = data.bridge;

        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.55,
          maxChildSize: 0.9,
          builder: (_, scrollCtrl) => SafeArea(
            child: ListView(
              controller: scrollCtrl,
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  b['displayName'] ?? pin.displayName,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Chip(
                      label: Text('DIRE ${pin.totalRiskScore} (${pin.riskLevel})'),
                      backgroundColor:
                          RiskHelpers.colorForLevel(pin.riskLevel).withValues(alpha: 0.15),
                    ),
                    Chip(label: Text('Condition: ${b['overallCondition'] ?? 'N/A'}')),
                    Chip(label: Text('Built: ${b['yearBuilt'] ?? 'N/A'}')),
                  ],
                ),
                if (b['triggerSummary'] != null) ...[
                  const SizedBox(height: 8),
                  Text(b['triggerSummary']),
                ],
                const Divider(height: 24),
                Text(
                  'Nearby 311 Reports (${data.nearbyReports.length})',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                ...data.nearbyReports.map((r) => ReportCard(report: r)),
            
                const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => MapActions.openDirections(
            lat: pin.latitude,
            lon: pin.longitude,
                    ),
                    icon: const Icon(Icons.directions, size: 18),
                    label: const Text('Directions'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => MapActions.shareBridge(pin),
                    icon: const Icon(Icons.share_outlined, size: 18),
                    label: const Text('Share'),
                  ),
                ),
              ],
            ),
              ],
              
            ),
          ),
        );
      },
    );
  }
}