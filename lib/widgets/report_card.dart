import 'package:material_ui/material_ui.dart';

import '../models/nearby_report.dart';

class ReportCard extends StatelessWidget {
  final NearbyReport report;

  const ReportCard({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              report.reportType,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            if (report.address != null) ...[
              const SizedBox(height: 2),
              Text(report.address!),
            ],
            const SizedBox(height: 4),
            Text(
              '${report.status ?? 'Open'} • ${report.distanceMeters.toStringAsFixed(0)}m away',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            if (report.agencyResponsible != null)
              Text(
                'Agency: ${report.agencyResponsible}',
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            if (report.mediaUrl != null && report.mediaUrl!.isNotEmpty) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  report.mediaUrl!,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      const Text('Photo link unavailable'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}