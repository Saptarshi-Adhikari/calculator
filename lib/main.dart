import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/calculator_screen.dart';
import 'services/history_service.dart';
import 'theme/theme_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final themeManager = ThemeManager();
  await themeManager.loadTheme();

  final historyService = HistoryService();

  runApp(
    NovaCalculatorApp(
      themeManager: themeManager,
      historyService: historyService,
    ),
  );
}

class NovaCalculatorApp extends StatelessWidget {
  final ThemeManager themeManager;
  final HistoryService historyService;

  const NovaCalculatorApp({
    super.key,
    required this.themeManager,
    required this.historyService,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeManager,
      builder: (context, _) {
        return MaterialApp(
          title: 'NOVA Calculator',
          debugShowCheckedModeBanner: false,
          theme: ThemeManager.lightTheme,
          darkTheme: ThemeManager.darkTheme,
          themeMode: themeManager.themeMode,
          home: CalculatorScreen(
            themeManager: themeManager,
            historyService: historyService,
          ),
        );
      },
    );
  }
}
