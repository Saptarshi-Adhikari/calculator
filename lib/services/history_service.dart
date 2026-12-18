import 'package:shared_preferences/shared_preferences.dart';
import '../models/calculation_history_item.dart';

class HistoryService {
  static const String _storageKey = 'nova_calculator_history';
  static const int _maxItems = 100;

  Future<List<CalculationHistoryItem>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_storageKey) ?? const [];
    final items = <CalculationHistoryItem>[];
    for (final raw in rawList) {
      try {
        items.add(CalculationHistoryItem.fromJson(raw));
      } catch (_) {
        // Skip corrupted entries safely.
      }
    }
    return items;
  }

  Future<List<CalculationHistoryItem>> addEntry(
    String expression,
    String result,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await loadHistory();
    final entry = CalculationHistoryItem(
      expression: expression,
      result: result,
      timestamp: DateTime.now(),
    );
    final updated = [entry, ...current];
    if (updated.length > _maxItems) {
      updated.removeRange(_maxItems, updated.length);
    }
    await prefs.setStringList(
      _storageKey,
      updated.map((e) => e.toJson()).toList(),
    );
    return updated;
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}
