class TicketSummary {
  final int total;
  final int active;
  final int pending;
  final int completed;
  final int notResponded;

  const TicketSummary({
    required this.total,
    required this.active,
    required this.pending,
    required this.completed,
    required this.notResponded,
  });

  factory TicketSummary.fromJson(Map<String, dynamic> json) {
    int readInt(String a, String b) => ((json[a] ?? json[b] ?? 0) as num).toInt();

    return TicketSummary(
      total: readInt('Total', 'total'),
      active: readInt('Active', 'active'),
      pending: readInt('Pending', 'pending'),
      completed: readInt('Completed', 'completed'),
      notResponded: readInt('NotResponded', 'notResponded'),
    );
  }
}