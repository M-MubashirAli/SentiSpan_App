import 'package:material_ui/material_ui.dart';
import 'package:sentispan_app/utils/map_actions.dart';
import '../models/civic_ticket.dart';

class TicketDetailSheet extends StatelessWidget {
  final CivicTicket ticket;
  final VoidCallback? onViewOnMap;

  const TicketDetailSheet({
    super.key,
    required this.ticket,
    this.onViewOnMap,
  });

  Color _bucketColor(String bucket) {
    switch (bucket.toLowerCase()) {
      case 'completed':
        return Colors.green.shade700;
      case 'pending':
        return Colors.amber.shade800;
      case 'not responded':
        return Colors.red.shade700;
      default:
        return Colors.blue;
    }
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'Unknown date';
    final local = dt.toLocal();
    final mm = local.month.toString().padLeft(2, '0');
    final dd = local.day.toString().padLeft(2, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    return '${local.year}-$mm-$dd $hh:$min';
  }

  @override
  Widget build(BuildContext context) {
    final color = _bucketColor(ticket.bucket);
    final hasCoords = ticket.latitude != null && ticket.longitude != null;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      ticket.bucket,
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '#${ticket.reportId}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                ticket.reportType,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              _InfoRow(icon: Icons.location_on_outlined, text: ticket.address),
              _InfoRow(
                icon: Icons.info_outline,
                text: 'Status: ${ticket.status}',
              ),
              _InfoRow(
                icon: Icons.schedule_outlined,
                text: 'Reported: ${_formatDate(ticket.dateReported)}',
              ),
              if (ticket.agencyResponsible != null &&
                  ticket.agencyResponsible!.isNotEmpty)
                _InfoRow(
                  icon: Icons.account_balance_outlined,
                  text: ticket.agencyResponsible!,
                ),
              if (ticket.neighborhood != null &&
                  ticket.neighborhood!.isNotEmpty)
                _InfoRow(
                  icon: Icons.map_outlined,
                  text: ticket.neighborhood!,
                ),
              if (ticket.description.isNotEmpty) ...[
                const SizedBox(height: 10),
                const Text(
                  'Description',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  ticket.description,
                  style: const TextStyle(fontSize: 13.5, height: 1.35),
                ),
              ],
              if (ticket.statusNotes != null &&
                  ticket.statusNotes!.isNotEmpty) ...[
                const SizedBox(height: 10),
                const Text(
                  'Status Notes',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  ticket.statusNotes!,
                  style: const TextStyle(fontSize: 13.5, height: 1.35),
                ),
              ],
              if (hasCoords && onViewOnMap != null) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onViewOnMap!();
                    },
                    icon: const Icon(Icons.my_location),
                    label: const Text('View on Map'),
                  ),
                ),
                const SizedBox(height: 12),
Row(
  children: [
    if (ticket.latitude != null && ticket.longitude != null) ...[
      Expanded(
        child: OutlinedButton.icon(
          onPressed: () => MapActions.openDirections(
            lat: ticket.latitude!,
            lon: ticket.longitude!,
          ),
          icon: const Icon(Icons.directions, size: 18),
          label: const Text('Directions'),
        ),
      ),
      Expanded(
      child: OutlinedButton.icon(
        onPressed: () => MapActions.shareTicket(ticket),
        icon: const Icon(Icons.share_outlined, size: 18),
        label: const Text('Share'),
      ),
    ),
      const SizedBox(width: 10),
    ],
    
  ],
),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 13.5)),
          ),
        ],
      ),
    );
  }
}