import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sentispan_app/core/constants/city_escalation_contacts.dart';
import 'package:sentispan_app/models/Geotagged/field_report.dart';
import 'package:sentispan_app/models/map_pin.dart';
import 'package:sentispan_app/services/escalation_service.dart';
import 'package:sentispan_app/services/location_service.dart';
import 'package:sentispan_app/services/pdf_brief_service.dart';
import 'package:sentispan_app/services/sentispan_api_service.dart';

class FieldReportSheet extends StatefulWidget {
  final String cityName;
  final List<MapPin> bridges;
  final double fallbackLat;
  final double fallbackLon;

  const FieldReportSheet({
    super.key,
    required this.cityName,
    required this.bridges,
    required this.fallbackLat,
    required this.fallbackLon,
  });

  @override
  State<FieldReportSheet> createState() => _FieldReportSheetState();
}

class _FieldReportSheetState extends State<FieldReportSheet> {
  final _picker = ImagePicker();
  final _notesController = TextEditingController();
  final _addressController = TextEditingController();
  final _api = SentiSpanApiService();

  static const _hazardTypes = [
    'Bridge Concrete Spalling / Crack',
    'Underpass / Roadway Flooding',
    'Severe Pothole / Cave-In',
    'Clogged Storm Drain / Scour',
    'Guardrail / Expansion Joint Damage',
  ];

  static const _severities = ['Moderate', 'High', 'Critical'];

  String _hazardType = _hazardTypes.first;
  String _severity = 'High';
  String? _photoPath;
  double? _lat;
  double? _lon;
  MapPin? _nearestBridge;
  double? _nearestMiles;
  bool _locating = true;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    _resolveLocation();
  }

  @override
  void dispose() {
    _notesController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _resolveLocation() async {
    double lat = widget.fallbackLat;
    double lon = widget.fallbackLon;

    try {
      final coords = await LocationService.getCurrentLocation();
      if (coords != null) {
        lat = coords.latitude;
        lon = coords.longitude;
      }
    } catch (_) {
      // Fall back to selected city center if GPS is unavailable
    }

    final resolvedAddress = await LocationService.reverseGeocode(
      lat: lat,
      lon: lon,
    );

    MapPin? closest;
    double? bestDist;
    for (final b in widget.bridges) {
      final d = LocationService.distanceMiles(
        lat1: lat,
        lon1: lon,
        lat2: b.latitude,
        lon2: b.longitude,
      );
      if (bestDist == null || d < bestDist) {
        bestDist = d;
        closest = b;
      }
    }

    if (!mounted) return;
    setState(() {
      _lat = lat;
      _lon = lon;
      _nearestBridge = closest;
      _nearestMiles = bestDist;
      _locating = false;
      _addressController.text = resolvedAddress ??
          '${widget.cityName} (${lat.toStringAsFixed(5)}, ${lon.toStringAsFixed(5)})';
    });
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 82,
    );
    if (file != null && mounted) {
      setState(() => _photoPath = file.path);
    }
  }

  Future<void> _exportPdf() async {
    if (_lat == null || _lon == null) return;
    setState(() => _exporting = true);

    try {
      final report = FieldReport(
        city: widget.cityName,
        hazardType: _hazardType,
        severity: _severity,
        notes: _notesController.text,
        latitude: _lat!,
        longitude: _lon!,
        address: _addressController.text.trim(),
        photoPath: _photoPath,
        nearestBridge: _nearestBridge,
        distanceToBridgeMiles: _nearestMiles,
        createdAt: DateTime.now(),
      );

      final refId = EscalationService.buildRefId(report);

      // Generate PDF and save to SQL Server concurrently
      final pdfFuture = PdfBriefService.generateBrief(report);
      final dbFuture = _api
          .submitFieldReport(report: report, refId: refId)
          .catchError((_) => false);

      final pdfFile = await pdfFuture;
      final savedToDb = await dbFuture;
      if (!mounted) return;

      final contact = CityEscalationContacts.forCity(report.city);

      await showModalBottomSheet(
        context: context,
        builder: (sheetCtx) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PDF Brief Ready — Send Escalation',
                  style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      savedToDb
                          ? Icons.cloud_done_outlined
                          : Icons.cloud_off_outlined,
                      size: 16,
                      color: savedToDb
                          ? Colors.green.shade700
                          : Colors.orange.shade800,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      savedToDb
                          ? 'Saved to SentiSpan DB • Ref $refId'
                          : 'PDF ready (DB offline — not synced)',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: savedToDb
                            ? Colors.green.shade700
                            : Colors.orange.shade800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ListTile(
                  leading: const Icon(Icons.mark_email_read_outlined),
                  title: Text('Email ${contact.agencyName}'),
                  subtitle: Text(
                    contact.email.isNotEmpty
                        ? '${contact.email} • PDF attached automatically'
                        : 'Attach PDF in your email app',
                  ),
                  onTap: () async {
                    Navigator.pop(sheetCtx);
                    await EscalationService.emailCity(
                      report: report,
                      pdfFile: pdfFile,
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.public_outlined),
                  title: Text('Submit on ${report.city} 311 Portal'),
                  subtitle: const Text(
                    'Copies address & summary to clipboard, then opens official portal',
                  ),
                  onTap: () async {
                    Navigator.pop(sheetCtx);
                    await EscalationService.openOfficial311Portal(report);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.share_outlined),
                  title: const Text('Share PDF Anywhere'),
                  subtitle: const Text(
                    'WhatsApp, Council office, Slack, or Save to Files',
                  ),
                  onTap: () async {
                    Navigator.pop(sheetCtx);
                    await EscalationService.sharePdfAnywhere(
                      report: report,
                      pdfFile: pdfFile,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );

      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(Icons.assignment_late_outlined, size: 22),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'New Field Escalation Brief',
                      style: TextStyle(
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
              const SizedBox(height: 8),

              // Auto-tagged location & nearest bridge card
              Card(
                margin: EdgeInsets.zero,
                child: ListTile(
                  dense: true,
                  leading: _locating
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(Icons.my_location, color: scheme.primary),
                  title: Text(
                    _locating
                        ? 'Acquiring GPS & nearest bridge...'
                        : _nearestBridge != null
                            ? 'Nearest: ${_nearestBridge!.displayName}'
                            : 'GPS Locked (${widget.cityName})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: _locating
                      ? null
                      : Text(
                          '${_lat!.toStringAsFixed(4)}, ${_lon!.toStringAsFixed(4)}'
                          '${_nearestMiles != null ? ' • ${_nearestMiles!.toStringAsFixed(2)} mi away' : ''}',
                          style: const TextStyle(fontSize: 12),
                        ),
                ),
              ),
              const SizedBox(height: 14),

              TextField(
                controller: _addressController,
                decoration: InputDecoration(
                  labelText: 'Complete Address',
                  prefixIcon: const Icon(Icons.location_on_outlined, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                initialValue: _hazardType,
                decoration: InputDecoration(
                  labelText: 'Hazard Category',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  isDense: true,
                ),
                items: _hazardTypes
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _hazardType = v);
                },
              ),
              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                children: _severities.map((s) {
                  final selected = _severity == s;
                  return ChoiceChip(
                    label: Text(s),
                    selected: selected,
                    onSelected: (_) => setState(() => _severity = s),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),

              if (_photoPath != null)
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(_photoPath!),
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: IconButton.filled(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => setState(() => _photoPath = null),
                      ),
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickPhoto(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_outlined, size: 18),
                        label: const Text('Take Photo'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickPhoto(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined, size: 18),
                        label: const Text('Gallery'),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 12),

              TextField(
                controller: _notesController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Field Notes (optional)',
                  hintText:
                      'Describe visible cracks, water depth, or lane blockage...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: (_locating || _exporting) ? null : _exportPdf,
                  icon: _exporting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.picture_as_pdf_rounded),
                  label: Text(
                    _exporting
                        ? 'Generating PDF...'
                        : 'Generate & Send PDF Brief',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}