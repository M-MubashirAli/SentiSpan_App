

import 'package:material_ui/material_ui.dart';

enum MapLayerMode { bridges, tickets, both }

class MapLayerToggle extends StatelessWidget {
  final MapLayerMode mode;
  final int bridgeCount;
  final int ticketCount;
  final bool loadingTickets;
  final ValueChanged<MapLayerMode> onChanged;

  const MapLayerToggle({
    super.key,
    required this.mode,
    required this.bridgeCount,
    required this.ticketCount,
    required this.loadingTickets,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      elevation: 3,
      borderRadius: BorderRadius.circular(24),
      color: scheme.surface.withValues(alpha: 0.94),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildBtn(
              context,
              label: 'Bridges',
              icon: Icons.architecture_rounded,
              selected: mode == MapLayerMode.bridges,
              onTap: () => onChanged(MapLayerMode.bridges),
            ),
            _buildBtn(
              context,
              label: loadingTickets ? '...' : '311',
              icon: Icons.report_problem_outlined,
              selected: mode == MapLayerMode.tickets,
              onTap: () => onChanged(MapLayerMode.tickets),
            ),
            _buildBtn(
              context,
              label: 'Both',
              icon: Icons.layers_rounded,
              selected: mode == MapLayerMode.both,
              onTap: () => onChanged(MapLayerMode.both),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBtn(
    BuildContext context, {
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}