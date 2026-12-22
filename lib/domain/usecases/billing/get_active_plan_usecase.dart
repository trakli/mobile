import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/domain/repositories/purchases_repository.dart';

@injectable
class GetActivePlanUseCase implements UseCase<String?, NoParams> {
  final PurchasesRepository _repository;

  GetActivePlanUseCase(this._repository);

  @override
  Future<Either<Failure, String?>> call(NoParams params) =>
      _repository.getActivePlanId();
}
