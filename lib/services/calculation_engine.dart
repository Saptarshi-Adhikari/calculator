import 'dart:math' as math;

class CalculationResult {
  final String value;
  final bool isError;
  final String? errorMessage;

  const CalculationResult.success(this.value)
      : isError = false,
        errorMessage = null;

  const CalculationResult.error(this.errorMessage)
      : value = 'Error',
        isError = true;
}

/// A safe, recursive-descent mathematical expression parser and evaluator.
/// Supports: +, -, ×, ÷, unary +/-, percentages (%), decimals, and proper
/// operator precedence without using any unsafe code evaluation.
class CalculationEngine {
  static const String divideByZeroMessage = 'Cannot divide by zero';
  static const String invalidExpressionMessage = 'Invalid expression';

  /// Evaluates a calculator expression string such as "2 + 3 × 4",
  /// "200 × 10%", or "100 + 10%".
  static CalculationResult evaluate(String rawExpression) {
    final normalized = rawExpression
        .trim()
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-')
        .replaceAll(' ', '');

    if (normalized.isEmpty) {
      return const CalculationResult.error(invalidExpressionMessage);
    }

    try {
      final tokens = _tokenize(normalized);
      if (tokens.isEmpty) {
        return const CalculationResult.error(invalidExpressionMessage);
      }

      final parser = _ExpressionParser(tokens);
      final result = parser.parseExpression();

      if (!parser.isAtEnd) {
        return const CalculationResult.error(invalidExpressionMessage);
      }
      if (result.isNaN || result.isInfinite) {
        return const CalculationResult.error(divideByZeroMessage);
      }

      return CalculationResult.success(formatNumber(result));
    } on _DivideByZeroException {
      return const CalculationResult.error(divideByZeroMessage);
    } on _ParseException {
      return const CalculationResult.error(invalidExpressionMessage);
    } catch (_) {
      return const CalculationResult.error(invalidExpressionMessage);
    }
  }

  /// Formats a double cleanly, stripping trailing zeros and floating-point noise.
  static String formatNumber(double value) {
    if (value == 0 || value == -0) return '0';

    // Handle very large or very small numbers with scientific notation.
    final absVal = value.abs();
    if (absVal >= 1e12 || (absVal < 1e-9 && absVal > 0)) {
      return value.toStringAsExponential(6).replaceFirst(RegExp(r'\.?0+e'), 'e');
    }

    // Round to 10 decimal places to avoid floating-point artifacts (e.g. 0.30000000000000004).
    final rounded = (value * 1e10).roundToDouble() / 1e10;
    if (rounded == rounded.truncateToDouble() &&
        rounded.abs() < math.pow(10, 12)) {
      return rounded.toInt().toString();
    }

    var text = rounded.toStringAsFixed(10);
    text = text.replaceFirst(RegExp(r'0+$'), '');
    text = text.replaceFirst(RegExp(r'\.$'), '');
    return text;
  }

  static List<_Token> _tokenize(String input) {
    final tokens = <_Token>[];
    var i = 0;

    while (i < input.length) {
      final ch = input[i];

      if (_isDigit(ch) || ch == '.') {
        final start = i;
        var dotCount = 0;
        while (i < input.length && (_isDigit(input[i]) || input[i] == '.')) {
          if (input[i] == '.') dotCount++;
          if (dotCount > 1) throw _ParseException();
          i++;
        }
        final numStr = input.substring(start, i);
        if (numStr == '.') throw _ParseException();
        final value = double.tryParse(numStr);
        if (value == null) throw _ParseException();

        var isPercent = false;
        if (i < input.length && input[i] == '%') {
          isPercent = true;
          i++;
        }
        tokens.add(_Token(_TokenType.number, value: value, isPercent: isPercent));
        continue;
      }

      if (ch == '+' || ch == '-' || ch == '*' || ch == '/') {
        tokens.add(_Token(_TokenType.operator, lexeme: ch));
        i++;
        continue;
      }

      if (ch == '(') {
        tokens.add(const _Token(_TokenType.leftParen, lexeme: '('));
        i++;
        continue;
      }

      if (ch == ')') {
        tokens.add(const _Token(_TokenType.rightParen, lexeme: ')'));
        i++;
        continue;
      }

      if (ch == '%') {
        // Standalone percent without preceding number is invalid.
        throw _ParseException();
      }

      throw _ParseException();
    }

    return tokens;
  }

  static bool _isDigit(String ch) {
    final code = ch.codeUnitAt(0);
    return code >= 48 && code <= 57;
  }
}

enum _TokenType { number, operator, leftParen, rightParen }

class _Token {
  final _TokenType type;
  final double? value;
  final String? lexeme;
  final bool isPercent;

  const _Token(
    this.type, {
    this.value,
    this.lexeme,
    this.isPercent = false,
  });
}

class _ParseException implements Exception {}

class _DivideByZeroException implements Exception {}

class _ExpressionParser {
  final List<_Token> _tokens;
  int _pos = 0;

  _ExpressionParser(this._tokens);

  bool get isAtEnd => _pos >= _tokens.length;

  _Token get _current => _tokens[_pos];

  _Token _advance() => _tokens[_pos++];

  // expression := term (('+' | '-') term)*
  double parseExpression() {
    var left = _parseTerm();

    while (!isAtEnd &&
        _current.type == _TokenType.operator &&
        (_current.lexeme == '+' || _current.lexeme == '-')) {
      final op = _advance().lexeme!;

      // Support natural percentage addition/subtraction: 100 + 10% => 100 + (100 * 0.10) = 110
      if (!isAtEnd &&
          _current.type == _TokenType.number &&
          _current.isPercent &&
          (_pos + 1 >= _tokens.length ||
              _tokens[_pos + 1].type != _TokenType.operator ||
              (_tokens[_pos + 1].lexeme != '*' &&
                  _tokens[_pos + 1].lexeme != '/'))) {
        final percentToken = _advance();
        final adjustment = left * (percentToken.value! / 100.0);
        left = op == '+' ? left + adjustment : left - adjustment;
      } else {
        final right = _parseTerm();
        left = op == '+' ? left + right : left - right;
      }
    }

    return left;
  }

  // term := unary (('*' | '/') unary)*
  double _parseTerm() {
    var left = _parseUnary();

    while (!isAtEnd &&
        _current.type == _TokenType.operator &&
        (_current.lexeme == '*' || _current.lexeme == '/')) {
      final op = _advance().lexeme!;
      final right = _parseUnary();

      if (op == '*') {
        left *= right;
      } else {
        if (right == 0) {
          throw _DivideByZeroException();
        }
        left /= right;
      }
    }

    return left;
  }

  // unary := ('+' | '-') unary | primary
  double _parseUnary() {
    if (!isAtEnd &&
        _current.type == _TokenType.operator &&
        (_current.lexeme == '+' || _current.lexeme == '-')) {
      final op = _advance().lexeme!;
      final value = _parseUnary();
      return op == '-' ? -value : value;
    }
    return _parsePrimary();
  }

  // primary := NUMBER | '(' expression ')'
  double _parsePrimary() {
    if (isAtEnd) throw _ParseException();

    final token = _advance();
    if (token.type == _TokenType.number) {
      return token.isPercent ? token.value! / 100.0 : token.value!;
    }

    if (token.type == _TokenType.leftParen) {
      final value = parseExpression();
      if (isAtEnd || _current.type != _TokenType.rightParen) {
        throw _ParseException();
      }
      _advance();
      return value;
    }

    throw _ParseException();
  }
}
