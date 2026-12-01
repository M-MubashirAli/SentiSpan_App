import 'package:material_ui/material_ui.dart';
import '../core/constants/city_presets.dart';
import '../models/sync_status.dart';
import '../services/sentispan_api_service.dart';

class SyncStatusView extends StatefulWidget {
  final SentiSpanApiService api;
  final VoidCallback onSyncCompleted;

  const SyncStatusView({
    super.key,
    required this.api,
    required this.onSyncCompleted,
  });

  @override
  State<SyncStatusView> createState() => _SyncStatusViewState();
}

class _SyncStatusViewState extends State<SyncStatusView> {
  List<SyncStatus> _logs = [];
  bool _loading = true;
  String? _syncingCity;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final logs = await widget.api.getSyncStatuses();
      setState(() {
        _logs = logs;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _runSync(String city) async {
    setState(() => _syncingCity = city);
    try {
      await widget.api.triggerCitySync(city);
      await _loadStatus();
      widget.onSyncCompleted();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$city 311 sync & DIRE scoring complete.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sync failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _syncingCity = null);
    }
  }

  String _formatTime(DateTime? dt) {
    if (dt == null) return 'Never';
    final local = dt.toLocal();
    final h = local.hour.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    return '${local.month}/${local.day}/${local.year} • $h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off, size: 42, color: colorScheme.error),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 14),
              FilledButton.tonalIcon(
                onPressed: _loadStatus,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadStatus,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
        children: [
          Text(
            'Manual Pipeline Trigger',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: CityPresets.all.map((city) {
              final isSyncing = _syncingCity == city.name;
              return FilledButton.tonalIcon(
                onPressed:
                    _syncingCity != null ? null : () => _runSync(city.name),
                icon: isSyncing
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync, size: 18),
                label: Text(isSyncing ? 'Syncing...' : city.name),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Text(
            'Latest Sync Logs',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          if (_logs.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No sync logs recorded yet.'),
              ),
            )
          else
            ..._logs.map((item) {
              final isOk = item.status.toLowerCase() == 'success' ||
                  item.status.toLowerCase() == 'completed';
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundColor: (isOk ? Colors.green : Colors.orange)
                              .withValues(alpha: 0.16),
                          child: Icon(
                            isOk
                                ? Icons.check_circle_outline
                                : Icons.error_outline,
                            color: isOk ? Colors.green : Colors.orange,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.jobName,
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${item.ticketsSynced} tickets • ${item.bridgesScored} bridges scored',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${item.status} • ${_formatTime(item.runAtUtc)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                              if (item.errorMessage != null &&
                                  item.errorMessage!.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  item.errorMessage!,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colorScheme.error,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}