class ApiConfig {
  // Works over USB or Wi-Fi with: adb reverse tcp:5000 tcp:5000
  static const String baseUrl = 'https://sentispan.runasp.net';
  //static const String baseUrl = 'http://127.0.0.1:5152';

  static String mapPins(String stateAbbr, int minScore) =>
      '$baseUrl/api/Bridges/map?stateAbbr=$stateAbbr&minScore=$minScore';

  static String bridgeDetails(int assetId) =>
      '$baseUrl/api/Bridges/$assetId';
}