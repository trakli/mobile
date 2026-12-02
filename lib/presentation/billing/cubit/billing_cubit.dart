import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/domain/entities/billing_status_entity.dart';
import 'package:trakli/domain/usecases/billing/create_checkout_usecase.dart';
import 'package:trakli/domain/usecases/billing/create_portal_usecase.dart';
import 'package:trakli/domain/usecases/billing/get_billing_status_usecase.dart';
import 'package:trakli/domain/usecases/billing/get_offering_prices_usecase.dart';
import 'package:trakli/domain/usecases/billing/has_premium_entitlement_usecase.dart';
import 'package:trakli/domain/usecases/billing/purchase_plan_usecase.dart';
import 'package:trakli/domain/usecases/billing/restore_purchases_usecase.dart';
import 'package:trakli/gen/translations/locale_keys.g.dart';

part 'billing_cubit.freezed.dart';
part 'billing_state.dart';

@injectable
class BillingCubit extends Cubit<BillingState> {
  final GetBillingStatusUseCase _getStatus;
  final CreateCheckoutUseCase _createCheckout;
  final CreatePortalUseCase _createPortal;
  final PurchasePlanUseCase _purchasePlan;
  final RestorePurchasesUseCase _restorePurchases;
  final HasPremiumEntitlementUseCase _hasPremium;
  final GetOfferingPricesUseCase _getOfferingPrices;

  BillingCubit(
    this._getStatus,
    this._createCheckout,
    this._createPortal,
    this._purchasePlan,
    this._restorePurchases,
    this._hasPremium,
    this._getOfferingPrices,
  ) : super(BillingState.initial());

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, failure: const Failure.none()));
    final result = await _getStatus(NoParams());
    final premiumResult = await _hasPremium(NoParams());
    final storePremium = premiumResult.fold((_) => false, (v) => v);

    result.fold(
      (failure) {
        // Store entitlement can still drive the UI when billing/status is
        // unavailable (e.g. production API without the cloud/billing routes).
        if (storePremium) {
          emit(state.copyWith(
            isLoading: false,
            status: _mergePremium(
              state.status ?? _storeOnlyPremiumStatus(),
              storePremium,
            ),
            failure: const Failure.none(),
          ));
          return;
        }
        emit(state.copyWith(isLoading: false, failure: failure));
      },
      (status) => emit(state.copyWith(
        isLoading: false,
        status: _mergePremium(status, storePremium),
        failure: const Failure.none(),
      )),
    );
  }

  /// Brief optimistic bridge: local RC premium while the webhook lags.
  /// Once the server reports [BillingStatusEntity.paidAccess], that wins.
  BillingStatusEntity _mergePremium(
    BillingStatusEntity status,
    bool storePremium,
  ) {
    if (!storePremium || status.paidAccess) return status;
    return status.copyWith(paidAccess: true, status: 'active');
  }

  /// Minimal status used when RevenueCat says premium but the server status
  /// endpoint is missing/failing.
  BillingStatusEntity _storeOnlyPremiumStatus() {
    return const BillingStatusEntity(
      paidAccess: true,
      hasBillingAccount: false,
      status: 'active',
      limits: BillingLimitsEntity(),
      aiUsage: AiUsageEntity(used: 0, allowance: 0, remaining: 0),
    );
  }

  /// Re-fetches billing status until the server reports paid access, or
  /// [maxAttempts] is exhausted. Uses local RC premium only as a temporary UI
  /// bridge while [BillingState.isSyncingStatus] is true.
  Future<void> refreshUntilPaid({
    int maxAttempts = 5,
    Duration delay = const Duration(milliseconds: 1500),
  }) async {
    emit(state.copyWith(
      isSyncingStatus: true,
      failure: const Failure.none(),
    ));

    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      if (attempt > 0) {
        await Future<void>.delayed(delay);
      }
      if (isClosed) return;

      final result = await _getStatus(NoParams());
      final premiumResult = await _hasPremium(NoParams());
      final storePremium = premiumResult.fold((_) => false, (v) => v);

      final settled = result.fold(
        (failure) {
          if (attempt == maxAttempts - 1) {
            // Keep store-premium UI quiet when status polling fails (404/network).
            if (storePremium) {
              emit(state.copyWith(
                isSyncingStatus: false,
                isLoading: false,
                status: _mergePremium(
                  state.status ?? _storeOnlyPremiumStatus(),
                  storePremium,
                ),
                failure: const Failure.none(),
              ));
            } else {
              emit(state.copyWith(
                isSyncingStatus: false,
                isLoading: false,
                failure: failure,
              ));
            }
          }
          return false;
        },
        (status) {
          if (status.paidAccess) {
            emit(state.copyWith(
              isSyncingStatus: false,
              isLoading: false,
              status: status,
              failure: const Failure.none(),
            ));
            return true;
          }
          emit(state.copyWith(
            isLoading: false,
            status: _mergePremium(status, storePremium),
            failure: const Failure.none(),
          ));
          return false;
        },
      );
      if (settled) return;
    }

    if (!isClosed) {
      emit(state.copyWith(isSyncingStatus: false));
    }
  }

  /// Loads store prices from RevenueCat `offerings.current`.
  /// Failures / missing current offering → [BillingState.offeringsUnavailable]
  /// (not a snackbar failure).
  Future<void> loadOfferingPrices() async {
    emit(state.copyWith(
      isLoadingOfferings: true,
      offeringsUnavailable: false,
      monthlyPrice: null,
      yearlyPrice: null,
      failure: const Failure.none(),
    ));
    final result = await _getOfferingPrices(NoParams());
    result.fold(
      (_) => emit(state.copyWith(
        isLoadingOfferings: false,
        offeringsUnavailable: true,
        monthlyPrice: null,
        yearlyPrice: null,
      )),
      (prices) => emit(state.copyWith(
        isLoadingOfferings: false,
        offeringsUnavailable: !prices.hasAnyPrice,
        monthlyPrice: prices.monthlyPriceString,
        yearlyPrice: prices.yearlyPriceString,
      )),
    );
  }

  /// Store / Test Store purchase via RevenueCat (`monthly` | `yearly`).
  Future<void> purchasePlan({required String plan}) async {
    emit(state.copyWith(
      isPurchasing: true,
      purchaseCompleted: false,
      failure: const Failure.none(),
    ));
    final result = await _purchasePlan(PurchasePlanUseCaseParams(plan: plan));
    await result.fold(
      (failure) async {
        emit(state.copyWith(isPurchasing: false, failure: failure));
      },
      (isPremium) async {
        emit(state.copyWith(
          isPurchasing: false,
          purchaseCompleted: isPremium,
        ));
        if (isPremium) {
          await refreshUntilPaid();
        } else {
          await load();
        }
      },
    );
  }

  Future<void> restorePurchases() async {
    emit(state.copyWith(isPurchasing: true, failure: const Failure.none()));
    final result = await _restorePurchases(NoParams());
    await result.fold(
      (failure) async {
        emit(state.copyWith(isPurchasing: false, failure: failure));
      },
      (_) async {
        emit(state.copyWith(isPurchasing: false));
        await refreshUntilPaid();
      },
    );
  }

  Future<void> startCheckout({
    required String plan,
    required String region,
  }) async {
    emit(state.copyWith(
      isRedirecting: true,
      failure: const Failure.none(),
      redirectUrl: null,
    ));
    final result = await _createCheckout(
      CreateCheckoutUseCaseParams(plan: plan, region: region),
    );
    result.fold(
      (failure) => emit(state.copyWith(isRedirecting: false, failure: failure)),
      (url) => emit(state.copyWith(
        isRedirecting: false,
        redirectUrl: url,
        awaitingReturn: true,
      )),
    );
  }

  Future<void> openPortal() async {
    emit(state.copyWith(
      isRedirecting: true,
      failure: const Failure.none(),
      redirectUrl: null,
    ));
    final result = await _createPortal(NoParams());
    result.fold(
      (failure) => emit(state.copyWith(isRedirecting: false, failure: failure)),
      (url) => emit(state.copyWith(
        isRedirecting: false,
        redirectUrl: url,
        awaitingReturn: true,
      )),
    );
  }

  /// Prefers store [BillingStatusEntity.manageUrl], then Stripe portal.
  Future<void> openManage() async {
    final status = state.status;
    if (status == null) return;

    final manageUrl = status.manageUrl;
    if (manageUrl != null && manageUrl.isNotEmpty) {
      emit(state.copyWith(
        failure: const Failure.none(),
        redirectUrl: manageUrl,
      ));
      return;
    }

    if (status.hasBillingAccount) {
      await openPortal();
      return;
    }

    emit(state.copyWith(
      failure: Failure.badRequest(error: LocaleKeys.manageUnavailable.tr()),
    ));
  }

  /// Call once the UI has launched [BillingState.redirectUrl].
  void redirectHandled() => emit(state.copyWith(redirectUrl: null));

  /// The app came back to the foreground. If the user had just been sent to
  /// Stripe, poll until server paid access catches up.
  Future<void> onAppResumed() async {
    if (!state.awaitingReturn) return;
    emit(state.copyWith(awaitingReturn: false));
    await refreshUntilPaid();
  }
}
