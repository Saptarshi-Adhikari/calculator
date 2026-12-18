import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum CalculatorButtonVariant {
  number,
  function,
  operator,
  equals,
}

class CalculatorButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final CalculatorButtonVariant variant;
  final VoidCallback onPressed;
  final VoidCallback? onLongPress;
  final bool isDarkMode;
  final double fontSize;

  const CalculatorButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.isDarkMode,
    this.icon,
    this.onLongPress,
    this.variant = CalculatorButtonVariant.number,
    this.fontSize = 26,
  });

  @override
  State<CalculatorButton> createState() => _CalculatorButtonState();
}

class _CalculatorButtonState extends State<CalculatorButton> {
  bool _isPressed = false;

  void _handleTapDown(TapDownDetails _) {
    setState(() => _isPressed = true);
    HapticFeedback.lightImpact();
  }

  void _handleTapUp(TapUpDetails _) {
    setState(() => _isPressed = false);
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = _resolveBackgroundColor();
    final foregroundColor = _resolveForegroundColor();

    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        onTap: widget.onPressed,
        onLongPress: widget.onLongPress,
        child: AnimatedScale(
          scale: _isPressed ? 0.93 : 1.0,
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            decoration: BoxDecoration(
              color: _isPressed
                  ? Color.lerp(backgroundColor, Colors.white, 0.12)
                  : backgroundColor,
              borderRadius: BorderRadius.circular(24),
              boxShadow: widget.variant == CalculatorButtonVariant.equals
                  ? [
                      BoxShadow(
                        color: const Color(0xFFFF9F43).withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: widget.icon != null
                  ? Icon(
                      widget.icon,
                      color: foregroundColor,
                      size: widget.fontSize,
                    )
                  : Text(
                      widget.label,
                      style: TextStyle(
                        color: foregroundColor,
                        fontSize: widget.fontSize,
                        fontWeight: widget.variant == CalculatorButtonVariant.operator ||
                                widget.variant == CalculatorButtonVariant.equals
                            ? FontWeight.w600
                            : FontWeight.w500,
                        letterSpacing: 0.2,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Color _resolveBackgroundColor() {
    switch (widget.variant) {
      case CalculatorButtonVariant.equals:
        return const Color(0xFFFF9F43);
      case CalculatorButtonVariant.operator:
        return widget.isDarkMode
            ? const Color(0xFF2B2219)
            : const Color(0xFFFFEFE0);
      case CalculatorButtonVariant.function:
        return widget.isDarkMode
            ? const Color(0xFF282B33)
            : const Color(0xFFE4E6EC);
      case CalculatorButtonVariant.number:
        return widget.isDarkMode
            ? const Color(0xFF1A1C22)
            : const Color(0xFFFFFFFF);
    }
  }

  Color _resolveForegroundColor() {
    switch (widget.variant) {
      case CalculatorButtonVariant.equals:
        return Colors.white;
      case CalculatorButtonVariant.operator:
        return const Color(0xFFFF9F43);
      case CalculatorButtonVariant.function:
        return widget.isDarkMode
            ? const Color(0xFFF5F6F8)
            : const Color(0xFF14161A);
      case CalculatorButtonVariant.number:
        return widget.isDarkMode
            ? const Color(0xFFF5F6F8)
            : const Color(0xFF14161A);
    }
  }
}
