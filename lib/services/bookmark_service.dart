import 'package:shared_preferences/shared_preferences.dart';
import '../models/civic_ticket.dart';
import '../models/map_pin.dart';

class BookmarkService {
  static const _bridgesKey = 'saved_bridge_keys';
  static const _ticketsKey = 'saved_ticket_ids';

  static String bridgeKey(MapPin pin) =>
      '${pin.displayName}|${pin.latitude.toStringAsFixed(4)}|${pin.longitude.toStringAsFixed(4)}';

  Future<Set<String>> loadSavedBridges() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_bridgesKey) ?? []).toSet();
  }

  Future<Set<String>> loadSavedTickets() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_ticketsKey) ?? []).toSet();
  }

  Future<Set<String>> toggleBridge(MapPin pin, Set<String> current) async {
    final updated = {...current};
    final key = bridgeKey(pin);
    if (!updated.remove(key)) {
      updated.add(key);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_bridgesKey, updated.toList());
    return updated;
  }

  Future<Set<String>> toggleTicket(
    CivicTicket ticket,
    Set<String> current,
  ) async {
    final updated = {...current};
    if (!updated.remove(ticket.reportId)) {
      updated.add(ticket.reportId);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_ticketsKey, updated.toList());
    return updated;
  }
}