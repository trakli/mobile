import 'package:trakli/core/constants/plan_constants.dart';
import 'package:trakli/core/sync/sync_plan_gate.dart';
import 'package:trakli/domain/entities/subscription_entity.dart';

/// Whether the plans catalogue says this account's plan includes device sync.
///
/// Returns null when the catalogue cannot answer, and the app falls back to
/// learning the hard way: the server refuses a request with 402 and
/// [SyncPlanGate.isRefusal] catches it. Answering early only replaces the
/// guess that precedes that first refusal, never the refusal itself.
///
/// A null is deliberate in three cases, because a wrong `false` would cancel
/// sync for someone entitled to it:
///
///  * the catalogue has not loaded yet, or billing status is unknown;
///  * no plan declares a `feature_keys` entry, which is how a backend that
///    predates those keys looks — absent is not the same as empty;
///  * the catalogue holds no free plan to read the unpaid entitlement from.
///
/// A paid account is never judged here. It may hold an entitlement the
/// catalogue does not describe, so lifting the gate stays with the billing
/// status that `SyncPlanPrompt` already listens to.
bool? planCatalogueAllowsSync({
  required SubscriptionEntity? subscription,
  required bool? paidAccess,
}) {
  if (subscription == null || paidAccess == null) return null;

  final declaresKeys =
      subscription.plans.any((plan) => plan.featureKeys.isNotEmpty);
  if (!declaresKeys) return null;

  if (paidAccess) return true;

  for (final plan in subscription.plans) {
    if (plan.id == PlanIds.free) {
      return plan.featureKeys.contains(SyncPlanGate.feature);
    }
  }
  return null;
}

/// What the app does once the server has refused to sync this device.
enum SyncRefusalResponse {
  /// Billing status not loaded yet: decide when it arrives, not on a guess.
  wait,

  /// Paid, so the refusal is a server error: keep retrying, show paused.
  paused,

  offerUpgrade,
}

SyncRefusalResponse syncRefusalResponse({required bool? paidAccess}) =>
    switch (paidAccess) {
      null => SyncRefusalResponse.wait,
      true => SyncRefusalResponse.paused,
      false => SyncRefusalResponse.offerUpgrade,
    };
