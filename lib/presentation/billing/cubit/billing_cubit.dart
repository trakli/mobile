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
      (failure) => emit(state.copyWith(isLoading: false, failure: failure)),
      (status) => emit(state.copyWith(
        isLoading: false,
        status: _mergePremium(status, storePremium),
        failure: const Failure.none(),
      )),
    );
  }

  BillingStatusEntity _mergePremium(
    BillingStatusEntity status,
    bool storePremium,
  ) {
    if (!storePremium || status.paidAccess) return status;
    return status.copyWith(paidAccess: true, status: 'active');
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
        await load();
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
        await load();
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

  /// Call once the UI has launched [BillingState.redirectUrl].
  void redirectHandled() => emit(state.copyWith(redirectUrl: null));

  /// The app came back to the foreground. If the user had just been sent to
  /// Stripe, refresh: the webhook is the source of truth, not the redirect.
  Future<void> onAppResumed() async {
    if (!state.awaitingReturn) return;
    emit(state.copyWith(awaitingReturn: false));
    await load();
  }
}
