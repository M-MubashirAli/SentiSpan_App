class SyncStatus {
  final String jobName;
  final DateTime? runAtUtc;
  final int ticketsSynced;
  final int bridgesScored;
  final String status;
  final String? errorMessage;

  const SyncStatus({
    required this.jobName,
    this.runAtUtc,
    required this.ticketsSynced,
    required this.bridgesScored,
    required this.status,
    this.errorMessage,
  });

  factory SyncStatus.fromJson(Map<String, dynamic> json) {
    return SyncStatus(
      jobName: (json['JobName'] ?? json['jobName'] ?? 'Unknown').toString(),
      runAtUtc: DateTime.tryParse(
        (json['RunAtUtc'] ?? json['runAtUtc'] ?? '').toString(),
      ),
      ticketsSynced:
          (json['TicketsSynced'] ?? json['ticketsSynced'] ?? 0) as int,
      bridgesScored:
          (json['BridgesScored'] ?? json['bridgesScored'] ?? 0) as int,
      status: (json['Status'] ?? json['status'] ?? 'Idle').toString(),
      errorMessage: (json['ErrorMessage'] ?? json['errorMessage'])?.toString(),
    );
  }
}