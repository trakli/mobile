import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/domain/repositories/purchases_repository.dart';

/// Forces the next store read to come from RevenueCat rather than its cache,
/// so a cancellation or an expiry is seen in the session it happens in.
@injectable
class InvalidatePurchasesCacheUseCase implements UseCase<Unit, NoParams> {
  final PurchasesRepository _repository;

  InvalidatePurchasesCacheUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) =>
      _repository.invalidateCustomerInfoCache();
}
