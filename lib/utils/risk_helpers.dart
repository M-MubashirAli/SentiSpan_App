import 'package:material_ui/material_ui.dart';

class RiskHelpers {
  static Color colorForLevel(String level) {
    return switch (level.toLowerCase()) {
      'critical' => Colors.red.shade700,
      'high' => Colors.deepOrange,
      'moderate' => Colors.amber.shade700,
      _ => Colors.green.shade600,
    };
  }
}