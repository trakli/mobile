import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/domain/repositories/purchases_repository.dart';

@injectable
class IdentifyPurchasesUserUseCase
    implements UseCase<Unit, IdentifyPurchasesUserParams> {
  final PurchasesRepository _repository;

  IdentifyPurchasesUserUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(IdentifyPurchasesUserParams params) =>
      _repository.logIn(params.appUserId);
}

class IdentifyPurchasesUserParams {
  final String appUserId;

  IdentifyPurchasesUserParams({required this.appUserId});
}
