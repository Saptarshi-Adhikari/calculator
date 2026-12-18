import 'dart:convert';

class CalculationHistoryItem {
  final String expression;
  final String result;
  final DateTime timestamp;

  const CalculationHistoryItem({
    required this.expression,
    required this.result,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'expression': expression,
      'result': result,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory CalculationHistoryItem.fromMap(Map<String, dynamic> map) {
    return CalculationHistoryItem(
      expression: map['expression'] as String,
      result: map['result'] as String,
      timestamp: DateTime.tryParse(map['timestamp'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  String toJson() => jsonEncode(toMap());

  factory CalculationHistoryItem.fromJson(String source) =>
      CalculationHistoryItem.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
