import 'package:fpdart/fpdart.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/domain/entities/store_offering_prices.dart';

/// Store / Test Store purchases via RevenueCat.
abstract class PurchasesRepository {
  /// Purchases the package for [plan] (`monthly` | `yearly`).
  /// Returns whether the `premium` entitlement is active afterwards.
  Future<Either<Failure, bool>> purchasePlan(String plan);

  Future<Either<Failure, bool>> restorePurchases();

  Future<Either<Failure, bool>> hasPremiumEntitlement();

  /// The plan id (`monthly` | `yearly`) behind the active `premium`
  /// entitlement, resolved by matching the entitlement's store product
  /// against the current offering's packages.
  ///
  /// Null when nothing is entitled, or when the entitled product is not one
  /// of the two packages the paywall sells (a promo or lifetime grant, say) —
  /// callers must then claim no plan rather than guess one.
  Future<Either<Failure, String?>> getActivePlanId();

  /// Store subscription management URL from RevenueCat `CustomerInfo`.
  /// Null when there is no active store subscription to manage.
  Future<Either<Failure, String?>> getManagementUrl();

  /// Prices from `offerings.current` monthly/annual packages.
  /// Returns [Failure.notFound] when offerings fail or current is null.
  Future<Either<Failure, StoreOfferingPrices>> getCurrentOfferingPrices();

  Future<Either<Failure, Unit>> logIn(String appUserId);

  Future<Either<Failure, Unit>> logOut();
}
