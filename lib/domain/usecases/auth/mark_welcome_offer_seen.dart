import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/domain/repositories/auth_repository.dart';

@injectable
class MarkWelcomeOfferSeen implements UseCase<Unit, NoParams> {
  final AuthRepository _repository;

  MarkWelcomeOfferSeen(this._repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) {
    return _repository.markWelcomeOfferSeen();
  }
}
