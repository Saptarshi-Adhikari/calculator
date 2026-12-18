import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nova_calculator/main.dart';
import 'package:nova_calculator/services/history_service.dart';
import 'package:nova_calculator/theme/theme_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpApp(WidgetTester tester) async {
    final themeManager = ThemeManager();
    await themeManager.loadTheme();
    final historyService = HistoryService();

    await tester.pumpWidget(
      NovaCalculatorApp(
        themeManager: themeManager,
        historyService: historyService,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('performs basic calculation and AC reset', (tester) async {
    await pumpApp(tester);

    expect(find.text('NOVA'), findsOneWidget);

    await tester.tap(find.text('2'));
    await tester.tap(find.text('5'));
    await tester.tap(find.text('+'));
    await tester.tap(find.text('1'));
    await tester.tap(find.text('5'));
    await tester.tap(find.text('='));
    await tester.pumpAndSettle();

    expect(find.text('40'), findsOneWidget);

    await tester.tap(find.text('AC'));
    await tester.pumpAndSettle();

    expect(find.text('0'), findsWidgets);
  });

  testWidgets('supports DEL, decimal input, and theme toggle', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('5'));
    await tester.tap(find.text('.'));
    await tester.tap(find.text('5'));
    await tester.pumpAndSettle();
    expect(find.text('5.5'), findsOneWidget);

    await tester.tap(find.byTooltip('DEL'));
    await tester.pumpAndSettle();
    expect(find.text('5.'), findsOneWidget);

    await tester.tap(find.byTooltip('Switch to light theme'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Switch to dark theme'), findsOneWidget);
  });

  testWidgets('opens history sheet and displays previous calculation',
      (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('7'));
    await tester.tap(find.text('×'));
    await tester.tap(find.text('3'));
    await tester.tap(find.text('='));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.history_rounded));
    await tester.pumpAndSettle();

    expect(find.text('History'), findsOneWidget);
    expect(find.text('= 21'), findsOneWidget);
  });
}
