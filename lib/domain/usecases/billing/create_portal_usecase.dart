import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/domain/repositories/billing_repository.dart';

@injectable
class CreatePortalUseCase implements UseCase<String, NoParams> {
  final BillingRepository _repository;

  CreatePortalUseCase(this._repository);

  @override
  Future<Either<Failure, String>> call(NoParams params) =>
      _repository.createPortal();
}
