import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/domain/repositories/auth_repository.dart';

@injectable
class CancelSignInUseCase implements UseCase<Unit, NoParams> {
  final AuthRepository _repository;

  CancelSignInUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    await _repository.cancelPendingSignIn();
    return const Right(unit);
  }
}
