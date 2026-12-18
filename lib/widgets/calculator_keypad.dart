import 'package:flutter/material.dart';
import 'calculator_button.dart';

class CalculatorKeypad extends StatelessWidget {
  final bool isDarkMode;
  final void Function(String value) onDigit;
  final void Function(String operator) onOperator;
  final VoidCallback onClearAll;
  final VoidCallback onToggleSign;
  final VoidCallback onPercent;
  final VoidCallback onDecimal;
  final VoidCallback onEquals;
  final VoidCallback onHistory;
  final VoidCallback onBackspace;

  const CalculatorKeypad({
    super.key,
    required this.isDarkMode,
    required this.onDigit,
    required this.onOperator,
    required this.onClearAll,
    required this.onToggleSign,
    required this.onPercent,
    required this.onDecimal,
    required this.onEquals,
    required this.onHistory,
    required this.onBackspace,
  });

  @override
  Widget build(BuildContext context) {
    final rows = [
      [
        _KeySpec('AC', CalculatorButtonVariant.function, onClearAll,
            onLongPress: onBackspace),
        _KeySpec('+/-', CalculatorButtonVariant.function, onToggleSign),
        _KeySpec('%', CalculatorButtonVariant.function, onPercent),
        _KeySpec('÷', CalculatorButtonVariant.operator, () => onOperator('÷')),
      ],
      [
        _KeySpec('7', CalculatorButtonVariant.number, () => onDigit('7')),
        _KeySpec('8', CalculatorButtonVariant.number, () => onDigit('8')),
        _KeySpec('9', CalculatorButtonVariant.number, () => onDigit('9')),
        _KeySpec('×', CalculatorButtonVariant.operator, () => onOperator('×')),
      ],
      [
        _KeySpec('4', CalculatorButtonVariant.number, () => onDigit('4')),
        _KeySpec('5', CalculatorButtonVariant.number, () => onDigit('5')),
        _KeySpec('6', CalculatorButtonVariant.number, () => onDigit('6')),
        _KeySpec('−', CalculatorButtonVariant.operator, () => onOperator('−')),
      ],
      [
        _KeySpec('1', CalculatorButtonVariant.number, () => onDigit('1')),
        _KeySpec('2', CalculatorButtonVariant.number, () => onDigit('2')),
        _KeySpec('3', CalculatorButtonVariant.number, () => onDigit('3')),
        _KeySpec('+', CalculatorButtonVariant.operator, () => onOperator('+')),
      ],
      [
        _KeySpec('History', CalculatorButtonVariant.function, onHistory,
            icon: Icons.history_rounded),
        _KeySpec('0', CalculatorButtonVariant.number, () => onDigit('0')),
        _KeySpec('.', CalculatorButtonVariant.number, onDecimal),
        _KeySpec('=', CalculatorButtonVariant.equals, onEquals),
      ],
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        children: rows.map((row) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: row.map((spec) {
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: CalculatorButton(
                        label: spec.label,
                        icon: spec.icon,
                        variant: spec.variant,
                        isDarkMode: isDarkMode,
                        onPressed: spec.onPressed,
                        onLongPress: spec.onLongPress,
                        fontSize: spec.label == 'History' ? 26 : 26,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _KeySpec {
  final String label;
  final CalculatorButtonVariant variant;
  final VoidCallback onPressed;
  final VoidCallback? onLongPress;
  final IconData? icon;

  const _KeySpec(
    this.label,
    this.variant,
    this.onPressed, {
    this.onLongPress,
    this.icon,
  });
}
