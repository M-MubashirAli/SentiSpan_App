import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:sentispan_app/models/Geotagged/field_report.dart';
import 'package:share_plus/share_plus.dart';

class PdfBriefService {
  static final _navy = PdfColor.fromHex('#0B192C');
  static final _cyan = PdfColor.fromHex('#00D1FF');
  static final _slateBorder = PdfColor.fromHex('#D0D7DE');
  static final _softBg = PdfColor.fromHex('#F4F6F9');
  static final _linkBlue = PdfColor.fromHex('#0B57D0');

  static Future<pw.MemoryImage?> _loadLogo() async {
    try {
      final data = await rootBundle.load('assets/images/sentispan_logo.png');
      return pw.MemoryImage(data.buffer.asUint8List());
    } catch (_) {
      return null;
    }
  }

  static String _buildCaseId(FieldReport report) {
    final cityCode = report.city
        .replaceAll(' ', '')
        .toUpperCase()
        .padRight(3, 'X')
        .substring(0, 3);
    final dt = report.createdAt.toUtc();
    final ymd =
        '${dt.year}${dt.month.toString().padLeft(2, '0')}${dt.day.toString().padLeft(2, '0')}';
    final suffix = (dt.millisecondsSinceEpoch % 10000).toString().padLeft(4, '0');
    return 'SS-$cityCode-$ymd-$suffix';
  }

  static String _routingDepartment(String hazardType) {
    final lower = hazardType.toLowerCase();
    if (lower.contains('bridge') || lower.contains('guardrail') || lower.contains('spalling')) {
      return 'Bridge & Structural Maintenance Division';
    }
    if (lower.contains('flood') || lower.contains('drain') || lower.contains('scour')) {
      return 'Stormwater, Drainage & Flood Control';
    }
    return 'Public Works - Street & Roadway Operations';
  }

  static String _slaWindow(String severity) {
    switch (severity.toLowerCase()) {
      case 'critical':
        return 'Immediate Dispatch (< 4 Hours)';
      case 'high':
        return 'Priority Inspection (< 24 Hours)';
      default:
        return 'Scheduled Review (< 72 Hours)';
    }
  }

  static PdfColor _severityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'critical':
        return PdfColors.red700;
      case 'high':
        return PdfColors.deepOrange700;
      default:
        return PdfColors.amber800;
    }
  }

  static Future<File> generateBrief(FieldReport report) async {
    final doc = pw.Document(
      title: 'SentiSpan Field Escalation Brief - ${report.city}',
      author: 'SentiSpan Civic Infrastructure Engine',
    );

    final logoImage = await _loadLogo();

    pw.MemoryImage? photoImage;
    if (report.photoPath != null && File(report.photoPath!).existsSync()) {
      final bytes = await File(report.photoPath!).readAsBytes();
      photoImage = pw.MemoryImage(bytes);
    }

    final caseId = _buildCaseId(report);
    final localTime = report.createdAt.toLocal().toString().substring(0, 16);
    final utcTime = '${report.createdAt.toUtc().toIso8601String().substring(0, 19)}Z';
    final coordsText =
        '${report.latitude.toStringAsFixed(5)}, ${report.longitude.toStringAsFixed(5)}';
    final mapsPinUrl =
        'https://www.google.com/maps/search/?api=1&query=${report.latitude},${report.longitude}';
    final mapsDirUrl =
        'https://www.google.com/maps/dir/?api=1&destination=${report.latitude},${report.longitude}';
    final sevColor = _severityColor(report.severity);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.fromLTRB(28, 26, 28, 28),
        footer: (context) => pw.Column(
          children: [
            pw.Divider(color: _slateBorder, thickness: 0.7),
            pw.SizedBox(height: 4),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'SentiSpan Civic Infrastructure Engine | Case $caseId | Public Works Escalation Copy',
                  style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
                ),
                pw.Text(
                  'Page ${context.pageNumber} of ${context.pagesCount}',
                  style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
                ),
              ],
            ),
          ],
        ),
        build: (context) => [
          // 1. Branded Header (Logo Left + Multi-line Heading + Severity Badge)
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: _navy,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                if (logoImage != null) ...[
                  pw.ClipRRect(
                    horizontalRadius: 8,
                    verticalRadius: 8,
                    child: pw.Image(
                      logoImage,
                      width: 48,
                      height: 48,
                      fit: pw.BoxFit.cover,
                    ),
                  ),
                  pw.SizedBox(width: 12),
                ],
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'SENTISPAN',
                        style: pw.TextStyle(
                          color: _cyan,
                          fontSize: 9.5,
                          fontWeight: pw.FontWeight.bold,
                          letterSpacing: 1.4,
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        'FIELD ESCALATION BRIEF',
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        '${report.city} Infrastructure & 311 Hazard Report',
                        style: const pw.TextStyle(
                          color: PdfColors.grey300,
                          fontSize: 9.5,
                        ),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(width: 10),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: pw.BoxDecoration(
                        color: sevColor,
                        borderRadius: pw.BorderRadius.circular(5),
                      ),
                      child: pw.Text(
                        '${report.severity.toUpperCase()} PRIORITY',
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 9,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.SizedBox(height: 5),
                    pw.Text(
                      'REF: $caseId',
                      style: const pw.TextStyle(
                        color: PdfColors.grey300,
                        fontSize: 8.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 12),

          // 2. Mandatory Escalation & Routing Strip
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: pw.BoxDecoration(
              color: _softBg,
              borderRadius: pw.BorderRadius.circular(6),
              border: pw.Border.all(color: _slateBorder, width: 0.8),
            ),
            child: pw.Row(
              children: [
                pw.Expanded(
                  child: _miniStat('Recommended Routing', _routingDepartment(report.hazardType)),
                ),
                pw.SizedBox(width: 12),
                pw.Expanded(
                  child: _miniStat('Target Response SLA', _slaWindow(report.severity)),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 14),

          // 3. Incident & Geolocation Section
          _sectionTitle('1. Incident & Geolocation Details'),
          pw.SizedBox(height: 6),
          pw.Table(
            border: pw.TableBorder.all(color: _slateBorder, width: 0.7),
            columnWidths: const {
              0: pw.FlexColumnWidth(2.1),
              1: pw.FlexColumnWidth(4.5),
            },
            children: [
              _row('Case Reference ID', caseId),
              _row('Hazard Classification', report.hazardType),
              _row('Jurisdiction / City', report.city),
              _row('Reported Timestamp', '$localTime (Local)  |  $utcTime'),
              _linkRow(
                label: 'GPS Coordinates (WGS84)',
                linkText: '$coordsText  [Click to Open Google Maps]',
                url: mapsPinUrl,
                secondaryLinkText: 'Get Turn-by-Turn Directions',
                secondaryUrl: mapsDirUrl,
              ),
              _row(
                'Evidence Verification',
                photoImage != null
                    ? 'Geotagged photo attached & coordinates captured via device GPS'
                    : 'Coordinates captured via device GPS (no photo attached)',
              ),
            ],
          ),

          // 4. Nearest NBI Bridge Correlation (Mandatory for Infrastructure Risk)
          if (report.nearestBridge != null) ...[
            pw.SizedBox(height: 14),
            _sectionTitle('2. Linked National Bridge Inventory (NBI) Asset'),
            pw.SizedBox(height: 6),
            pw.Table(
              border: pw.TableBorder.all(color: _slateBorder, width: 0.7),
              columnWidths: const {
                0: pw.FlexColumnWidth(2.1),
                1: pw.FlexColumnWidth(4.5),
              },
              children: [
                _row(
                  'Nearest NBI Bridge',
                  '${report.nearestBridge!.displayName} (${report.distanceToBridgeMiles?.toStringAsFixed(2) ?? '?'} mi from hazard)',
                ),
                _row(
                  'DIRE Risk Score',
                  '${report.nearestBridge!.totalRiskScore} / 100  (${report.nearestBridge!.riskLevel} Risk Tier)',
                ),
                _row(
                  '30-Day Civic Velocity',
                  '${report.nearestBridge!.nearbyComplaints30Days} nearby 311 complaints logged in past 30 days',
                ),
                _linkRow(
                  label: 'Bridge Location',
                  linkText:
                      '${report.nearestBridge!.latitude.toStringAsFixed(5)}, ${report.nearestBridge!.longitude.toStringAsFixed(5)}  [View Bridge on Map]',
                  url:
                      'https://www.google.com/maps/search/?api=1&query=${report.nearestBridge!.latitude},${report.nearestBridge!.longitude}',
                ),
              ],
            ),
          ],

          // 5. Field Observations
          pw.SizedBox(height: 14),
          _sectionTitle(
            report.nearestBridge != null
                ? '3. Field Observations & Inspector Notes'
                : '2. Field Observations & Inspector Notes',
          ),
          pw.SizedBox(height: 6),
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: _softBg,
              borderRadius: pw.BorderRadius.circular(6),
              border: pw.Border.all(color: _slateBorder, width: 0.7),
            ),
            child: pw.Text(
              report.notes.trim().isEmpty
                  ? 'No additional narrative notes provided by reporter.'
                  : report.notes.trim(),
              style: const pw.TextStyle(fontSize: 10, lineSpacing: 2.5),
            ),
          ),

          // 6. Photographic Evidence
          if (photoImage != null) ...[
            pw.SizedBox(height: 14),
            _sectionTitle(
              report.nearestBridge != null
                  ? '4. Geotagged Photographic Evidence'
                  : '3. Geotagged Photographic Evidence',
            ),
            pw.SizedBox(height: 6),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(8),
              decoration: pw.BoxDecoration(
                borderRadius: pw.BorderRadius.circular(6),
                border: pw.Border.all(color: _slateBorder, width: 0.7),
              ),
              child: pw.Column(
                children: [
                  pw.ClipRRect(
                    horizontalRadius: 4,
                    verticalRadius: 4,
                    child: pw.Image(
                      photoImage,
                      height: 210,
                      fit: pw.BoxFit.contain,
                    ),
                  ),
                  pw.SizedBox(height: 6),
                  pw.Text(
                    'Captured: $localTime | GPS: $coordsText | Severity: ${report.severity}',
                    style: const pw.TextStyle(
                      fontSize: 8.5,
                      color: PdfColors.grey700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );

    final dir = await getTemporaryDirectory();
    final fileName = 'SentiSpan_$caseId.pdf';
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(await doc.save());
    return file;
  }

  static Future<void> shareBrief(FieldReport report) async {
    final file = await generateBrief(report);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'SentiSpan Hazard Brief: ${report.hazardType} (${report.city})',
        text:
            'Attached is a geotagged infrastructure hazard brief for ${report.city} (${report.severity} priority).',
      ),
    );
  }

  static pw.Widget _sectionTitle(String title) {
    return pw.Text(
      title.toUpperCase(),
      style: pw.TextStyle(
        fontSize: 10,
        fontWeight: pw.FontWeight.bold,
        color: _navy,
        letterSpacing: 0.6,
      ),
    );
  }

  static pw.Widget _miniStat(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label.toUpperCase(),
          style: pw.TextStyle(
            fontSize: 7.5,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.grey700,
            letterSpacing: 0.5,
          ),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 9.5,
            fontWeight: pw.FontWeight.bold,
            color: _navy,
          ),
        ),
      ],
    );
  }

  static pw.TableRow _row(String label, String value) {
    return pw.TableRow(
      children: [
        pw.Container(
          color: _softBg,
          padding: const pw.EdgeInsets.all(7),
          child: pw.Text(
            label,
            style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold),
          ),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(7),
          child: pw.Text(value, style: const pw.TextStyle(fontSize: 9.5)),
        ),
      ],
    );
  }

  static pw.TableRow _linkRow({
    required String label,
    required String linkText,
    required String url,
    String? secondaryLinkText,
    String? secondaryUrl,
  }) {
    return pw.TableRow(
      children: [
        pw.Container(
          color: _softBg,
          padding: const pw.EdgeInsets.all(7),
          child: pw.Text(
            label,
            style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold),
          ),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(7),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.UrlLink(
                destination: url,
                child: pw.Text(
                  linkText,
                  style: pw.TextStyle(
                    fontSize: 9.5,
                    color: _linkBlue,
                    decoration: pw.TextDecoration.underline,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              if (secondaryLinkText != null && secondaryUrl != null) ...[
                pw.SizedBox(height: 3),
                pw.UrlLink(
                  destination: secondaryUrl,
                  child: pw.Text(
                    secondaryLinkText,
                    style: pw.TextStyle(
                      fontSize: 9,
                      color: _linkBlue,
                      decoration: pw.TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}