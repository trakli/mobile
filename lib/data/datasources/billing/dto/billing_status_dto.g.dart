// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'billing_status_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$BillingStatusDtoImpl _$$BillingStatusDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$BillingStatusDtoImpl(
      paidAccess: json['paid_access'] as bool,
      hasBillingAccount: json['has_billing_account'] as bool,
      status: json['status'] as String,
      paidThrough: json['paid_through'] as String?,
      storeCustomerId: json['store_customer_id'] as String?,
      manageUrl: json['manage_url'] as String?,
      plan: json['plan'] as String?,
      source: json['source'] as String?,
      limits: BillingLimitsDto.fromJson(json['limits'] as Map<String, dynamic>),
      aiUsage: AiUsageDto.fromJson(json['ai_usage'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$BillingStatusDtoImplToJson(
        _$BillingStatusDtoImpl instance) =>
    <String, dynamic>{
      'paid_access': instance.paidAccess,
      'has_billing_account': instance.hasBillingAccount,
      'status': instance.status,
      'paid_through': instance.paidThrough,
      'store_customer_id': instance.storeCustomerId,
      'manage_url': instance.manageUrl,
      'plan': instance.plan,
      'source': instance.source,
      'limits': instance.limits.toJson(),
      'ai_usage': instance.aiUsage.toJson(),
    };

_$BillingLimitsDtoImpl _$$BillingLimitsDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$BillingLimitsDtoImpl(
      wallets: (json['wallets'] as num?)?.toInt(),
      categories: (json['categories'] as num?)?.toInt(),
      bankConnections: (json['bank_connections'] as num?)?.toInt(),
    );

Map<String, dynamic> _$$BillingLimitsDtoImplToJson(
        _$BillingLimitsDtoImpl instance) =>
    <String, dynamic>{
      'wallets': instance.wallets,
      'categories': instance.categories,
      'bank_connections': instance.bankConnections,
    };

_$AiUsageDtoImpl _$$AiUsageDtoImplFromJson(Map<String, dynamic> json) =>
    _$AiUsageDtoImpl(
      used: (json['used'] as num).toInt(),
      allowance: (json['allowance'] as num).toInt(),
      remaining: (json['remaining'] as num).toInt(),
      periodEnd: json['period_end'] as String?,
    );

Map<String, dynamic> _$$AiUsageDtoImplToJson(_$AiUsageDtoImpl instance) =>
    <String, dynamic>{
      'used': instance.used,
      'allowance': instance.allowance,
      'remaining': instance.remaining,
      'period_end': instance.periodEnd,
    };
