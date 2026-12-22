import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/constants/plan_constants.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/domain/entities/billing_status_entity.dart';
import 'package:trakli/domain/usecases/billing/create_checkout_usecase.dart';
import 'package:trakli/domain/usecases/billing/create_portal_usecase.dart';
import 'package:trakli/domain/usecases/billing/get_active_plan_usecase.dart';
import 'package:trakli/domain/usecases/billing/get_billing_status_usecase.dart';
import 'package:trakli/domain/usecases/billing/get_offering_prices_usecase.dart';
import 'package:trakli/domain/usecases/billing/get_store_management_url_usecase.dart';
import 'package:trakli/domain/usecases/billing/has_premium_entitlement_usecase.dart';
import 'package:trakli/domain/usecases/billing/invalidate_purchases_cache_usecase.dart';
import 'package:trakli/domain/usecases/billing/purchase_plan_usecase.dart';
import 'package:trakli/domain/usecases/billing/restore_purchases_usecase.dart';
import 'package:trakli/gen/translations/locale_keys.g.dart';

part 'billing_cubit.freezed.dart';
part 'billing_state.dart';

/// What the last Restore purchases attempt turned up.
enum RestoreOutcome { restored, nothingFound }

@injectable
class BillingCubit extends Cubit<BillingState> {
  final GetBillingStatusUseCase _getStatus;
  final CreateCheckoutUseCase _createCheckout;
  final CreatePortalUseCase _createPortal;
  final PurchasePlanUseCase _purchasePlan;
  final RestorePurchasesUseCase _restorePurchases;
  final HasPremiumEntitlementUseCase _hasPremium;
  final GetOfferingPricesUseCase _getOfferingPrices;
  final GetStoreManagementUrlUseCase _getStoreManagementUrl;
  final GetActivePlanUseCase _getActivePlan;
  final InvalidatePurchasesCacheUseCase _invalidatePurchasesCache;

  BillingCubit(
    this._getStatus,
    this._createCheckout,
    this._createPortal,
    this._purchasePlan,
    this._restorePurchases,
    this._hasPremium,
    this._getOfferingPrices,
    this._getStoreManagementUrl,
    this._getActivePlan,
    this._invalidatePurchasesCache,
  ) : super(BillingState.initial());

  static const _resumeRefreshInterval = Duration(minutes: 1);
  DateTime? _lastStatusRead;

  /// Set when the user is sent to the store's subscription page. Coming back
  /// from there is not a purchase (it is usually a look, a cancel or a card
  /// change), so it gets one quiet re-read instead of the purchase poll.
  bool _returningFromStoreManage = false;

  /// Forgets the last account's status so the next isn't judged on it.
  void reset() {
    _lastStatusRead = null;
    _returningFromStoreManage = false;
    emit(BillingState.initial());
  }

  Future<void> load() async {
    _lastStatusRead = DateTime.now();
    emit(state.copyWith(isLoading: true, failure: const Failure.none()));
    // A cancellation or expiry that happened since the last read is only
    // visible once RevenueCat's cached CustomerInfo is dropped.
    await _invalidatePurchasesCache(NoParams());
    final result = await _getStatus(NoParams());
    final premiumResult = await _hasPremium(NoParams());
    final storePremium = premiumResult.fold((_) => false, (v) => v);
    final storeManageUrl = await _readStoreManageUrl();
    final activePlanId = await _readActivePlanId();

    result.fold(
      (failure) {
        // Store entitlement can still drive the UI when billing/status is
        // unavailable (e.g. production API without the cloud/billing routes).
        if (storePremium) {
          emit(state.copyWith(
            isLoading: false,
            status: _withStoreManageUrl(
              _mergePremium(
                state.status ?? _storeOnlyPremiumStatus(),
                storePremium,
              ),
              storeManageUrl,
            ),
            activePlanId: activePlanId,
            failure: const Failure.none(),
          ));
          return;
        }
        emit(state.copyWith(
          isLoading: false,
          activePlanId: activePlanId,
          failure: failure,
        ));
      },
      (status) => emit(state.copyWith(
        isLoading: false,
        status: _withStoreManageUrl(
          _mergePremium(status, storePremium),
          storeManageUrl,
        ),
        activePlanId: activePlanId,
        failure: const Failure.none(),
      )),
    );
  }

  /// The held plan from the store, or null when it cannot be resolved — a
  /// failure here must not claim a plan the user may not be on.
  Future<String?> _readActivePlanId() async {
    final result = await _getActivePlan(NoParams());
    return result.fold((_) => null, (planId) => planId);
  }

  /// Brief optimistic bridge: local RC premium while the webhook lags.
  /// Once the server reports [BillingStatusEntity.paidAccess], that wins.
  BillingStatusEntity _mergePremium(
    BillingStatusEntity status,
    bool storePremium,
  ) {
    if (!storePremium || status.paidAccess) return status;
    // The free limits come with the free status, so lifting paidAccess alone
    // leaves the usage panel still counting a premium account against three
    // wallets. An empty limits object is the unlimited one.
    // The server's plan and source describe the subscription it last saw,
    // which is not the one the store just reported, so drop them.
    return status.copyWith(
      paidAccess: true,
      status: BillingStatuses.active,
      limits: const BillingLimitsEntity(),
      plan: null,
      source: null,
    );
  }

  /// Prefer RevenueCat SDK [managementURL] over server `manage_url`.
  BillingStatusEntity _withStoreManageUrl(
    BillingStatusEntity status,
    String? storeManageUrl,
  ) {
    if (storeManageUrl == null || storeManageUrl.isEmpty) return status;
    return status.copyWith(manageUrl: storeManageUrl);
  }

  Future<String?> _readStoreManageUrl() async {
    final result = await _getStoreManagementUrl(NoParams());
    return result.fold((_) => null, (url) {
      if (url == null || url.isEmpty) return null;
      return url;
    });
  }

  /// Minimal status used when RevenueCat says premium but the server status
  /// endpoint is missing/failing.
  BillingStatusEntity _storeOnlyPremiumStatus() {
    return const BillingStatusEntity(
      paidAccess: true,
      hasBillingAccount: false,
      status: BillingStatuses.active,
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

      // Each attempt must see the store afresh: a purchase, a restore or a
      // cancellation all change entitlements behind RevenueCat's cache.
      await _invalidatePurchasesCache(NoParams());
      final result = await _getStatus(NoParams());
      final premiumResult = await _hasPremium(NoParams());
      final storePremium = premiumResult.fold((_) => false, (v) => v);
      final storeManageUrl = await _readStoreManageUrl();
      final activePlanId = await _readActivePlanId();

      final settled = result.fold(
        (failure) {
          if (attempt == maxAttempts - 1) {
            // Keep store-premium UI quiet when status polling fails (404/network).
            if (storePremium) {
              emit(state.copyWith(
                isSyncingStatus: false,
                isLoading: false,
                status: _withStoreManageUrl(
                  _mergePremium(
                    state.status ?? _storeOnlyPremiumStatus(),
                    storePremium,
                  ),
                  storeManageUrl,
                ),
                activePlanId: activePlanId,
                failure: const Failure.none(),
              ));
            } else {
              emit(state.copyWith(
                isSyncingStatus: false,
                isLoading: false,
                activePlanId: activePlanId,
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
              status: _withStoreManageUrl(status, storeManageUrl),
              activePlanId: activePlanId,
              failure: const Failure.none(),
            ));
            return true;
          }
          emit(state.copyWith(
            isLoading: false,
            status: _withStoreManageUrl(
              _mergePremium(status, storePremium),
              storeManageUrl,
            ),
            activePlanId: activePlanId,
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

  /// Failures / missing current offering → [BillingState.offeringsUnavailable]
  /// (not a snackbar failure).
  Future<void> loadOfferingPrices() async {
    emit(state.copyWith(
      isLoadingOfferings: true,
      offeringsUnavailable: false,
      monthlyPrice: null,
      yearlyPrice: null,
      yearlySavingsPercent: null,
      yearlyPerMonthPrice: null,
      currencyCode: null,
      failure: const Failure.none(),
    ));
    final result = await _getOfferingPrices(NoParams());
    result.fold(
      (_) => emit(state.copyWith(
        isLoadingOfferings: false,
        offeringsUnavailable: true,
        monthlyPrice: null,
        yearlyPrice: null,
        yearlySavingsPercent: null,
        yearlyPerMonthPrice: null,
        currencyCode: null,
      )),
      (prices) => emit(state.copyWith(
        isLoadingOfferings: false,
        offeringsUnavailable: !prices.hasAnyPrice,
        monthlyPrice: prices.monthlyPriceString,
        yearlyPrice: prices.yearlyPriceString,
        yearlySavingsPercent: prices.yearlySavingsPercent,
        yearlyPerMonthPrice: prices.yearlyPricePerMonth,
        currencyCode: prices.currencyCode,
      )),
    );
  }

  Future<void> purchasePlan({required String plan}) async {
    emit(state.copyWith(
      isPurchasing: true,
      purchaseCompleted: false,
      failure: const Failure.none(),
    ));
    final result = await _purchasePlan(PurchasePlanUseCaseParams(plan: plan));
    await result.fold(
      (failure) async {
        // User dismissed the store sheet — clear the spinner, no error snackbar.
        if (failure is CancelFailure) {
          emit(state.copyWith(
            isPurchasing: false,
            failure: const Failure.none(),
          ));
          return;
        }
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
    emit(state.copyWith(
      isPurchasing: true,
      failure: const Failure.none(),
      restoreOutcome: null,
    ));
    final result = await _restorePurchases(NoParams());
    await result.fold(
      (failure) async {
        if (failure is CancelFailure) {
          emit(state.copyWith(
            isPurchasing: false,
            failure: const Failure.none(),
          ));
          return;
        }
        emit(state.copyWith(isPurchasing: false, failure: failure));
      },
      (restored) async {
        // Say which it was. Reporting only failures leaves the common case —
        // a store account with nothing to restore — completely silent.
        emit(state.copyWith(
          isPurchasing: false,
          restoreOutcome:
              restored ? RestoreOutcome.restored : RestoreOutcome.nothingFound,
        ));
        if (restored) {
          await refreshUntilPaid();
        }
      },
    );
  }

  /// Drops the one-shot restore result once the UI has reported it.
  void clearRestoreOutcome() {
    if (state.restoreOutcome == null) return;
    emit(state.copyWith(restoreOutcome: null));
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

  /// Prefers RevenueCat SDK management URL, then server manage_url, then Stripe.
  Future<void> openManage() async {
    final status = state.status;
    if (status == null) return;

    emit(state.copyWith(failure: const Failure.none(), redirectUrl: null));

    final storeManageUrl = await _readStoreManageUrl();
    final manageUrl = (storeManageUrl != null && storeManageUrl.isNotEmpty)
        ? storeManageUrl
        : status.manageUrl;

    if (manageUrl != null && manageUrl.isNotEmpty) {
      _returningFromStoreManage = true;
      emit(state.copyWith(
        status: _withStoreManageUrl(status, storeManageUrl),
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
  /// Stripe, poll until server paid access catches up. Otherwise re-read
  /// quietly: a cancellation, renewal or expiry made in the store while the
  /// app was in the background would leave the shown plan stale.
  Future<void> onAppResumed() async {
    if (_returningFromStoreManage) {
      _returningFromStoreManage = false;
      // They may have cancelled seconds ago, so skip the once-a-minute limit.
      await _refreshOnResume(force: true);
      return;
    }
    if (state.awaitingReturn) {
      _lastStatusRead = DateTime.now();
      emit(state.copyWith(awaitingReturn: false));
      await refreshUntilPaid();
      return;
    }
    await _refreshOnResume();
  }

  /// No spinner and no failure: this runs on every app switch, and the
  /// global listener would turn a failure into a snackbar the user never
  /// asked for. The last known status stays until a read succeeds.
  Future<void> _refreshOnResume({bool force = false}) async {
    // The store's own purchase sheet pauses the app; resuming from it must not
    // race the purchase flow, which polls for itself.
    if (state.status == null ||
        state.isLoading ||
        state.isPurchasing ||
        state.isSyncingStatus) {
      return;
    }
    final now = DateTime.now();
    final last = _lastStatusRead;
    if (!force &&
        last != null &&
        now.difference(last) < _resumeRefreshInterval) {
      return;
    }
    _lastStatusRead = now;

    await _invalidatePurchasesCache(NoParams());
    final result = await _getStatus(NoParams());
    if (isClosed) return;
    final status = result.toNullable();
    if (status == null) return;
    final premiumResult = await _hasPremium(NoParams());
    final storePremium = premiumResult.fold((_) => false, (v) => v);
    final storeManageUrl = await _readStoreManageUrl();
    final activePlanId = await _readActivePlanId();
    if (isClosed) return;
    emit(state.copyWith(
      status: _withStoreManageUrl(
        _mergePremium(status, storePremium),
        storeManageUrl,
      ),
      activePlanId: activePlanId,
    ));
  }
}
