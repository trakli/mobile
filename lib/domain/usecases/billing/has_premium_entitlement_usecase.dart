import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/domain/repositories/purchases_repository.dart';

@injectable
class HasPremiumEntitlementUseCase implements UseCase<bool, NoParams> {
  final PurchasesRepository _repository;

  HasPremiumEntitlementUseCase(this._repository);

  @override
  Future<Either<Failure, bool>> call(NoParams params) =>
      _repository.hasPremiumEntitlement();
}
