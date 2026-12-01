
import 'package:material_ui/material_ui.dart';
import 'package:sentispan_app/utils/risk_helpers.dart';

class RiskFilterBar extends StatelessWidget {
  final String selectedFilter;
  final int totalCount;
  final int criticalCount;
  final int highCount;
  final int moderateCount;
  final ValueChanged<String> onFilterChanged;

  const RiskFilterBar({
    super.key,
    required this.selectedFilter,
    required this.totalCount,
    required this.criticalCount,
    required this.highCount,
    required this.moderateCount,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    final filters = [
      ('All', totalCount, Colors.indigo),
      ('Critical', criticalCount, RiskHelpers.colorForLevel('critical')),
      ('High', highCount, RiskHelpers.colorForLevel('high')),
      ('Moderate', moderateCount, RiskHelpers.colorForLevel('moderate')),
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: filters.map((item) {
              final (label, count, color) = item;
              final isSelected = selectedFilter == label;
        
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text('$label ($count)'),
                  selected: isSelected,
                  onSelected: (_) => onFilterChanged(label),
                  selectedColor: color.withValues(alpha: 0.2),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? color : Colors.black87,
                  ),
                  side: BorderSide(
                    color: isSelected ? color : Colors.grey.shade300,
                  ),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}