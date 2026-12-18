import 'package:flutter/material.dart';

class CalculatorDisplay extends StatelessWidget {
  final String expression;
  final String displayValue;
  final bool isError;
  final bool isDarkMode;
  final VoidCallback onBackspace;

  const CalculatorDisplay({
    super.key,
    required this.expression,
    required this.displayValue,
    required this.isError,
    required this.isDarkMode,
    required this.onBackspace,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor =
        isDarkMode ? const Color(0xFFF5F6F8) : const Color(0xFF14161A);
    final secondaryColor =
        isDarkMode ? const Color(0xFF8E929B) : const Color(0xFF666B75);
    final errorColor = const Color(0xFFFF6B6B);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (expression.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Text(
                expression,
                maxLines: 1,
                style: TextStyle(
                  color: secondaryColor,
                  fontSize: 22,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton(
                onPressed: onBackspace,
                tooltip: 'DEL',
                icon: Icon(
                  Icons.backspace_outlined,
                  color: secondaryColor,
                  size: 22,
                ),
              ),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    displayValue,
                    maxLines: 1,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: isError ? errorColor : primaryColor,
                      fontSize: 64,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -1.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
