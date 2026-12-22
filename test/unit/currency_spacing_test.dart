import 'package:flutter_test/flutter_test.dart';
import 'package:trakli/core/utils/currency_formater.dart';

void main() {
  group('spaceAlphabeticCurrencySymbol', () {
    test('separates an alphabetic symbol from the digits', () {
      expect(spaceAlphabeticCurrencySymbol('FCFA5,158'), 'FCFA 5,158');
    });

    test('leaves a symbol that already has its space alone', () {
      expect(spaceAlphabeticCurrencySymbol('FCFA 61,900'), 'FCFA 61,900');
    });

    test('leaves non-letter symbols exactly as they are', () {
      expect(spaceAlphabeticCurrencySymbol(r'$4.17'), r'$4.17');
      expect(spaceAlphabeticCurrencySymbol('€4,17'), '€4,17');
    });

    test('separates a trailing alphabetic symbol too', () {
      expect(spaceAlphabeticCurrencySymbol('5158FCFA'), '5158 FCFA');
    });
  });
}
