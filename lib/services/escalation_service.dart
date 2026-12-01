import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_email_sender/flutter_email_sender.dart';
import 'package:sentispan_app/core/constants/city_escalation_contacts.dart';
import 'package:sentispan_app/models/Geotagged/field_report.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class EscalationService {
  EscalationService._();

  static String buildRefId(FieldReport report) {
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

  static String buildPlainSummary(FieldReport report, String refId) {
    final address = (report.address ?? '').trim().isNotEmpty
        ? report.address!.trim()
        : '${report.latitude.toStringAsFixed(5)}, ${report.longitude.toStringAsFixed(5)}';
    final mapsUrl =
        'https://www.google.com/maps/search/?api=1&query=${report.latitude},${report.longitude}';

    return [
      'Hello ${CityEscalationContacts.forCity(report.city).agencyName} Team,',
      '',
      'Please review the attached geotagged infrastructure hazard brief.',
      '',
      'SentiSpan Field Ref: $refId',
      'Hazard Type: ${report.hazardType}',
      'Priority: ${report.severity}',
      'Address: $address',
      'GPS: ${report.latitude.toStringAsFixed(5)}, ${report.longitude.toStringAsFixed(5)}',
      'Google Maps: $mapsUrl',
      if (report.nearestBridge != null)
        'Nearest NBI Bridge: ${report.nearestBridge!.displayName} '
            '(${report.distanceToBridgeMiles?.toStringAsFixed(2) ?? '?'} mi away, '
            'DIRE Score: ${report.nearestBridge!.totalRiskScore})',
      if (report.notes.trim().isNotEmpty) 'Field Notes: ${report.notes.trim()}',
      '',
      'Full report and photographic evidence are attached as a PDF.',
    ].join('\n');
  }

  /// Opens the device's email app pre-filled with the city's address, subject,
  /// body, and the generated PDF attached.
  static Future<void> emailCity({
    required FieldReport report,
    required File pdfFile,
  }) async {
    final contact = CityEscalationContacts.forCity(report.city);
    final refId = buildRefId(report);
    final shortAddress = (report.address ?? '').trim().isNotEmpty
        ? report.address!.trim()
        : report.city;

    final subject =
        '[${report.severity.toUpperCase()}] ${report.hazardType} - $shortAddress (Ref: $refId)';
    final body = buildPlainSummary(report, refId);

    final email = Email(
      recipients: contact.email.isNotEmpty ? [contact.email] : [],
      subject: subject,
      body: body,
      attachmentPaths: [pdfFile.path],
      isHTML: false,
    );

    try {
      await FlutterEmailSender.send(email);
    } catch (_) {
      // Fallback if no native email app is configured
      if (contact.email.isNotEmpty) {
        await Clipboard.setData(ClipboardData(text: contact.email));
      }
      await sharePdfAnywhere(report: report, pdfFile: pdfFile);
    }
  }

  /// Copies the full hazard summary to clipboard and opens the official city 311 web portal.
  static Future<void> openOfficial311Portal(FieldReport report) async {
    final contact = CityEscalationContacts.forCity(report.city);
    final refId = buildRefId(report);
    await Clipboard.setData(
      ClipboardData(text: buildPlainSummary(report, refId)),
    );
    await launchUrl(
      Uri.parse(contact.portalUrl),
      mode: LaunchMode.externalApplication,
    );
  }

  /// Opens the standard OS share sheet (WhatsApp, Slack, Drive, Council office, etc.).
  static Future<void> sharePdfAnywhere({
    required FieldReport report,
    required File pdfFile,
  }) async {
    final refId = buildRefId(report);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(pdfFile.path)],
        subject: 'SentiSpan Hazard Brief ($refId): ${report.hazardType}',
        text: buildPlainSummary(report, refId),
      ),
    );
  }
}