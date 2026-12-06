import 'package:flutter_test/flutter_test.dart';
import 'package:trakli/domain/entities/store_offering_prices.dart';

void main() {
  group('StoreOfferingPrices', () {
    test('reports a price when either interval has one', () {
      expect(
        const StoreOfferingPrices(monthlyPriceString: r'$4.99').hasAnyPrice,
        isTrue,
      );
      expect(
        const StoreOfferingPrices(yearlyPriceString: r'$49.99').hasAnyPrice,
        isTrue,
      );
    });

    test('reports no price when both are missing', () {
      expect(const StoreOfferingPrices().hasAnyPrice, isFalse);
    });

    test('treats an empty price string as no price', () {
      // An empty priceString would render as a bare "/month" in the tile.
      expect(
        const StoreOfferingPrices(
          monthlyPriceString: '',
          yearlyPriceString: '',
        ).hasAnyPrice,
        isFalse,
      );
    });

    group('yearlyPricePerMonth', () {
      test('divides the yearly price across twelve months', () {
        expect(
          const StoreOfferingPrices(yearlyPrice: 49.99).yearlyPricePerMonth,
          closeTo(4.1658, 0.0001),
        );
      });

      test('is null without a usable yearly price', () {
        expect(const StoreOfferingPrices().yearlyPricePerMonth, isNull);
        expect(
          const StoreOfferingPrices(yearlyPrice: 0).yearlyPricePerMonth,
          isNull,
        );
      });
    });

    group('yearlySavingsPercent', () {
      test('is the whole-percent saving against twelve monthly payments', () {
        // 49.99 against 59.88 is 16.5%, which rounds to 17.
        expect(
          const StoreOfferingPrices(
            monthlyPrice: 4.99,
            yearlyPrice: 49.99,
          ).yearlySavingsPercent,
          17,
        );
      });

      test('is null when either price is missing', () {
        expect(
          const StoreOfferingPrices(monthlyPrice: 4.99).yearlySavingsPercent,
          isNull,
        );
        expect(
          const StoreOfferingPrices(yearlyPrice: 49.99).yearlySavingsPercent,
          isNull,
        );
        expect(const StoreOfferingPrices().yearlySavingsPercent, isNull);
      });

      test('is null when the yearly plan is not actually cheaper', () {
        // The badge must never claim a discount the prices do not support.
        expect(
          const StoreOfferingPrices(
            monthlyPrice: 4.99,
            yearlyPrice: 59.88,
          ).yearlySavingsPercent,
          isNull,
        );
        expect(
          const StoreOfferingPrices(
            monthlyPrice: 4.99,
            yearlyPrice: 79.99,
          ).yearlySavingsPercent,
          isNull,
        );
      });

      test('is null when a saving rounds away to nothing', () {
        expect(
          const StoreOfferingPrices(
            monthlyPrice: 5.00,
            yearlyPrice: 59.87,
          ).yearlySavingsPercent,
          isNull,
        );
      });

      test('is null for non-positive prices', () {
        // A free or unpriced product would otherwise read as a 100% saving.
        expect(
          const StoreOfferingPrices(
            monthlyPrice: 0,
            yearlyPrice: 49.99,
          ).yearlySavingsPercent,
          isNull,
        );
        expect(
          const StoreOfferingPrices(
            monthlyPrice: 4.99,
            yearlyPrice: 0,
          ).yearlySavingsPercent,
          isNull,
        );
      });
    });
  });
}
