import 'package:material_ui/material_ui.dart';

class DaysFilterBar extends StatelessWidget {
  final int? selectedDaysBack;
  final ValueChanged<int?> onChanged;

  const DaysFilterBar({
    super.key,
    required this.selectedDaysBack,
    required this.onChanged,
  });

  static const _options = <(String, int?)>[
    ('All', null),
    ('24h', 1),
    ('3 Days', 3),
    ('7 Days', 7),
    ('30 Days', 30),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _options.map((opt) {
          final (label, days) = opt;
          final isSelected = selectedDaysBack == days;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(label),
              selected: isSelected,
              onSelected: (_) {
                if (!isSelected) onChanged(days);
              },
            ),
          );
        }).toList(),
      ),
    );
  }
}