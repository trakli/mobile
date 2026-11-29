import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/domain/repositories/purchases_repository.dart';

@injectable
class PurchasePlanUseCase implements UseCase<bool, PurchasePlanUseCaseParams> {
  final PurchasesRepository _repository;

  PurchasePlanUseCase(this._repository);

  @override
  Future<Either<Failure, bool>> call(PurchasePlanUseCaseParams params) =>
      _repository.purchasePlan(params.plan);
}

class PurchasePlanUseCaseParams {
  final String plan;

  PurchasePlanUseCaseParams({required this.plan});
}
