import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/domain/repositories/billing_repository.dart';

@injectable
class CreateCheckoutUseCase
    implements UseCase<String, CreateCheckoutUseCaseParams> {
  final BillingRepository _repository;

  CreateCheckoutUseCase(this._repository);

  @override
  Future<Either<Failure, String>> call(CreateCheckoutUseCaseParams params) =>
      _repository.createCheckout(plan: params.plan, region: params.region);
}

class CreateCheckoutUseCaseParams {
  final String plan;
  final String region;

  CreateCheckoutUseCaseParams({required this.plan, required this.region});
}
