import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trakli/domain/entities/billing_status_entity.dart';
import 'package:trakli/presentation/billing/cubit/billing_cubit.dart';

/// A capability whose ceiling the paid plan lifts.
enum PremiumFeature { wallets, categories, bankConnections }

/// Answers "is there room for one more?" from the account's plan limits.
///
/// Limits come from the server ([BillingStatusEntity.limits]). A null limit —
/// and a status that has not loaded yet — counts as unlimited, so the UI never
/// blocks the user because billing data is missing or offline.
class PlanGate {
  final BillingStatusEntity? status;

  const PlanGate(this.status);

  bool get paidAccess => status?.paidAccess ?? false;

  /// The ceiling for [feature], or null when it is unlimited.
  int? limitFor(PremiumFeature feature) {
    if (paidAccess) return null;
    final limits = status?.limits;
    if (limits == null) return null;
    return switch (feature) {
      PremiumFeature.wallets => limits.wallets,
      PremiumFeature.categories => limits.categories,
      PremiumFeature.bankConnections => limits.bankConnections,
    };
  }

  bool isUnlimited(PremiumFeature feature) => limitFor(feature) == null;

  /// True once [used] has reached the ceiling: the next add is blocked.
  bool isAtLimit(PremiumFeature feature, int used) {
    final limit = limitFor(feature);
    return limit != null && used >= limit;
  }

  /// True on the last free slot — worth flagging, but nothing is blocked yet.
  bool isNearLimit(PremiumFeature feature, int used) {
    final limit = limitFor(feature);
    return limit != null && used == limit - 1;
  }

  /// Slots left before the ceiling, or null when unlimited.
  int? remaining(PremiumFeature feature, int used) {
    final limit = limitFor(feature);
    if (limit == null) return null;
    return used >= limit ? 0 : limit - used;
  }

  /// Whether the account may send another AI message from the client.
  ///
  /// Fail open when status is missing. Paid accounts are not client-blocked
  /// (the server still owns hard AI quotas). Free accounts need remaining > 0.
  bool get canUseAi {
    final current = status;
    if (current == null) return true;
    if (current.paidAccess) return true;
    return current.aiUsage.remaining > 0;
  }
}

extension PlanGateContext on BuildContext {
  /// Plan limits, rebuilding the caller when billing status changes.
  PlanGate get planGate => PlanGate(watch<BillingCubit>().state.status);

  /// Plan limits read once — for callbacks, not for `build`.
  PlanGate get planGateOnce => PlanGate(read<BillingCubit>().state.status);
}
