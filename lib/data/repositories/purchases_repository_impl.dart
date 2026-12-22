import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:trakli/core/constants/plan_constants.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/purchases/revenue_cat_bootstrap.dart';
import 'package:trakli/domain/entities/store_offering_prices.dart';
import 'package:trakli/domain/repositories/purchases_repository.dart';

@LazySingleton(as: PurchasesRepository)
class PurchasesRepositoryImpl implements PurchasesRepository {
  bool _isPremium(CustomerInfo info) =>
      info.entitlements.all[revenueCatPremiumEntitlement]?.isActive ?? false;

  Package? _packageForPlan(Offering offering, String plan) {
    if (plan == PlanIds.yearly) {
      return offering.annual ?? offering.getPackage(StorePackages.annual);
    }
    return offering.monthly ?? offering.getPackage(StorePackages.monthly);
  }

  Either<Failure, T> _mapPlatformException<T>(PlatformException e) => left(
        failureForPurchasesError(
          PurchasesErrorHelper.getErrorCode(e),
          e.message ?? e.code,
        ),
      );

  @override
  Future<Either<Failure, bool>> purchasePlan(String plan) async {
    try {
      final offerings = await Purchases.getOfferings();
      final offering = offerings.current;
      if (offering == null) {
        return left(const Failure.notFound());
      }
      final package = _packageForPlan(offering, plan);
      if (package == null) {
        return left(const Failure.notFound());
      }
      final result = await Purchases.purchase(PurchaseParams.package(package));
      return right(_isPremium(result.customerInfo));
    } on PlatformException catch (e) {
      return _mapPlatformException(e);
    } catch (e) {
      return left(Failure.serverError(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> restorePurchases() async {
    try {
      final info = await Purchases.restorePurchases();
      return right(_isPremium(info));
    } on PlatformException catch (e) {
      return _mapPlatformException(e);
    } catch (e) {
      return left(Failure.serverError(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> hasPremiumEntitlement() async {
    try {
      final info = await Purchases.getCustomerInfo();
      return right(_isPremium(info));
    } on PlatformException catch (e) {
      return _mapPlatformException(e);
    } catch (e) {
      return left(Failure.serverError(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String?>> getManagementUrl() async {
    try {
      final info = await Purchases.getCustomerInfo();
      final url = info.managementURL;
      if (url == null || url.isEmpty) {
        return right(null);
      }
      return right(url);
    } on PlatformException catch (e) {
      return _mapPlatformException(e);
    } catch (e) {
      return left(Failure.serverError(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String?>> getActivePlanId() async {
    try {
      final info = await Purchases.getCustomerInfo();
      final entitlement = info.entitlements.all[revenueCatPremiumEntitlement];
      if (entitlement == null || !entitlement.isActive) {
        return right(null);
      }
      final offerings = await Purchases.getOfferings();
      final offering = offerings.current;
      if (offering == null) {
        return right(null);
      }
      return right(matchActivePlan(
        entitledProductId: entitlement.productIdentifier,
        entitledBasePlanId: entitlement.productPlanIdentifier,
        storeProductIdForPlan: {
          for (final plan in const [PlanIds.yearly, PlanIds.monthly])
            plan: _packageForPlan(offering, plan)?.storeProduct.identifier,
        },
      ));
    } on PlatformException catch (e) {
      return _mapPlatformException<String?>(e);
    } catch (e) {
      return left(Failure.serverError(e.toString()));
    }
  }

  @override
  Future<Either<Failure, StoreOfferingPrices>>
      getCurrentOfferingPrices() async {
    try {
      final offerings = await Purchases.getOfferings();
      final offering = offerings.current;
      if (offering == null) {
        return left(const Failure.notFound());
      }
      final monthly = _packageForPlan(offering, PlanIds.monthly);
      final yearly = _packageForPlan(offering, PlanIds.yearly);
      final prices = StoreOfferingPrices(
        monthlyPriceString: monthly?.storeProduct.priceString,
        yearlyPriceString: yearly?.storeProduct.priceString,
        monthlyPrice: monthly?.storeProduct.price,
        yearlyPrice: yearly?.storeProduct.price,
        currencyCode: (yearly ?? monthly)?.storeProduct.currencyCode,
      );
      if (!prices.hasAnyPrice) {
        return left(const Failure.notFound());
      }
      return right(prices);
    } on PlatformException catch (e) {
      return _mapPlatformException(e);
    } catch (e) {
      return left(Failure.serverError(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> invalidateCustomerInfoCache() async {
    try {
      await Purchases.invalidateCustomerInfoCache();
      return right(unit);
    } on PlatformException catch (e) {
      return _mapPlatformException(e);
    } catch (e) {
      return left(Failure.serverError(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> logIn(String appUserId) async {
    try {
      await Purchases.logIn(appUserId);
      return right(unit);
    } on PlatformException catch (e) {
      return _mapPlatformException(e);
    } catch (e) {
      return left(Failure.serverError(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> logOut() async {
    try {
      await Purchases.logOut();
      return right(unit);
    } on PlatformException catch (e) {
      return _mapPlatformException(e);
    } catch (e) {
      return left(Failure.serverError(e.toString()));
    }
  }
}

String _productIdOf(String identifier) => identifier.split(':').first;

String? _basePlanIdOf(String identifier) {
  final separator = identifier.indexOf(':');
  if (separator == -1) return null;
  final basePlan = identifier.substring(separator + 1);
  return basePlan.isEmpty ? null : basePlan;
}

/// Works out which paywall plan an active entitlement is for.
///
/// Google Play sells every base plan under a single subscription id, so the
/// store product reads `productId:basePlanId` while the entitlement reports
/// the product on its own and names the base plan separately. Comparing only
/// the product id therefore makes monthly and yearly look identical, and
/// whichever plan is checked first wins — which is how a monthly subscriber
/// ends up being told they are on yearly. Match on the base plan whenever
/// both sides carry one. The App Store has no base plans, so there the
/// product ids differ and the plain comparison still decides it.
///
/// Returns null rather than guessing when the candidates cannot be told
/// apart: claiming the wrong plan disables the switch to the right one.
String? matchActivePlan({
  required String entitledProductId,
  required String? entitledBasePlanId,
  required Map<String, String?> storeProductIdForPlan,
}) {
  // Tolerate an entitlement that reports `productId:basePlanId` itself.
  final entitledProduct = _productIdOf(entitledProductId);
  final entitledBasePlan =
      entitledBasePlanId ?? _basePlanIdOf(entitledProductId);

  final undistinguished = <String>[];
  for (final entry in storeProductIdForPlan.entries) {
    final identifier = entry.value;
    if (identifier == null) continue;
    if (_productIdOf(identifier) != entitledProduct) continue;

    final basePlan = _basePlanIdOf(identifier);
    if (basePlan != null && entitledBasePlan != null) {
      if (basePlan == entitledBasePlan) return entry.key;
      continue;
    }
    undistinguished.add(entry.key);
  }

  return undistinguished.length == 1 ? undistinguished.first : null;
}

/// The store refusing a purchase is not a server fault; saying so would send
/// the user looking for an outage instead of retrying or checking payment.
Failure failureForPurchasesError(PurchasesErrorCode code, String detail) {
  switch (code) {
    case PurchasesErrorCode.purchaseCancelledError:
      return const Failure.cancel();
    case PurchasesErrorCode.networkError:
    case PurchasesErrorCode.offlineConnectionError:
      return const Failure.networkError();
    case PurchasesErrorCode.storeProblemError:
    case PurchasesErrorCode.purchaseNotAllowedError:
    case PurchasesErrorCode.purchaseInvalidError:
    case PurchasesErrorCode.productNotAvailableForPurchaseError:
    case PurchasesErrorCode.ineligibleError:
    case PurchasesErrorCode.testStoreSimulatedPurchaseError:
      return const Failure.storeError();
    default:
      return Failure.serverError(detail);
  }
}
