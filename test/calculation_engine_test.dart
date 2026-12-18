import 'package:flutter_test/flutter_test.dart';
import 'package:nova_calculator/services/calculation_engine.dart';

void main() {
  group('CalculationEngine required cases', () {
    test('addition: 25 + 15 = 40', () {
      final result = CalculationEngine.evaluate('25 + 15');
      expect(result.isError, isFalse);
      expect(result.value, '40');
    });

    test('subtraction: 50 - 20 = 30', () {
      final result = CalculationEngine.evaluate('50 − 20');
      expect(result.isError, isFalse);
      expect(result.value, '30');
    });

    test('multiplication: 12 × 5 = 60', () {
      final result = CalculationEngine.evaluate('12 × 5');
      expect(result.isError, isFalse);
      expect(result.value, '60');
    });

    test('division: 100 ÷ 4 = 25', () {
      final result = CalculationEngine.evaluate('100 ÷ 4');
      expect(result.isError, isFalse);
      expect(result.value, '25');
    });

    test('decimals: 5.5 + 2.5 = 8', () {
      final result = CalculationEngine.evaluate('5.5 + 2.5');
      expect(result.isError, isFalse);
      expect(result.value, '8');
    });

    test('percentage multiplication: 200 × 10% = 20', () {
      final result = CalculationEngine.evaluate('200 × 10%');
      expect(result.isError, isFalse);
      expect(result.value, '20');
    });

    test('operator precedence: 2 + 3 × 4 = 14', () {
      final result = CalculationEngine.evaluate('2 + 3 × 4');
      expect(result.isError, isFalse);
      expect(result.value, '14');
    });

    test('percentage addition: 100 + 10% = 110', () {
      final result = CalculationEngine.evaluate('100 + 10%');
      expect(result.isError, isFalse);
      expect(result.value, '110');
    });

    test('division by zero is handled safely', () {
      final result = CalculationEngine.evaluate('10 ÷ 0');
      expect(result.isError, isTrue);
      expect(result.errorMessage, CalculationEngine.divideByZeroMessage);
    });

    test('invalid expressions are handled safely', () {
      expect(CalculationEngine.evaluate('').isError, isTrue);
      expect(CalculationEngine.evaluate('5 +').isError, isTrue);
      expect(CalculationEngine.evaluate('5..2 + 1').isError, isTrue);
    });
  });
}
