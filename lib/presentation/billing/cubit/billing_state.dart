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

    /// Whole-percent saving of yearly over twelve monthly payments, derived
    /// from the store's own prices. Null when it cannot be proven, and the
    /// paywall then shows a neutral badge instead of a discount claim.
    required int? yearlySavingsPercent,

    /// Yearly price divided by twelve, with the code it is quoted in, so the
    /// yearly plan can show what it costs per month after the discount.
    required double? yearlyPerMonthPrice,
    required String? currencyCode,

    /// Which plan the store says is actually held (`monthly` | `yearly`), so
    /// the paywall can mark that one as current instead of labelling whichever
    /// card happens to be in view. Null when nothing is held, or when the
    /// entitled product is not one of the two the paywall sells.
    required String? activePlanId,

    /// One-shot result of the last Restore purchases tap. A restore that
    /// finds nothing otherwise looks exactly like a button that does not
    /// work, so the UI reports either outcome and then clears this.
    required RestoreOutcome? restoreOutcome,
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
        yearlySavingsPercent: null,
        yearlyPerMonthPrice: null,
        currencyCode: null,
        activePlanId: null,
        restoreOutcome: null,
      );
}

extension BillingStatePlan on BillingState {
  /// The plan to mark as current. The store's answer comes first because it
  /// updates the moment a purchase or switch lands, before the server hears.
  /// The server's answer covers subscriptions the store here cannot see.
  String? get currentPlanId {
    final held = activePlanId;
    if (held != null) return held;
    final s = status;
    if (s == null || !s.paidAccess) return null;
    final plan = s.plan;
    return plan == PlanIds.monthly || plan == PlanIds.yearly ? plan : null;
  }

  /// Paid, but not through a plan this device's store can name: a web
  /// (Stripe) subscription, or one from the other app store. Selling a store
  /// purchase here would start a second subscription. `source` cannot replace
  /// this check, because `store` does not say which of the two stores.
  bool get isManagedElsewhere =>
      (status?.paidAccess ?? false) && activePlanId == null;

  /// [isManagedElsewhere] because of a web (Stripe) subscription, which the
  /// server names for certain. Other cases keep the generic wording: an App
  /// Store subscription on Android looks the same here as a store read that
  /// failed, and naming the wrong store would send the user the wrong way.
  bool get isManagedOnWeb =>
      isManagedElsewhere && status?.source == BillingSources.web;
}
