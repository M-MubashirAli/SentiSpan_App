import 'package:material_ui/material_ui.dart';
import '../models/ticket_summary.dart';

class TicketStatusGrid extends StatelessWidget {
  final TicketSummary? summary;
  final String? selectedBucket;
  final ValueChanged<String?> onSelectBucket;

  const TicketStatusGrid({
    super.key,
    required this.summary,
    required this.selectedBucket,
    required this.onSelectBucket,
  });

  @override
  Widget build(BuildContext context) {
    if (summary == null) return const SizedBox.shrink();

    final items = [
      ('Active', summary!.active, Colors.blue, Icons.bolt_rounded),
      ('Pending', summary!.pending, Colors.amber.shade800, Icons.hourglass_top_rounded),
      ('Completed', summary!.completed, Colors.green.shade700, Icons.check_circle_outline),
      ('Not Responded', summary!.notResponded, Colors.red.shade700, Icons.mark_chat_unread_outlined),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 2.35,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final (label, count, color, icon) = items[index];
        final isSelected = selectedBucket == label;

        return Card(
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: isSelected ? color : Colors.transparent,
              width: isSelected ? 2 : 0,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => onSelectBucket(isSelected ? null : label),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: color.withValues(alpha: isSelected ? 0.24 : 0.14),
                    child: Icon(icon, size: 18, color: color),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$count',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: color,
                            height: 1.1,
                          ),
                        ),
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected
                                ? color
                                : Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}