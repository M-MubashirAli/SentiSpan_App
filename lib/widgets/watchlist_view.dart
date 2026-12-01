import 'package:material_ui/material_ui.dart';
import 'package:sentispan_app/services/bookmark_service.dart';
import 'package:sentispan_app/utils/risk_helpers.dart';
import '../models/civic_ticket.dart';
import '../models/map_pin.dart';
import '../models/ticket_summary.dart';
import 'days_filter_bar.dart';
import 'ticket_status_grid.dart';

class WatchlistView extends StatefulWidget {
  final List<MapPin> pins;
  final String cityName;
  final TicketSummary? ticketSummary;
  final int? selectedDaysBack;
  final String? selectedBucket;
  final List<CivicTicket> bucketTickets;
  final bool loadingTickets;
  final bool loading;
  final ValueChanged<int?> onSelectDaysBack;
  final ValueChanged<String?> onSelectBucket;
  final ValueChanged<MapPin> onSelectPin;
  final ValueChanged<CivicTicket> onSelectTicket;
  final Future<void> Function() onRefresh;
  final Set<String> savedBridges;
  final Set<String> savedTickets;
  final ValueChanged<MapPin> onToggleBridgeBookmark;
  final ValueChanged<CivicTicket> onToggleTicketBookmark;

  const WatchlistView({
    super.key,
    required this.pins,
    required this.cityName,
    required this.ticketSummary,
    required this.selectedDaysBack,
    required this.selectedBucket,
    required this.bucketTickets,
    required this.loadingTickets,
    required this.loading,
    required this.onSelectDaysBack,
    required this.onSelectBucket,
    required this.onSelectPin,
    required this.onSelectTicket,
    required this.onRefresh,
    required this.savedBridges,
    required this.savedTickets,
    required this.onToggleBridgeBookmark,
    required this.onToggleTicketBookmark,
  });

  @override
  State<WatchlistView> createState() => _WatchlistViewState();
}

class _WatchlistViewState extends State<WatchlistView> {
  final _searchController = TextEditingController();
  String _query = '';
  bool _savedOnly = false;

  @override
  void didUpdateWidget(covariant WatchlistView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cityName != widget.cityName && _query.isNotEmpty) {
      _searchController.clear();
      _query = '';
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.loading && widget.ticketSummary == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final q = _query.trim().toLowerCase();
    final showingBucket = widget.selectedBucket != null;

    final sortedBridges = [...widget.pins]
      ..sort((a, b) {
        final scoreCmp = b.totalRiskScore.compareTo(a.totalRiskScore);
        if (scoreCmp != 0) return scoreCmp;
        return b.nearbyComplaints30Days.compareTo(a.nearbyComplaints30Days);
      });

    final filteredBridges = q.isEmpty
        ? sortedBridges
        : sortedBridges.where((pin) {
            return pin.displayName.toLowerCase().contains(q) ||
                pin.riskLevel.toLowerCase().contains(q);
          }).toList();

    final filteredTickets = q.isEmpty
        ? widget.bucketTickets
        : widget.bucketTickets.where((t) {
            return t.reportType.toLowerCase().contains(q) ||
                t.address.toLowerCase().contains(q) ||
                t.status.toLowerCase().contains(q) ||
                t.reportId.toLowerCase().contains(q) ||
                (t.neighborhood?.toLowerCase().contains(q) ?? false);
          }).toList();

    final visibleBridges = _savedOnly
        ? filteredBridges
            .where((p) =>
                widget.savedBridges.contains(BookmarkService.bridgeKey(p)))
            .toList()
        : filteredBridges;

    final visibleTickets = _savedOnly
        ? filteredTickets
            .where((t) => widget.savedTickets.contains(t.reportId))
            .toList()
        : filteredTickets;

    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 74, 12, 20),
        children: [
          DaysFilterBar(
            selectedDaysBack: widget.selectedDaysBack,
            onChanged: widget.onSelectDaysBack,
          ),
          const SizedBox(height: 10),
          TicketStatusGrid(
            summary: widget.ticketSummary,
            selectedBucket: widget.selectedBucket,
            onSelectBucket: widget.onSelectBucket,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _query = val),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: showingBucket
                  ? 'Search tickets by street, type, or ID...'
                  : 'Search bridges by name or risk...',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
              isDense: true,
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  showingBucket
                      ? '${widget.selectedBucket} Tickets (${visibleTickets.length}) — ${widget.cityName}'
                      : 'Priority Bridges (${visibleBridges.length}) — ${widget.cityName}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              FilterChip(
                avatar: Icon(
                  _savedOnly ? Icons.star : Icons.star_border,
                  size: 16,
                ),
                label: const Text('Saved'),
                selected: _savedOnly,
                onSelected: (v) => setState(() => _savedOnly = v),
              ),
              if (showingBucket) ...[
                const SizedBox(width: 4),
                TextButton.icon(
                  onPressed: () => widget.onSelectBucket(null),
                  icon: const Icon(Icons.close, size: 16),
                  label: const Text('All'),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          if (showingBucket) ...[
            if (widget.loadingTickets)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (visibleTickets.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    _savedOnly
                        ? 'No saved ${widget.selectedBucket} tickets in ${widget.cityName}.'
                        : q.isEmpty
                            ? 'No ${widget.selectedBucket} tickets for ${widget.cityName}.'
                            : 'No matching tickets for "$_query".',
                    style: const TextStyle(color: Colors.black54),
                  ),
                ),
              )
            else
              ...visibleTickets.map((ticket) {
                final isSaved = widget.savedTickets.contains(ticket.reportId);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      onTap: () => widget.onSelectTicket(ticket),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      title: Text(
                        ticket.reportType,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '${ticket.address} • ${ticket.status} • #${ticket.reportId}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                      trailing: IconButton(
                        icon: Icon(
                          isSaved
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: isSaved ? Colors.amber.shade700 : null,
                        ),
                        onPressed: () => widget.onToggleTicketBookmark(ticket),
                      ),
                    ),
                  ),
                );
              }),
          ] else if (visibleBridges.isEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  _savedOnly
                      ? 'No saved bridges in ${widget.cityName}.'
                      : q.isEmpty
                          ? 'No bridges match this filter in ${widget.cityName}.'
                          : 'No matching bridges for "$_query".',
                  style: const TextStyle(color: Colors.black54),
                ),
              ),
            ),
          ] else ...[
            ...visibleBridges.map((pin) {
              final color = RiskHelpers.colorForLevel(pin.riskLevel);
              final isSaved = widget.savedBridges
                  .contains(BookmarkService.bridgeKey(pin));
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    leading: CircleAvatar(
                      radius: 22,
                      backgroundColor: color.withValues(alpha: 0.16),
                      child: Text(
                        '${pin.totalRiskScore}',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    title: Text(
                      pin.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '${pin.riskLevel} Risk • ${pin.nearbyComplaints30Days} reports (30d)',
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    ),
                    trailing: IconButton(
                      icon: Icon(
                        isSaved
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: isSaved ? Colors.amber.shade700 : null,
                      ),
                      onPressed: () => widget.onToggleBridgeBookmark(pin),
                    ),
                    onTap: () => widget.onSelectPin(pin),
                  ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}