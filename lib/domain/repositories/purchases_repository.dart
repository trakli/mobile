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

  /// Store subscription management URL from RevenueCat `CustomerInfo`.
  /// Null when there is no active store subscription to manage.
  Future<Either<Failure, String?>> getManagementUrl();

  /// Prices from `offerings.current` monthly/annual packages.
  /// Returns [Failure.notFound] when offerings fail or current is null.
  Future<Either<Failure, StoreOfferingPrices>> getCurrentOfferingPrices();

  Future<Either<Failure, Unit>> logIn(String appUserId);

  Future<Either<Failure, Unit>> logOut();
}
