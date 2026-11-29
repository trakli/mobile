import 'package:freezed_annotation/freezed_annotation.dart';

part 'billing_status_entity.freezed.dart';

/// Account-level billing state. The server decides entitlement; the app only
/// reflects it. A `null` limit means unlimited.
@freezed
class BillingStatusEntity with _$BillingStatusEntity {
  const factory BillingStatusEntity({
    required bool paidAccess,
    required bool hasBillingAccount,
    required String status,
    DateTime? paidThrough,
    required BillingLimitsEntity limits,
    required AiUsageEntity aiUsage,
  }) = _BillingStatusEntity;
}

@freezed
class BillingLimitsEntity with _$BillingLimitsEntity {
  const factory BillingLimitsEntity({
    int? wallets,
    int? categories,
    int? bankConnections,
  }) = _BillingLimitsEntity;
}

@freezed
class AiUsageEntity with _$AiUsageEntity {
  const factory AiUsageEntity({
    required int used,
    required int allowance,
    required int remaining,
    DateTime? periodEnd,
  }) = _AiUsageEntity;
}
