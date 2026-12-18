import 'package:flutter/material.dart';
import '../models/calculation_history_item.dart';
import '../services/calculation_engine.dart';
import '../services/history_service.dart';
import '../theme/theme_manager.dart';
import '../widgets/calculator_display.dart';
import '../widgets/calculator_keypad.dart';
import '../widgets/history_sheet.dart';

class CalculatorScreen extends StatefulWidget {
  final ThemeManager themeManager;
  final HistoryService historyService;

  const CalculatorScreen({
    super.key,
    required this.themeManager,
    required this.historyService,
  });

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  static const _operators = {'+', '−', '×', '÷'};

  String _expression = '';
  String _displayValue = '0';
  bool _isError = false;
  bool _justEvaluated = false;
  List<CalculationHistoryItem> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final loaded = await widget.historyService.loadHistory();
    if (mounted) {
      setState(() => _history = loaded);
    }
  }

  void _onDigit(String digit) {
    setState(() {
      if (_isError || _justEvaluated) {
        _expression = '';
        _displayValue = digit;
        _isError = false;
        _justEvaluated = false;
        return;
      }

      if (_displayValue == '0') {
        _displayValue = digit;
      } else {
        _displayValue += digit;
      }
    });
  }

  void _onDecimal() {
    setState(() {
      if (_isError || _justEvaluated) {
        _expression = '';
        _displayValue = '0.';
        _isError = false;
        _justEvaluated = false;
        return;
      }

      final lastSegment = _lastNumberSegment(_displayValue);
      if (lastSegment.contains('.')) return;

      if (lastSegment.isEmpty) {
        _displayValue += '0.';
      } else {
        _displayValue += '.';
      }
    });
  }

  void _onOperator(String operator) {
    setState(() {
      if (_isError) {
        _isError = false;
        _displayValue = '0';
        _expression = '';
      }

      if (_justEvaluated) {
        _expression = '';
        _justEvaluated = false;
      }

      if (_displayValue.isEmpty) {
        _displayValue = '0';
      }

      final trimmed = _displayValue.trimRight();
      if (trimmed.isNotEmpty &&
          _operators.contains(trimmed[trimmed.length - 1])) {
        _displayValue = '${trimmed.substring(0, trimmed.length - 1)}$operator';
      } else {
        _displayValue = '$trimmed$operator';
      }
    });
  }

  void _onPercent() {
    setState(() {
      if (_isError || _displayValue.isEmpty) return;
      final lastChar = _displayValue[_displayValue.length - 1];
      if (_operators.contains(lastChar) || lastChar == '%') return;
      _displayValue += '%';
      _justEvaluated = false;
    });
  }

  void _onToggleSign() {
    setState(() {
      if (_isError || _displayValue == '0' || _displayValue.isEmpty) return;

      if (_justEvaluated) {
        _expression = '';
        _justEvaluated = false;
      }

      if (_displayValue.startsWith('-')) {
        _displayValue = _displayValue.substring(1);
      } else if (!_containsBinaryOperator(_displayValue)) {
        _displayValue = '-$_displayValue';
      } else {
        // Toggle sign on the last number segment using parentheses or minus.
        final idx = _lastOperatorIndex(_displayValue);
        if (idx >= 0) {
          final prefix = _displayValue.substring(0, idx + 1);
          final numPart = _displayValue.substring(idx + 1);
          if (numPart.isNotEmpty) {
            if (numPart.startsWith('(-') && numPart.endsWith(')')) {
              _displayValue =
                  '$prefix${numPart.substring(2, numPart.length - 1)}';
            } else {
              _displayValue = '$prefix(-$numPart)';
            }
          }
        }
      }
    });
  }

  void _onClearAll() {
    setState(() {
      _expression = '';
      _displayValue = '0';
      _isError = false;
      _justEvaluated = false;
    });
  }

  void _onBackspace() {
    setState(() {
      if (_isError || _justEvaluated) {
        _expression = '';
        _displayValue = '0';
        _isError = false;
        _justEvaluated = false;
        return;
      }

      if (_displayValue.length <= 1 ||
          (_displayValue.length == 2 && _displayValue.startsWith('-'))) {
        _displayValue = '0';
      } else {
        _displayValue = _displayValue.substring(0, _displayValue.length - 1);
      }
    });
  }

  Future<void> _onEquals() async {
    if (_isError || _displayValue.trim().isEmpty) return;

    final expr = _displayValue;
    final result = CalculationEngine.evaluate(expr);

    setState(() {
      _expression = expr;
      if (result.isError) {
        _displayValue = result.errorMessage ?? 'Error';
        _isError = true;
        _justEvaluated = false;
      } else {
        _displayValue = result.value;
        _isError = false;
        _justEvaluated = true;
      }
    });

    if (!result.isError) {
      final updated = await widget.historyService.addEntry(expr, result.value);
      if (mounted) {
        setState(() => _history = updated);
      }
    }
  }

  void _openHistorySheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => HistorySheet(
        items: _history,
        isDarkMode: widget.themeManager.isDarkMode,
        onSelect: (item) {
          setState(() {
            _expression = item.expression;
            _displayValue = item.result;
            _isError = false;
            _justEvaluated = true;
          });
        },
        onClear: () async {
          await widget.historyService.clearHistory();
          if (mounted) {
            setState(() => _history = []);
          }
        },
      ),
    );
  }

  bool _containsBinaryOperator(String value) {
    for (var i = 1; i < value.length; i++) {
      if (_operators.contains(value[i])) return true;
    }
    return false;
  }

  int _lastOperatorIndex(String value) {
    for (var i = value.length - 1; i >= 1; i--) {
      if (_operators.contains(value[i])) return i;
    }
    return -1;
  }

  String _lastNumberSegment(String value) {
    final idx = _lastOperatorIndex(value);
    return idx >= 0 ? value.substring(idx + 1) : value;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.themeManager.isDarkMode;
    final secondaryColor =
        isDark ? NovaColors.darkTextSecondary : NovaColors.lightTextSecondary;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: NovaColors.accentOrange,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'NOVA',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 3.0,
                          color: isDark
                              ? NovaColors.darkTextPrimary
                              : NovaColors.lightTextPrimary,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: widget.themeManager.toggleTheme,
                    tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
                    icon: Icon(
                      isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                      color: secondaryColor,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 3,
              child: CalculatorDisplay(
                expression: _expression,
                displayValue: _displayValue,
                isError: _isError,
                isDarkMode: isDark,
                onBackspace: _onBackspace,
              ),
            ),
            Expanded(
              flex: 5,
              child: CalculatorKeypad(
                isDarkMode: isDark,
                onDigit: _onDigit,
                onOperator: _onOperator,
                onClearAll: _onClearAll,
                onToggleSign: _onToggleSign,
                onPercent: _onPercent,
                onDecimal: _onDecimal,
                onEquals: _onEquals,
                onHistory: _openHistorySheet,
                onBackspace: _onBackspace,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
