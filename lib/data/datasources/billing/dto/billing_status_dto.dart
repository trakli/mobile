import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:trakli/domain/entities/billing_status_entity.dart';

part 'billing_status_dto.freezed.dart';
part 'billing_status_dto.g.dart';

@freezed
class BillingStatusDto with _$BillingStatusDto {
  const factory BillingStatusDto({
    @JsonKey(name: 'paid_access') required bool paidAccess,
    @JsonKey(name: 'has_billing_account') required bool hasBillingAccount,
    required String status,
    @JsonKey(name: 'paid_through') String? paidThrough,
    @JsonKey(name: 'store_customer_id') String? storeCustomerId,
    @JsonKey(name: 'manage_url') String? manageUrl,
    required BillingLimitsDto limits,
    @JsonKey(name: 'ai_usage') required AiUsageDto aiUsage,
  }) = _BillingStatusDto;

  factory BillingStatusDto.fromJson(Map<String, dynamic> json) =>
      _$BillingStatusDtoFromJson(json);

  const BillingStatusDto._();

  BillingStatusEntity toEntity() => BillingStatusEntity(
        paidAccess: paidAccess,
        hasBillingAccount: hasBillingAccount,
        status: status,
        paidThrough:
            paidThrough == null ? null : DateTime.tryParse(paidThrough!),
        storeCustomerId: storeCustomerId,
        manageUrl: manageUrl,
        limits: limits.toEntity(),
        aiUsage: aiUsage.toEntity(),
      );
}

@freezed
class BillingLimitsDto with _$BillingLimitsDto {
  const factory BillingLimitsDto({
    int? wallets,
    int? categories,
    @JsonKey(name: 'bank_connections') int? bankConnections,
  }) = _BillingLimitsDto;

  factory BillingLimitsDto.fromJson(Map<String, dynamic> json) =>
      _$BillingLimitsDtoFromJson(json);

  const BillingLimitsDto._();

  BillingLimitsEntity toEntity() => BillingLimitsEntity(
        wallets: wallets,
        categories: categories,
        bankConnections: bankConnections,
      );
}

@freezed
class AiUsageDto with _$AiUsageDto {
  const factory AiUsageDto({
    required int used,
    required int allowance,
    required int remaining,
    @JsonKey(name: 'period_end') String? periodEnd,
  }) = _AiUsageDto;

  factory AiUsageDto.fromJson(Map<String, dynamic> json) =>
      _$AiUsageDtoFromJson(json);

  const AiUsageDto._();

  AiUsageEntity toEntity() => AiUsageEntity(
        used: used,
        allowance: allowance,
        remaining: remaining,
        periodEnd: periodEnd == null ? null : DateTime.tryParse(periodEnd!),
      );
}
