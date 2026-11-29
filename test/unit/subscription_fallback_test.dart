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
        LocaleKeys.premiumFeatureUnlimitedBankConnections,
        LocaleKeys.premiumFeatureAiTokens,
      ]);

      final yearly = fallback.plans.firstWhere((p) => p.id == 'yearly');
      expect(yearly.name, LocaleKeys.yearly);
      expect(yearly.interval, LocaleKeys.intervalYear);
      expect(yearly.features, [
        LocaleKeys.premiumFeatureEverythingInMonthly,
        LocaleKeys.premiumFeatureYearlySavings,
        LocaleKeys.premiumFeaturePremiumSupport,
      ]);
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
  });
}
