import 'package:fpdart/fpdart.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/domain/entities/billing_status_entity.dart';

abstract class BillingRepository {
  Future<Either<Failure, BillingStatusEntity>> getStatus();

  /// Returns the hosted checkout URL for [plan] (`monthly` | `yearly`).
  Future<Either<Failure, String>> createCheckout({
    required String plan,
    required String region,
  });

  /// Returns the customer portal URL. Fails with `notFound` when the user has
  /// no billing account yet.
  Future<Either<Failure, String>> createPortal();
}
