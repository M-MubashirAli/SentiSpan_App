import 'package:material_ui/material_ui.dart';

class MapControlsDock extends StatelessWidget {
  final bool nearMeActive;
  final bool locating;
  final double radiusMiles;
  final int mapStyleMode;
  final VoidCallback onCycleRadius;
  final VoidCallback onCycleMapStyle;
  final VoidCallback onToggleNearMe;
  final VoidCallback onRecenter;

  const MapControlsDock({
    super.key,
    required this.nearMeActive,
    required this.locating,
    required this.radiusMiles,
    required this.mapStyleMode,
    required this.onCycleRadius,
    required this.onCycleMapStyle,
    required this.onToggleNearMe,
    required this.onRecenter,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (nearMeActive)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ActionChip(
              avatar: const Icon(Icons.radar, size: 16),
              label: Text('${radiusMiles.toStringAsFixed(0)} mi'),
              onPressed: onCycleRadius,
            ),
          ),
        Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(24),
          color: scheme.surface.withValues(alpha: 0.94),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Switch Map Theme',
                  onPressed: onCycleMapStyle,
                  icon: Icon(
                    mapStyleMode == 2
                        ? Icons.dark_mode
                        : (mapStyleMode == 1
                            ? Icons.map_outlined
                            : Icons.layers_outlined),
                  ),
                ),
                const SizedBox(width: 24, child: Divider(height: 1)),
                IconButton(
                  tooltip: 'Near Me',
                  onPressed: locating ? null : onToggleNearMe,
                  icon: locating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          nearMeActive
                              ? Icons.near_me
                              : Icons.near_me_outlined,
                          color: nearMeActive ? scheme.primary : null,
                        ),
                ),
                const SizedBox(width: 24, child: Divider(height: 1)),
                IconButton(
                  tooltip: 'Recenter',
                  onPressed: onRecenter,
                  icon: const Icon(Icons.my_location),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class TicketLegendPill extends StatelessWidget {
  const TicketLegendPill({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(16),
      color: scheme.surface.withValues(alpha: 0.92),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _dot(Colors.blue.shade700, 'Active'),
            const SizedBox(width: 8),
            _dot(Colors.amber.shade800, 'Pending'),
            const SizedBox(width: 8),
            _dot(Colors.green.shade700, 'Done'),
            const SizedBox(width: 8),
            _dot(Colors.red.shade700, 'Overdue'),
          ],
        ),
      ),
    );
  }

  Widget _dot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}