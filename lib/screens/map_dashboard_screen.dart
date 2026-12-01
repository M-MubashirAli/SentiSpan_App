import 'package:maplibre/maplibre.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sentispan_app/models/civic_ticket.dart';
import 'package:sentispan_app/models/ticket_summary.dart';
import 'package:sentispan_app/models/weather/city_hazard_status.dart';
import 'package:sentispan_app/services/Houston/houston_api_service.dart';
import 'package:sentispan_app/services/bookmark_service.dart';
import 'package:sentispan_app/services/location_service.dart';
import 'package:sentispan_app/widgets/Geotagged/field_report_sheet.dart';
import 'package:sentispan_app/widgets/Houston/houston_risk_badge.dart';
import 'package:sentispan_app/widgets/city_insights_sheet.dart';
import 'package:sentispan_app/widgets/map_layer_toggle.dart';
import 'package:sentispan_app/widgets/ticket_detail_sheet.dart';
import 'package:sentispan_app/widgets/weather/hazard_alert_banner.dart';
import 'package:sentispan_app/widgets/weather/hazard_brief_sheet.dart';
import '../core/constants/city_presets.dart';
import '../models/map_pin.dart';
import '../services/sentispan_api_service.dart';
import '../widgets/bridge_detail_sheet.dart';
import '../widgets/risk_filter_bar.dart';
import '../widgets/risk_marker_badge.dart';
import '../widgets/sync_status_view.dart';
import '../widgets/watchlist_view.dart';

class MapDashboardScreen extends StatefulWidget {
  const MapDashboardScreen({super.key});

  @override
  State<MapDashboardScreen> createState() => _MapDashboardScreenState();
}

class _MapDashboardScreenState extends State<MapDashboardScreen> {
  final _api = SentiSpanApiService();
  final _bookmarks = BookmarkService();
  MapController? _mapController;

  int _currentTab = 0;
  CityPreset _selectedCity = CityPresets.all.first;
  List<MapPin> _pins = [];
  String _selectedFilter = 'All';
  bool _loading = true;
  String? _error;

  TicketSummary? _ticketSummary;
  String? _selectedBucket;
  List<CivicTicket> _bucketTickets = [];
  bool _loadingTickets = false;
  int? _selectedDaysBack = 30;
  CivicTicket? _focusedTicket;

  MapLayerMode _layerMode = MapLayerMode.bridges;
  List<CivicTicket> _mapTickets = [];
  bool _loadingMapTickets = false;

  Set<String> _savedBridges = {};
  Set<String> _savedTickets = {};

  UserCoords? _userCoords;
  bool _nearMeActive = false;
  double _radiusMiles = 5.0;
  bool _locating = false;

  // 0 = Auto (Liberty/Dark), 1 = Clean (Positron), 2 = Dark
  int _mapStyleMode = 0;

  CityHazardStatus? _hazardStatus;

  // Houston live data (change URL to ApiConfig.baseUrl if you have one)
  final _houstonApi = HoustonApiService('https://sentispan.runasp.net');
  JsonMap? _houstonRisk;
  JsonList _bayouGages = [];
  bool _loadingHouston = false;
  bool _showBayouGages = true;

  bool get _isHouston => _selectedCity.name.toLowerCase() == 'houston';

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
    _loadCity(_selectedCity, moveCamera: false);
  }

  List<MapPin> get _filteredPins {
    if (_selectedFilter == 'All' || _selectedFilter.isEmpty) return _pins;
    return _pins
        .where((p) => p.riskLevel.toLowerCase() == _selectedFilter.toLowerCase())
        .toList();
  }

  int _countByLevel(String level) => _pins
      .where((p) => p.riskLevel.toLowerCase() == level.toLowerCase())
      .length;

  Future<void> _toggleNearMe() async {
    if (_nearMeActive) {
      setState(() => _nearMeActive = false);
      return;
    }

    setState(() {
      _locating = true;
      _error = null;
    });

    try {
      final coords = await LocationService.getCurrentLocation();
      if (!mounted) return;

      if (coords == null) {
        setState(() => _locating = false);
        return;
      }

      setState(() {
        _userCoords = coords;
        _nearMeActive = true;
        _locating = false;
        _currentTab = 0;
      });

      await _mapController?.animateCamera(
        CameraUpdate.position(
          center: Geographic(lon: coords.longitude, lat: coords.latitude),
          zoom: 12.5,
        ),
      );

      if (_layerMode != MapLayerMode.bridges && _mapTickets.isEmpty) {
        _loadMapTickets();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _locating = false;
      });
    }
  }

  Future<CityHazardStatus?> _fetchHazardStatusSafely(CityPreset city) async {
    try {
      return await _api.getCityHazardStatus(
        city: city.name,
        lat: city.center.lat,
        lon: city.center.lon,
      );
    } catch (_) {
      return null;
    }
  }
Future<void> _loadHoustonData() async {
    if (!_isHouston) return;
    setState(() => _loadingHouston = true);
    try {
      final results = await Future.wait<dynamic>([
        _houstonApi.fetchRiskIndex(),
        _houstonApi.fetchBayouGages(),
      ]);
      if (!mounted || !_isHouston) return;
      setState(() {
        _houstonRisk = results[0] as JsonMap;
        _bayouGages = results[1] as JsonList;
      });
    } catch (e) {
      debugPrint('Houston data error: $e');
    } finally {
      if (mounted) setState(() => _loadingHouston = false);
    }
  }

  List<Marker> _buildBayouMarkers(BuildContext context) {
    if (!_isHouston || !_showBayouGages) return [];

    final visibleGages = _nearMeActive
        ? _bayouGages.where((g) {
            final lat = ((g['Latitude'] ?? g['latitude']) as num?)?.toDouble();
            final lon = ((g['Longitude'] ?? g['longitude']) as num?)?.toDouble();
            return _isWithinRadius(lat, lon);
          }).toList()
        : _bayouGages;

    return visibleGages.map((g) {
      final lat = ((g['Latitude'] ?? g['latitude']) as num).toDouble();
      final lon = ((g['Longitude'] ?? g['longitude']) as num).toDouble();
      final name = (g['Name'] ?? g['name'] ?? 'Bayou Gage').toString();
      final status =
          (g['ChannelStatus'] ?? g['channelStatus'] ?? 'Normal').toString();
      final height = g['GageHeightFt'] ?? g['gageHeightFt'];
      final rain = g['RainfallInches'] ?? g['rainfallInches'] ?? 0;

      final pinColor = status == 'Flooding Likely'
          ? Colors.redAccent
          : status == 'Elevated'
              ? Colors.orangeAccent
              : Colors.lightBlueAccent;

      return Marker(
        size: const Size(28, 28),
        point: Geographic(lon: lon, lat: lat),
        child: GestureDetector(
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '$name • $status • Height: ${height ?? 'N/A'} ft • Rain: $rain in',
                ),
                duration: const Duration(seconds: 4),
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: pinColor.withValues(alpha: 0.92),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.5),
              boxShadow: const [
                BoxShadow(blurRadius: 4, color: Colors.black26),
              ],
            ),
            child: const Icon(Icons.water_drop, size: 14, color: Colors.white),
          ),
        ),
      );
    }).toList();
  }
  bool _isWithinRadius(double? lat, double? lon) {
    if (!_nearMeActive || _userCoords == null || lat == null || lon == null) {
      return true;
    }
    return LocationService.distanceMiles(
          lat1: _userCoords!.latitude,
          lon1: _userCoords!.longitude,
          lat2: lat,
          lon2: lon,
        ) <=
        _radiusMiles;
  }

  Future<void> _loadBookmarks() async {
    final bridges = await _bookmarks.loadSavedBridges();
    final tickets = await _bookmarks.loadSavedTickets();
    if (!mounted) return;
    setState(() {
      _savedBridges = bridges;
      _savedTickets = tickets;
    });
  }

  Future<void> _toggleBridgeBookmark(MapPin pin) async {
    final updated = await _bookmarks.toggleBridge(pin, _savedBridges);
    if (!mounted) return;
    setState(() => _savedBridges = updated);
  }

  Future<void> _toggleTicketBookmark(CivicTicket ticket) async {
    final updated = await _bookmarks.toggleTicket(ticket, _savedTickets);
    if (!mounted) return;
    setState(() => _savedTickets = updated);
  }

 Future<void> _loadCity(CityPreset city, {bool moveCamera = true}) async {
    setState(() {
      _focusedTicket = null;
      _nearMeActive = false;
      _mapTickets = [];
      _hazardStatus = null;
      _selectedCity = city;
      _selectedFilter = 'All';
      _selectedBucket = null;
      _bucketTickets = [];
      _loadingTickets = false;
      _loading = true;
      _error = null;
    });

    if (moveCamera && _mapController != null) {
      await _mapController!.animateCamera(
        CameraUpdate.position(center: city.center, zoom: 11.5),
      );
    }

    try {
     final results = await Future.wait<dynamic>([
        _api.getMapPins(stateAbbr: city.stateAbbr, minScore: 35),
        _api.getTicketSummary(city: city.name, daysBack: _selectedDaysBack),
        _fetchHazardStatusSafely(city),
      ]);
     

      if (!mounted || _selectedCity != city) return;

      setState(() {
        _pins = results[0] as List<MapPin>;
        _ticketSummary = results[1] as TicketSummary;
        _hazardStatus = results[2] as CityHazardStatus?;
        _loading = false;
      });

      if (_layerMode != MapLayerMode.bridges) {
        _loadMapTickets();
      }
      if (city.name.toLowerCase() == 'houston') {
        _loadHoustonData();
      } else {
        setState(() {
          _houstonRisk = null;
          _bayouGages = [];
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _openTicketSheet(CivicTicket ticket) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => TicketDetailSheet(
        ticket: ticket,
        onViewOnMap: (ticket.latitude != null && ticket.longitude != null)
            ? () => _focusTicketOnMap(ticket)
            : null,
      ),
    );
  }

  Future<void> _loadMapTickets() async {
    final requestedCity = _selectedCity;
    final requestedDays = _selectedDaysBack;
    setState(() => _loadingMapTickets = true);

    try {
      final list = await _api.getTicketsByBucket(
        city: requestedCity.name,
        daysBack: requestedDays,
        limit: 150,
      );
      if (!mounted ||
          _selectedCity != requestedCity ||
          _selectedDaysBack != requestedDays) {
        return;
      }
      setState(() {
        _mapTickets = list
            .where((t) => t.latitude != null && t.longitude != null)
            .toList();
        _loadingMapTickets = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loadingMapTickets = false;
      });
    }
  }

  void _onLayerModeChanged(MapLayerMode mode) {
    if (_layerMode == mode) return;
    setState(() => _layerMode = mode);
    if (mode != MapLayerMode.bridges && _mapTickets.isEmpty) {
      _loadMapTickets();
    }
  }

  Color _ticketPinColor(String bucket) {
    switch (bucket.toLowerCase()) {
      case 'completed':
        return Colors.green.shade700;
      case 'pending':
        return Colors.amber.shade800;
      case 'not responded':
        return Colors.red.shade700;
      default:
        return Colors.blue.shade700;
    }
  }

  void _focusTicketOnMap(CivicTicket ticket) {
    if (ticket.latitude == null || ticket.longitude == null) return;
    setState(() {
      _focusedTicket = ticket;
      _currentTab = 0;
    });
    _mapController?.animateCamera(
      CameraUpdate.position(
        center: Geographic(lon: ticket.longitude!, lat: ticket.latitude!),
        zoom: 16.5,
      ),
    );
  }

  Future<void> _onSelectDaysBack(int? daysBack) async {
    setState(() {
      _selectedDaysBack = daysBack;
      _mapTickets = [];
      _error = null;
      if (_selectedBucket != null) {
        _loadingTickets = true;
      }
    });

    try {
      final summaryFuture = _api.getTicketSummary(
        city: _selectedCity.name,
        daysBack: daysBack,
      );
      final ticketsFuture = _selectedBucket != null
          ? _api.getTicketsByBucket(
              city: _selectedCity.name,
              bucket: _selectedBucket,
              daysBack: daysBack,
            )
          : Future.value(<CivicTicket>[]);

      final results = await Future.wait([summaryFuture, ticketsFuture]);
      if (!mounted || _selectedDaysBack != daysBack) return;

      setState(() {
        _ticketSummary = results[0] as TicketSummary;
        if (_selectedBucket != null) {
          _bucketTickets = results[1] as List<CivicTicket>;
          _loadingTickets = false;
        }
      });

      if (_layerMode != MapLayerMode.bridges) {
        _loadMapTickets();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loadingTickets = false;
      });
    }
  }

  Future<void> _onSelectBucket(String? bucket) async {
    setState(() {
      _selectedBucket = bucket;
      _selectedFilter = bucket != null ? '' : 'All';
      _bucketTickets = [];
      _loadingTickets = bucket != null;
      _error = null;
    });

    if (bucket == null) return;

    try {
      final tickets = await _api.getTicketsByBucket(
        city: _selectedCity.name,
        bucket: bucket,
        daysBack: _selectedDaysBack,
      );
      if (!mounted || _selectedBucket != bucket) return;

      setState(() {
        _bucketTickets = tickets;
        _loadingTickets = false;
      });
    } catch (e) {
      if (!mounted || _selectedBucket != bucket) return;
      setState(() {
        _error = e.toString();
        _loadingTickets = false;
      });
    }
  }

  void _openBridgeSheet(MapPin pin) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => BridgeDetailSheet(pin: pin, api: _api),
    );
  }

  void _focusBridgeOnMap(MapPin pin) {
    setState(() => _currentTab = 0);
    _mapController?.animateCamera(
      CameraUpdate.position(
        center: Geographic(lon: pin.longitude, lat: pin.latitude),
        zoom: 16.5,
      ),
    );
    _openBridgeSheet(pin);
  }

  String _resolveStyleUrl(bool isDark) {
    if (_mapStyleMode == 1) {
      return 'https://tiles.openfreemap.org/styles/positron';
    }
    if (_mapStyleMode == 2) {
      return 'https://tiles.openfreemap.org/styles/dark';
    }
    return isDark
        ? 'https://tiles.openfreemap.org/styles/dark'
        : 'https://tiles.openfreemap.org/styles/liberty';
  }

  @override
  Widget build(BuildContext context) {

    final hazardStatus = _hazardStatus;
    final basePins = _filteredPins;
    final visiblePins = _nearMeActive
        ? basePins
            .where((p) => _isWithinRadius(p.latitude, p.longitude))
            .toList()
        : basePins;

    final visibleMapTickets = _nearMeActive
        ? _mapTickets
            .where((t) => _isWithinRadius(t.latitude, t.longitude))
            .toList()
        : _mapTickets;

    final visibleBucketTickets = _nearMeActive
        ? _bucketTickets
            .where((t) => _isWithinRadius(t.latitude, t.longitude))
            .toList()
        : _bucketTickets;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final styleUrl = _resolveStyleUrl(isDark);

    return Scaffold(
      extendBodyBehindAppBar: _currentTab == 0,
      appBar: AppBar(
        backgroundColor: _currentTab == 0
            ? colorScheme.surface.withValues(alpha: 0.90)
            : colorScheme.surface,
        title: const Row(
          children: [
            Icon(Icons.radar, size: 22),
            SizedBox(width: 8),
            Text('SentiSpan', style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'City Insights',
            icon: const Icon(Icons.insights_rounded),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => CityInsightsSheet(
                  api: _api,
                  cityName: _selectedCity.name,
                  daysBack: _selectedDaysBack,
                ),
              );
            },
          ),
          IconButton(
  tooltip: 'Report Hazard (PDF Brief)',
  icon: const Icon(Icons.add_a_photo_outlined),
  onPressed: () {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => FieldReportSheet(
        cityName: _selectedCity.name,
        bridges: _pins,
        fallbackLat: _selectedCity.center.lat,
        fallbackLon: _selectedCity.center.lon, 
      ),
    );
  },
),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(20),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<CityPreset>(
                value: _selectedCity,
                isDense: true,
                borderRadius: BorderRadius.circular(14),
                items: CityPresets.all
                    .map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text(
                          c.name,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (c) {
                  if (c != null) _loadCity(c);
                },
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Stack(
        children: [
          IndexedStack(
            index: _currentTab,
            children: [
              MapLibreMap(
                key: ValueKey('map_style_$_mapStyleMode'),
                options: MapOptions(
                  initCamera: CameraUpdate.position(
                    center: _nearMeActive && _userCoords != null
                        ? Geographic(
                            lon: _userCoords!.longitude,
                            lat: _userCoords!.latitude,
                          )
                        : _selectedCity.center,
                    zoom: _nearMeActive ? 12.5 : 11.5,
                  ),
                  style: MapStyle.url(styleUrl),
                  minZoom: 3,
                  maxZoom: 20,
                ),
                onMapCreated: (controller) => _mapController = controller,
                children: [
                  WidgetLayer(
                    key: ValueKey(
                      '${_layerMode.name}_${visiblePins.length}_${visibleMapTickets.length}_${_focusedTicket?.reportId ?? 'none'}_${_nearMeActive}_$_radiusMiles',
                    ),
                    allowInteraction: true,
                    markers: [
                      
                      if (_nearMeActive && _userCoords != null)
                        Marker(
                          
                          point: Geographic(
                            lon: _userCoords!.longitude,
                            lat: _userCoords!.latitude,
                          ),
                          size: const Size(24, 24),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.blueAccent,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: const [
                                BoxShadow(
                                  blurRadius: 8,
                                  color: Colors.blueAccent,
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (_layerMode != MapLayerMode.tickets)
                        ...visiblePins.map(
                          (pin) => Marker(
                            point: Geographic(
                              lon: pin.longitude,
                              lat: pin.latitude,
                            ),
                            size: const Size(46, 46),
                            child: RiskMarkerBadge(
                              pin: pin,
                              onTap: () => _openBridgeSheet(pin),
                            ),
                          ),
                        ),
                      if (_layerMode != MapLayerMode.bridges)
                        ...visibleMapTickets.map(
                          (ticket) => Marker(
                            point: Geographic(
                              lon: ticket.longitude!,
                              lat: ticket.latitude!,
                            ),
                            size: const Size(26, 26),
                            child: GestureDetector(
                              onTap: () => _openTicketSheet(ticket),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: _ticketPinColor(ticket.bucket),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      blurRadius: 3,
                                      color: Colors.black26,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.circle,
                                  color: Colors.white70,
                                  size: 8,
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (_focusedTicket != null &&
                          _focusedTicket!.latitude != null &&
                          _focusedTicket!.longitude != null)
                        Marker(
                          point: Geographic(
                            lon: _focusedTicket!.longitude!,
                            lat: _focusedTicket!.latitude!,
                          ),
                          size: const Size(44, 44),
                          child: GestureDetector(
                            onTap: () => _openTicketSheet(_focusedTicket!),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.deepPurple,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2.5,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    blurRadius: 6,
                                    color: Colors.black38,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.report_problem_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                          ),
                        ),

                        ..._buildBayouMarkers(context),
                    ],
                  ),
                  const SourceAttribution(),
                ],
              ),
              WatchlistView(
                savedBridges: _savedBridges,
                savedTickets: _savedTickets,
                onToggleBridgeBookmark: _toggleBridgeBookmark,
                onToggleTicketBookmark: _toggleTicketBookmark,
                pins: visiblePins,
                cityName: _selectedCity.name,
                ticketSummary: _ticketSummary,
                selectedDaysBack: _selectedDaysBack,
                selectedBucket: _selectedBucket,
                bucketTickets: visibleBucketTickets,
                loadingTickets: _loadingTickets,
                loading: _loading,
                onSelectDaysBack: _onSelectDaysBack,
                onSelectBucket: _onSelectBucket,
                onSelectPin: _focusBridgeOnMap,
                onSelectTicket: _openTicketSheet,
                onRefresh: () => _loadCity(_selectedCity, moveCamera: false),
              ),
              SyncStatusView(
                api: _api,
                onSyncCompleted: () =>
                    _loadCity(_selectedCity, moveCamera: false),
              ),
            ],
          ),
          if (_currentTab != 2)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_currentTab == 0 && _hazardStatus != null) ...[
  const SizedBox(height: 6),

],
                    RiskFilterBar(
                      selectedFilter: _selectedFilter,
                      totalCount: _pins.length,
                      criticalCount: _countByLevel('Critical'),
                      highCount: _countByLevel('High'),
                      moderateCount: _countByLevel('Moderate'),
                      onFilterChanged: (filter) {
                        setState(() {
                          _selectedFilter = filter;
                          _selectedBucket = null;
                          _bucketTickets = [];
                          _loadingTickets = false;
                        });
                      },
                    ),

             if (_currentTab == 0 && hazardStatus != null) ...[
  const SizedBox(height: 6),
  HazardAlertBanner(
    status: hazardStatus,
    onTap: () => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => HazardBriefSheet(status: hazardStatus),
    ),
  ),
  if (_currentTab == 0 && _isHouston) ...[
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: HoustonRiskBadge(
                                riskData: _houstonRisk,
                                isLoading: _loadingHouston,
                                onRefresh: _loadHoustonData,
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilterChip(
                              avatar: const Icon(Icons.water_drop, size: 15),
                              label: Text('${_bayouGages.length}'),
                              tooltip: 'Toggle Bayou Gages',
                              selected: _showBayouGages,
                              onSelected: (val) =>
                                  setState(() => _showBayouGages = val),
                              selectedColor:
                                  Colors.lightBlueAccent.withValues(alpha: 0.25),
                            ),
                          ],
                        ),
                      ),
                    ],
],
                    if (_currentTab == 0 && _nearMeActive)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Material(
                          elevation: 2,
                          borderRadius: BorderRadius.circular(20),
                          color: colorScheme.primaryContainer
                              .withValues(alpha: 0.94),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.near_me,
                                  size: 14,
                                  color: colorScheme.onPrimaryContainer,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Within ${_radiusMiles.toStringAsFixed(0)} mi • ${visiblePins.length} bridges',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: colorScheme.onPrimaryContainer,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                GestureDetector(
                                  onTap: () =>
                                      setState(() => _nearMeActive = false),
                                  child: Icon(
                                    Icons.close,
                                    size: 15,
                                    color: colorScheme.onPrimaryContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          if (_currentTab == 0 && _layerMode != MapLayerMode.bridges)
            Positioned(
              left: 14,
              bottom: _focusedTicket != null ? 116 : 68,
              child: Material(
                elevation: 2,
                borderRadius: BorderRadius.circular(16),
                color: colorScheme.surface.withValues(alpha: 0.92),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _legendDot(Colors.blue.shade700, 'Active'),
                      const SizedBox(width: 8),
                      _legendDot(Colors.amber.shade800, 'Pending'),
                      const SizedBox(width: 8),
                      _legendDot(Colors.green.shade700, 'Done'),
                      const SizedBox(width: 8),
                      _legendDot(Colors.red.shade700, 'Overdue'),
                    ],
                  ),
                ),
              ),
            ),
          if (_currentTab == 0 && _focusedTicket != null)
            Positioned(
              left: 14,
              right: 76,
              bottom: 68,
              child: Align(
                alignment: Alignment.bottomLeft,
                child: InputChip(
                  avatar: const Icon(Icons.report_problem_rounded, size: 16),
                  label: Text(
                    _focusedTicket!.reportType,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onPressed: () => _openTicketSheet(_focusedTicket!),
                  onDeleted: () => setState(() => _focusedTicket = null),
                ),
              ),
            ),
          if (_currentTab == 0)
            Positioned(
              left: 14,
              bottom: 18,
              child: MapLayerToggle(
                mode: _layerMode,
                bridgeCount: visiblePins.length,
                ticketCount: visibleMapTickets.length,
                loadingTickets: _loadingMapTickets,
                onChanged: _onLayerModeChanged,
              ),
            ),
          if (_currentTab == 0)
            Positioned(
              right: 14,
              bottom: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_nearMeActive)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ActionChip(
                        avatar: const Icon(Icons.radar, size: 16),
                        label: Text('${_radiusMiles.toStringAsFixed(0)} mi'),
                        onPressed: () {
                          setState(() {
                            _radiusMiles = _radiusMiles == 5.0
                                ? 10.0
                                : (_radiusMiles == 10.0 ? 25.0 : 5.0);
                          });
                        },
                      ),
                    ),
                  FloatingActionButton.small(
                    heroTag: 'map_style_btn',
                    onPressed: () => setState(
                      () => _mapStyleMode = (_mapStyleMode + 1) % 3,
                    ),
                    tooltip: 'Switch Map Theme',
                    child: Icon(
                      _mapStyleMode == 2
                          ? Icons.dark_mode
                          : (_mapStyleMode == 1
                              ? Icons.map_outlined
                              : Icons.layers_outlined),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FloatingActionButton.small(
                    heroTag: 'near_me_btn',
                    onPressed: _locating ? null : _toggleNearMe,
                    tooltip: 'Near Me',
                    child: _locating
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            _nearMeActive
                                ? Icons.near_me
                                : Icons.near_me_outlined,
                          ),
                  ),
                  const SizedBox(height: 8),
                  FloatingActionButton.small(
                    heroTag: 'recenter_btn',
                    onPressed: () {
                      final target = _nearMeActive && _userCoords != null
                          ? Geographic(
                              lon: _userCoords!.longitude,
                              lat: _userCoords!.latitude,
                            )
                          : _selectedCity.center;
                      _mapController?.animateCamera(
                        CameraUpdate.position(
                          center: target,
                          zoom: _nearMeActive ? 12.5 : 11.5,
                        ),
                      );
                    },
                    tooltip: 'Recenter',
                    child: const Icon(Icons.my_location),
                  ),
                ],
              ),
            ),
          if (_loading && _currentTab == 0)
            const Positioned(
              top: 130,
              left: 0,
              right: 0,
              child: Center(child: CircularProgressIndicator()),
            ),
          if (_error != null)
            Positioned(
              bottom: 74,
              left: 16,
              right: 16,
              child: Material(
                color: Colors.red.shade700,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _error!,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 18,
                        ),
                        onPressed: () => setState(() => _error = null),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentTab,
        onDestinationSelected: (i) => setState(() => _currentTab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Map',
          ),
          NavigationDestination(
            icon: Icon(Icons.warning_amber_outlined),
            selectedIcon: Icon(Icons.warning_amber),
            label: 'Watchlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.sync_outlined),
            selectedIcon: Icon(Icons.sync),
            label: 'Sync',
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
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