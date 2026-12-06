import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/domain/entities/billing_status_entity.dart';
import 'package:trakli/domain/repositories/billing_repository.dart';

@injectable
class GetBillingStatusUseCase
    implements UseCase<BillingStatusEntity, NoParams> {
  final BillingRepository _repository;

  GetBillingStatusUseCase(this._repository);

  @override
  Future<Either<Failure, BillingStatusEntity>> call(NoParams params) =>
      _repository.getStatus();
}
