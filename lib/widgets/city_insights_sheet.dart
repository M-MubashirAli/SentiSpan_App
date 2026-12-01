import 'package:material_ui/material_ui.dart';
import '../models/city_analytics.dart';
import '../services/sentispan_api_service.dart';

class CityInsightsSheet extends StatefulWidget {
  final SentiSpanApiService api;
  final String cityName;
  final int? daysBack;

  const CityInsightsSheet({
    super.key,
    required this.api,
    required this.cityName,
    required this.daysBack,
  });

  @override
  State<CityInsightsSheet> createState() => _CityInsightsSheetState();
}

class _CityInsightsSheetState extends State<CityInsightsSheet> {
  late Future<CityAnalytics> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.api.getCityAnalytics(
      city: widget.cityName,
      daysBack: widget.daysBack,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final windowLabel =
        widget.daysBack == null ? 'All Time' : 'Last ${widget.daysBack}d';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: FutureBuilder<CityAnalytics>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 220,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snap.hasError || !snap.hasData) {
              return SizedBox(
                height: 160,
                child: Center(
                  child: Text('Could not load insights: ${snap.error}'),
                ),
              );
            }

            final data = snap.data!;
            final maxTypeCount = data.topReportTypes.isEmpty
                ? 1
                : data.topReportTypes.first.count;

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.insights_rounded, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${widget.cityName} Insights ($windowLabel)',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _kpiCard(
                          context,
                          label: 'Resolution Rate',
                          value: '${data.resolutionRate.toStringAsFixed(1)}%',
                          sub: '${data.completedTickets} / ${data.totalTickets}',
                          color: Colors.green.shade700,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _kpiCard(
                          context,
                          label: 'Oldest Open',
                          value: '${data.oldestOpenDays}d',
                          sub: 'Unresolved age',
                          color: Colors.deepOrange.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Top 5 Complaint Types',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...data.topReportTypes.map((item) {
                    final ratio =
                        maxTypeCount > 0 ? item.count / maxTypeCount : 0.0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.reportType,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                '${item.count}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 7,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 10),
                  Text(
                    '3-City Comparison',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...data.cityComparison.map(
                    (c) => Card(
                      margin: const EdgeInsets.only(bottom: 6),
                      child: ListTile(
                        dense: true,
                        title: Text(
                          c.city,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text('${c.totalTickets} tickets'),
                        trailing: Text(
                          '${c.resolutionRate.toStringAsFixed(0)}% resolved',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _kpiCard(
    BuildContext context, {
    required String label,
    required String value,
    required String sub,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(sub, style: const TextStyle(fontSize: 11.5)),
          ],
        ),
      ),
    );
  }
}