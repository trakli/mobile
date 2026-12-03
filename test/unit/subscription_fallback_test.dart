import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakli/domain/entities/store_offering_prices.dart';
import 'package:trakli/domain/entities/subscription_entity.dart';
import 'package:trakli/gen/translations/codegen_loader.g.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Without an initialised EasyLocalization, `tr()` echoes the key back, which
  // is exactly what these tests assert on.
  EasyLocalization.logger.enableBuildModes = [];

  group('SubscriptionEntity.fallback', () {
    test('offers both purchasable plans', () {
      final fallback = SubscriptionEntity.fallback();
      final ids = fallback.plans.map((p) => p.id).toList();

      expect(ids, containsAll(<String>['monthly', 'yearly']));
      expect(fallback.plans, hasLength(2));
    });

    test('carries the region it was built for', () {
      expect(SubscriptionEntity.fallback(region: 'eu').region, 'eu');
      expect(SubscriptionEntity.fallback().region, 'us');
    });

    test('leaves prices empty so store offerings supply them', () {
      // RevenueCat provides the display price; the fallback must not invent one.
      for (final plan in SubscriptionEntity.fallback().plans) {
        expect(plan.price, 0);
        expect(plan.priceFormatted, isEmpty);
      }
    });

    test('routes every user-facing string through a translation key', () {
      final fallback = SubscriptionEntity.fallback();

      expect(fallback.overview.title, LocaleKeys.upgradeToPremium);
      expect(
        fallback.overview.description,
        LocaleKeys.premiumOverviewDescription,
      );

      final monthly = fallback.plans.firstWhere((p) => p.id == 'monthly');
      expect(monthly.name, LocaleKeys.monthly);
      expect(monthly.interval, LocaleKeys.intervalMonth);
      expect(monthly.cta.text, LocaleKeys.upgrade);
      expect(monthly.cta.buttonText, LocaleKeys.getStarted);
      expect(monthly.features, [
        LocaleKeys.premiumFeatureUnlimitedWalletsCategories,
        LocaleKeys.premiumFeatureAiTokens,
      ]);

      final yearly = fallback.plans.firstWhere((p) => p.id == 'yearly');
      expect(yearly.name, LocaleKeys.yearly);
      expect(yearly.interval, LocaleKeys.intervalYear);
      // Deliberately the same concrete promises as monthly: one plan card is
      // on screen at a time, so a bullet pointing at the other plan has
      // nothing to point at, and the yearly saving is shown as a real
      // percentage next to the switch instead.
      expect(yearly.features, [
        LocaleKeys.premiumFeatureUnlimitedWalletsCategories,
        LocaleKeys.premiumFeatureAiTokens,
      ]);
    });

    test('advertises no trial, because purchasing never requests one', () {
      // `purchasePlan` buys the package outright, so a non-zero value here
      // would promise a free trial the store may never grant. A real trial
      // arrives from `cloud/plans` as `trial_days`.
      expect(SubscriptionEntity.fallback().trialDays, 0);
    });
  });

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
