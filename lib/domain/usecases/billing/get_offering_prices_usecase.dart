import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/domain/entities/store_offering_prices.dart';
import 'package:trakli/domain/repositories/purchases_repository.dart';

@injectable
class GetOfferingPricesUseCase
    implements UseCase<StoreOfferingPrices, NoParams> {
  final PurchasesRepository _repository;

  GetOfferingPricesUseCase(this._repository);

  @override
  Future<Either<Failure, StoreOfferingPrices>> call(NoParams params) =>
      _repository.getCurrentOfferingPrices();
}
