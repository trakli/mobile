import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/domain/repositories/purchases_repository.dart';

@injectable
class LogoutPurchasesUserUseCase implements UseCase<Unit, NoParams> {
  final PurchasesRepository _repository;

  LogoutPurchasesUserUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) => _repository.logOut();
}
