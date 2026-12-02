import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/domain/repositories/billing_repository.dart';
import 'package:trakli/domain/repositories/purchases_repository.dart';

/// Identifies the RevenueCat user with the server-issued `store_customer_id`
/// UUID from billing status (not the numeric Laravel user id).
@injectable
class IdentifyPurchasesUserUseCase implements UseCase<Unit, NoParams> {
  final BillingRepository _billingRepository;
  final PurchasesRepository _purchasesRepository;

  IdentifyPurchasesUserUseCase(
    this._billingRepository,
    this._purchasesRepository,
  );

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    final statusResult = await _billingRepository.getStatus();
    return statusResult.fold(
      (failure) async => Left(failure),
      (status) async {
        final storeCustomerId = status.storeCustomerId;
        if (storeCustomerId == null || storeCustomerId.isEmpty) {
          return const Left(
            Failure.serverError(
              'Missing store_customer_id from billing status',
            ),
          );
        }
        return _purchasesRepository.logIn(storeCustomerId);
      },
    );
  }
}
