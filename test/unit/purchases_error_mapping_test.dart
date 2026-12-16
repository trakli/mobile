import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/data/repositories/purchases_repository_impl.dart';

void main() {
  test('a store refusal is a store failure, not a server one', () {
    for (final code in [
      PurchasesErrorCode.storeProblemError,
      PurchasesErrorCode.purchaseNotAllowedError,
      PurchasesErrorCode.purchaseInvalidError,
      PurchasesErrorCode.productNotAvailableForPurchaseError,
      PurchasesErrorCode.ineligibleError,
      PurchasesErrorCode.testStoreSimulatedPurchaseError,
    ]) {
      expect(failureForPurchasesError(code, 'x'), const Failure.storeError(),
          reason: '$code');
    }
  });

  test('a dismissed store sheet is a cancel', () {
    expect(
      failureForPurchasesError(PurchasesErrorCode.purchaseCancelledError, 'x'),
      const Failure.cancel(),
    );
  });

  test('no connection is a network failure', () {
    for (final code in [
      PurchasesErrorCode.networkError,
      PurchasesErrorCode.offlineConnectionError,
    ]) {
      expect(failureForPurchasesError(code, 'x'), const Failure.networkError());
    }
  });

  test('anything else stays a server failure with its detail', () {
    expect(
      failureForPurchasesError(PurchasesErrorCode.unknownBackendError, 'boom'),
      const Failure.serverError('boom'),
    );
  });
}
