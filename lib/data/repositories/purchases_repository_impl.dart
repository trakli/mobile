import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/purchases/revenue_cat_bootstrap.dart';
import 'package:trakli/domain/entities/store_offering_prices.dart';
import 'package:trakli/domain/repositories/purchases_repository.dart';

@LazySingleton(as: PurchasesRepository)
class PurchasesRepositoryImpl implements PurchasesRepository {
  bool _isPremium(CustomerInfo info) =>
      info.entitlements.all[revenueCatPremiumEntitlement]?.isActive ?? false;

  Package? _packageForPlan(Offering offering, String plan) {
    if (plan == 'yearly') {
      return offering.annual ?? offering.getPackage(r'$rc_annual');
    }
    return offering.monthly ?? offering.getPackage(r'$rc_monthly');
  }

  Either<Failure, T> _mapPlatformException<T>(PlatformException e) {
    final code = PurchasesErrorHelper.getErrorCode(e);
    if (code == PurchasesErrorCode.purchaseCancelledError) {
      return left(const Failure.cancel());
    }
    if (code == PurchasesErrorCode.networkError ||
        code == PurchasesErrorCode.offlineConnectionError) {
      return left(const Failure.networkError());
    }
    return left(Failure.serverError(e.message ?? e.code));
  }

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
  Future<Either<Failure, StoreOfferingPrices>> getCurrentOfferingPrices() async {
    try {
      final offerings = await Purchases.getOfferings();
      final offering = offerings.current;
      if (offering == null) {
        return left(const Failure.notFound());
      }
      final monthly = _packageForPlan(offering, 'monthly');
      final yearly = _packageForPlan(offering, 'yearly');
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
