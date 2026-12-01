import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:sentispan_app/models/Geotagged/field_report.dart';
import 'package:sentispan_app/models/city_analytics.dart';
import 'package:sentispan_app/models/civic_ticket.dart';
import 'package:sentispan_app/models/sync_status.dart';
import 'package:sentispan_app/models/ticket_summary.dart';
import 'package:sentispan_app/models/weather/city_hazard_status.dart';
import '../core/constants/api_config.dart';
import '../models/bridge_detail.dart';
import '../models/map_pin.dart';

class SentiSpanApiService {
  Future<List<MapPin>> getMapPins({
    required String stateAbbr,
    int minScore = 35,
  }) async {
    final uri = Uri.parse(ApiConfig.mapPins(stateAbbr, minScore));
    final res = await http.get(uri);

    if (res.statusCode != 200) {
      throw Exception('Failed to load pins (${res.statusCode})');
    }

    final List<dynamic> data = jsonDecode(res.body);
    return data.map((e) => MapPin.fromJson(e)).toList();
  }

  Future<BridgeDetailResponse> getBridgeDetails(int assetId) async {
    final uri = Uri.parse(ApiConfig.bridgeDetails(assetId));
    final res = await http.get(uri);

    if (res.statusCode != 200) {
      throw Exception('Failed to load bridge details (${res.statusCode})');
    }

    return BridgeDetailResponse.fromJson(jsonDecode(res.body));
  }

  Future<List<SyncStatus>> getSyncStatuses() async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/Ingestion/status');
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Sync status failed (${res.statusCode})');
    }
    final List<dynamic> data = jsonDecode(res.body);
    return data.map((e) => SyncStatus.fromJson(e)).toList();
  }

  Future<void> triggerCitySync(String city, {int daysBack = 30}) async {
    final normalized = city.replaceAll(' ', '').trim();
    final encoded = Uri.encodeComponent(normalized);

    // 1. Ingest latest 311 reports
    final syncUri = Uri.parse(
      '${ApiConfig.baseUrl}/api/Ingestion/311/$encoded?daysBack=$daysBack',
    );
    final syncRes = await http.post(syncUri);
    if (syncRes.statusCode < 200 || syncRes.statusCode >= 300) {
      throw Exception('311 sync failed (${syncRes.statusCode}): ${syncRes.body}');
    }

    // 2. Recalculate DIRE risk scores
    final direUri = Uri.parse(
      '${ApiConfig.baseUrl}/api/Ingestion/dire/calculate/$encoded',
    );
    final direRes = await http.post(direUri);
    if (direRes.statusCode < 200 || direRes.statusCode >= 300) {
      throw Exception('DIRE calc failed (${direRes.statusCode}): ${direRes.body}');
    }
  }

  Future<TicketSummary> getTicketSummary({
    String? city,
    int? daysBack,
  }) async {
    final params = <String, String>{};
    if (city != null && city.isNotEmpty) params['city'] = city;
    if (daysBack != null) params['daysBack'] = '$daysBack';

    final uri = Uri.parse('${ApiConfig.baseUrl}/api/Tickets/summary').replace(
      queryParameters: params.isEmpty ? null : params,
    );
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Ticket summary failed (${res.statusCode})');
    }
    return TicketSummary.fromJson(jsonDecode(res.body));
  }


Future<bool> submitFieldReport({
    required FieldReport report,
    required String refId,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/FieldReports');
    final request = http.MultipartRequest('POST', uri)
      ..fields['RefId'] = refId
      ..fields['City'] = report.city
      ..fields['HazardType'] = report.hazardType
      ..fields['Severity'] = report.severity
      ..fields['FullAddress'] = report.address ?? ''
      ..fields['Notes'] = report.notes
      ..fields['Latitude'] = report.latitude.toString()
      ..fields['Longitude'] = report.longitude.toString();

    if (report.nearestBridge != null) {
      request.fields['NearestBridgeName'] = report.nearestBridge!.displayName;
      request.fields['NearestBridgeRiskScore'] =
          report.nearestBridge!.totalRiskScore.toString();
    }
    if (report.distanceToBridgeMiles != null) {
      request.fields['DistanceToBridgeMiles'] =
          report.distanceToBridgeMiles!.toStringAsFixed(3);
    }

    if (report.photoPath != null && File(report.photoPath!).existsSync()) {
      request.files.add(
        await http.MultipartFile.fromPath('Photo', report.photoPath!),
      );
    }

    final streamed = await request.send().timeout(const Duration(seconds: 15));
    return streamed.statusCode == 201 || streamed.statusCode == 200;
  }

  Future<List<CivicTicket>> getTicketsByBucket({
    String? city,
    String? bucket,
    int? daysBack,
    int limit = 100,
  }) async {
    final params = <String, String>{'limit': '$limit'};
    if (city != null && city.isNotEmpty) params['city'] = city;
    if (bucket != null && bucket.isNotEmpty) params['bucket'] = bucket;
    if (daysBack != null) params['daysBack'] = '$daysBack';

    final uri = Uri.parse('${ApiConfig.baseUrl}/api/Tickets/list').replace(
      queryParameters: params,
    );
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Ticket list failed (${res.statusCode})');
    }
    final List<dynamic> data = jsonDecode(res.body);
    return data.map((e) => CivicTicket.fromJson(e)).toList();
  }








  Future<CityAnalytics> getCityAnalytics({
  required String city,
  int? daysBack,
}) async {
  final normalizedCity = city.replaceAll(' ', '');
  final query = <String, String>{'city': normalizedCity};
  if (daysBack != null) query['daysBack'] = '$daysBack';

  final uri = Uri.parse('${ApiConfig.baseUrl}/api/Tickets/analytics')
      .replace(queryParameters: query);

  final res = await http.get(uri).timeout(const Duration(seconds: 15));
  if (res.statusCode != 200) {
    throw Exception('Analytics failed (${res.statusCode})');
  }
  return CityAnalytics.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
}





Future<CityHazardStatus> getCityHazardStatus({
  required String city,
  required double lat,
  required double lon,
}) async {
  final uri = Uri.parse('${ApiConfig.baseUrl}/api/Hazards/city-status').replace(
    queryParameters: {
      'city': city.replaceAll(' ', ''),
      'lat': lat.toStringAsFixed(4),
      'lon': lon.toStringAsFixed(4),
    },
  );


// weathers
  final res = await http.get(uri).timeout(const Duration(seconds: 12));
  if (res.statusCode != 200) {
    throw Exception('Hazard status failed (${res.statusCode})');
  }
  return CityHazardStatus.fromJson(
    jsonDecode(res.body) as Map<String, dynamic>,
  );
}
}