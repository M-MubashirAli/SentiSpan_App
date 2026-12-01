import 'package:material_ui/material_ui.dart';
import 'core/theme/app_theme.dart';
import 'screens/map_dashboard_screen.dart';

void main() => runApp(const SentiSpanApp());

class SentiSpanApp extends StatelessWidget {
  const SentiSpanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SentiSpan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const MapDashboardScreen(),
    );
  }
}