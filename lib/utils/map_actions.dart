import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/civic_ticket.dart';
import '../models/map_pin.dart';

class MapActions {
  static Future<void> openDirections({
    required double lat,
    required double lon,
  }) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lon',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<void> shareBridge(MapPin pin) async {
    final mapsUrl =
        'https://www.google.com/maps/search/?api=1&query=${pin.latitude},${pin.longitude}';
    final text = [
      'SentiSpan Bridge Risk Report',
      'Bridge: ${pin.displayName}',
      'Risk Level: ${pin.riskLevel} (Score: ${pin.totalRiskScore})',
      'Nearby 311 Reports (30d): ${pin.nearbyComplaints30Days}',
      'Location: $mapsUrl',
    ].join('\n');

    await SharePlus.instance.share(ShareParams(text: text));
  }

  static Future<void> shareTicket(CivicTicket ticket) async {
    final hasCoords = ticket.latitude != null && ticket.longitude != null;
    final mapsUrl = hasCoords
        ? 'https://www.google.com/maps/search/?api=1&query=${ticket.latitude},${ticket.longitude}'
        : null;

    final text = [
      'SentiSpan 311 Ticket #${ticket.reportId}',
      'Type: ${ticket.reportType}',
      'Status: ${ticket.status} (${ticket.bucket})',
      'Address: ${ticket.address}',
      if (mapsUrl != null) 'Location: $mapsUrl',
    ].join('\n');

    await SharePlus.instance.share(ShareParams(text: text));
  }
}