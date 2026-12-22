import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/domain/repositories/auth_repository.dart';

/// Whether any change is unsynced, counting retrying and quarantined ones.
@injectable
class HasUnsyncedChangesUseCase implements UseCase<bool, NoParams> {
  final AuthRepository _repository;

  HasUnsyncedChangesUseCase(this._repository);

  @override
  Future<Either<Failure, bool>> call(NoParams params) {
    return _repository.hasUnsyncedChanges();
  }
}
