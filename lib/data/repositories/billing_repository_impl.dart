import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/error/repository_error_handler.dart';
import 'package:trakli/data/datasources/billing/billing_remote_datasource.dart';
import 'package:trakli/domain/entities/billing_status_entity.dart';
import 'package:trakli/domain/repositories/billing_repository.dart';

@LazySingleton(as: BillingRepository)
class BillingRepositoryImpl implements BillingRepository {
  final BillingRemoteDataSource _remote;

  BillingRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, BillingStatusEntity>> getStatus() {
    return RepositoryErrorHandler.handleApiCall(() async {
      return (await _remote.getStatus()).toEntity();
    });
  }

  @override
  Future<Either<Failure, String>> createCheckout({
    required String plan,
    required String region,
  }) {
    return RepositoryErrorHandler.handleApiCall(
      () => _remote.createCheckout(plan: plan, region: region),
    );
  }

  @override
  Future<Either<Failure, String>> createPortal() {
    return RepositoryErrorHandler.handleApiCall(() => _remote.createPortal());
  }
}
