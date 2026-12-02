part of 'billing_cubit.dart';

@freezed
class BillingState with _$BillingState {
  const factory BillingState({
    required BillingStatusEntity? status,
    required bool isLoading,
    required bool isRedirecting,
    required bool isPurchasing,
    required bool purchaseCompleted,
    required bool awaitingReturn,

    /// True while polling `billing/status` for server `paid_access` after a
    /// store purchase/restore (or Stripe return).
    required bool isSyncingStatus,
    required String? redirectUrl,
    required Failure failure,
    required bool isLoadingOfferings,
    required bool offeringsUnavailable,
    required String? monthlyPrice,
    required String? yearlyPrice,
  }) = _BillingState;

  factory BillingState.initial() => const BillingState(
        status: null,
        isLoading: false,
        isRedirecting: false,
        isPurchasing: false,
        purchaseCompleted: false,
        awaitingReturn: false,
        isSyncingStatus: false,
        redirectUrl: null,
        failure: Failure.none(),
        isLoadingOfferings: false,
        offeringsUnavailable: false,
        monthlyPrice: null,
        yearlyPrice: null,
      );
}
