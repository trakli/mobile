import 'package:flutter_test/flutter_test.dart';
import 'package:trakli/core/constants/plan_constants.dart';
import 'package:trakli/data/repositories/purchases_repository_impl.dart';

void main() {
  // Google Play: both base plans hang off one subscription id.
  const play = {
    PlanIds.yearly: 'trakli_premium:yearly',
    PlanIds.monthly: 'trakli_premium:monthly',
  };

  // App Store: separate products, no base plans.
  const appStore = {
    PlanIds.yearly: 'trakli_premium_yearly',
    PlanIds.monthly: 'trakli_premium_monthly',
  };

  group('matchActivePlan', () {
    test('resolves a Play monthly subscription to monthly, not yearly', () {
      expect(
        matchActivePlan(
          entitledProductId: 'trakli_premium',
          entitledBasePlanId: 'monthly',
          storeProductIdForPlan: play,
        ),
        PlanIds.monthly,
      );
    });

    test('resolves a Play yearly subscription to yearly', () {
      expect(
        matchActivePlan(
          entitledProductId: 'trakli_premium',
          entitledBasePlanId: 'yearly',
          storeProductIdForPlan: play,
        ),
        PlanIds.yearly,
      );
    });

    test('resolves App Store products, which carry no base plan', () {
      expect(
        matchActivePlan(
          entitledProductId: 'trakli_premium_monthly',
          entitledBasePlanId: null,
          storeProductIdForPlan: appStore,
        ),
        PlanIds.monthly,
      );
    });

    test('reads a base plan the entitlement reports inside the product id', () {
      expect(
        matchActivePlan(
          entitledProductId: 'trakli_premium:yearly',
          entitledBasePlanId: null,
          storeProductIdForPlan: play,
        ),
        PlanIds.yearly,
      );
    });

    test('claims no plan when the base plans cannot be told apart', () {
      // Same product id on both sides and nothing naming the base plan:
      // guessing here is what disabled the switch to the other period.
      expect(
        matchActivePlan(
          entitledProductId: 'trakli_premium',
          entitledBasePlanId: null,
          storeProductIdForPlan: play,
        ),
        isNull,
      );
    });

    test('claims no plan for a product the paywall does not sell', () {
      expect(
        matchActivePlan(
          entitledProductId: 'trakli_lifetime',
          entitledBasePlanId: null,
          storeProductIdForPlan: play,
        ),
        isNull,
      );
    });

    test('ignores a plan the current offering has no package for', () {
      expect(
        matchActivePlan(
          entitledProductId: 'trakli_premium_monthly',
          entitledBasePlanId: null,
          storeProductIdForPlan: const {
            PlanIds.yearly: null,
            PlanIds.monthly: 'trakli_premium_monthly',
          },
        ),
        PlanIds.monthly,
      );
    });
  });
}
