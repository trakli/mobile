import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/domain/repositories/purchases_repository.dart';

@injectable
class GetStoreManagementUrlUseCase implements UseCase<String?, NoParams> {
  final PurchasesRepository _repository;

  GetStoreManagementUrlUseCase(this._repository);

  @override
  Future<Either<Failure, String?>> call(NoParams params) =>
      _repository.getManagementUrl();
}
