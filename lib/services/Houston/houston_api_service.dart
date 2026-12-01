import 'dart:convert';
import 'package:http/http.dart' as http;

typedef JsonMap = Map<String, dynamic>;
typedef JsonList = List<JsonMap>;

class HoustonApiService {
  final String baseUrl;
  HoustonApiService(this.baseUrl);

  Future<JsonList> fetchBayouGages() async {
    final res = await http.get(Uri.parse('$baseUrl/api/houston/gages'));
    if (res.statusCode != 200) {
      throw Exception('Failed to load bayou gages (${res.statusCode})');
    }
    final decoded = jsonDecode(res.body) as List;
    return decoded.map((e) => JsonMap.from(e as Map)).toList();
  }

  Future<JsonList> fetchRoadwayAlerts({String? corridor}) async {
    final query = (corridor != null && corridor.isNotEmpty)
        ? '?corridor=${Uri.encodeQueryComponent(corridor)}'
        : '';
    final res = await http.get(Uri.parse('$baseUrl/api/houston/roadways$query'));
    if (res.statusCode != 200) {
      throw Exception('Failed to load roadway alerts (${res.statusCode})');
    }
    final decoded = jsonDecode(res.body) as List;
    return decoded.map((e) => JsonMap.from(e as Map)).toList();
  }

  Future<JsonMap> fetchRiskIndex() async {
    final res = await http.get(Uri.parse('$baseUrl/api/houston/risk-index'));
    if (res.statusCode != 200) {
      throw Exception('Failed to load Houston risk index (${res.statusCode})');
    }
    return JsonMap.from(jsonDecode(res.body) as Map);
  }

  Future<String> resolveCouncilDistrict(double lat, double lon) async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/houston/district?lat=$lat&lon=$lon'),
    );
    if (res.statusCode != 200) return 'Unknown';
    final data = JsonMap.from(jsonDecode(res.body) as Map);
    return (data['councilDistrict'] ?? 'Unknown').toString();
  }
}