// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'billing_status_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

BillingStatusDto _$BillingStatusDtoFromJson(Map<String, dynamic> json) {
  return _BillingStatusDto.fromJson(json);
}

/// @nodoc
mixin _$BillingStatusDto {
  @JsonKey(name: 'paid_access')
  bool get paidAccess => throw _privateConstructorUsedError;
  @JsonKey(name: 'has_billing_account')
  bool get hasBillingAccount => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  @JsonKey(name: 'paid_through')
  String? get paidThrough => throw _privateConstructorUsedError;
  @JsonKey(name: 'store_customer_id')
  String? get storeCustomerId => throw _privateConstructorUsedError;
  @JsonKey(name: 'manage_url')
  String? get manageUrl => throw _privateConstructorUsedError;
  String? get plan => throw _privateConstructorUsedError;
  String? get source => throw _privateConstructorUsedError;
  BillingLimitsDto get limits => throw _privateConstructorUsedError;
  @JsonKey(name: 'ai_usage')
  AiUsageDto get aiUsage => throw _privateConstructorUsedError;

  /// Serializes this BillingStatusDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of BillingStatusDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BillingStatusDtoCopyWith<BillingStatusDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BillingStatusDtoCopyWith<$Res> {
  factory $BillingStatusDtoCopyWith(
          BillingStatusDto value, $Res Function(BillingStatusDto) then) =
      _$BillingStatusDtoCopyWithImpl<$Res, BillingStatusDto>;
  @useResult
  $Res call(
      {@JsonKey(name: 'paid_access') bool paidAccess,
      @JsonKey(name: 'has_billing_account') bool hasBillingAccount,
      String status,
      @JsonKey(name: 'paid_through') String? paidThrough,
      @JsonKey(name: 'store_customer_id') String? storeCustomerId,
      @JsonKey(name: 'manage_url') String? manageUrl,
      String? plan,
      String? source,
      BillingLimitsDto limits,
      @JsonKey(name: 'ai_usage') AiUsageDto aiUsage});

  $BillingLimitsDtoCopyWith<$Res> get limits;
  $AiUsageDtoCopyWith<$Res> get aiUsage;
}

/// @nodoc
class _$BillingStatusDtoCopyWithImpl<$Res, $Val extends BillingStatusDto>
    implements $BillingStatusDtoCopyWith<$Res> {
  _$BillingStatusDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BillingStatusDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? paidAccess = null,
    Object? hasBillingAccount = null,
    Object? status = null,
    Object? paidThrough = freezed,
    Object? storeCustomerId = freezed,
    Object? manageUrl = freezed,
    Object? plan = freezed,
    Object? source = freezed,
    Object? limits = null,
    Object? aiUsage = null,
  }) {
    return _then(_value.copyWith(
      paidAccess: null == paidAccess
          ? _value.paidAccess
          : paidAccess // ignore: cast_nullable_to_non_nullable
              as bool,
      hasBillingAccount: null == hasBillingAccount
          ? _value.hasBillingAccount
          : hasBillingAccount // ignore: cast_nullable_to_non_nullable
              as bool,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      paidThrough: freezed == paidThrough
          ? _value.paidThrough
          : paidThrough // ignore: cast_nullable_to_non_nullable
              as String?,
      storeCustomerId: freezed == storeCustomerId
          ? _value.storeCustomerId
          : storeCustomerId // ignore: cast_nullable_to_non_nullable
              as String?,
      manageUrl: freezed == manageUrl
          ? _value.manageUrl
          : manageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      plan: freezed == plan
          ? _value.plan
          : plan // ignore: cast_nullable_to_non_nullable
              as String?,
      source: freezed == source
          ? _value.source
          : source // ignore: cast_nullable_to_non_nullable
              as String?,
      limits: null == limits
          ? _value.limits
          : limits // ignore: cast_nullable_to_non_nullable
              as BillingLimitsDto,
      aiUsage: null == aiUsage
          ? _value.aiUsage
          : aiUsage // ignore: cast_nullable_to_non_nullable
              as AiUsageDto,
    ) as $Val);
  }

  /// Create a copy of BillingStatusDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $BillingLimitsDtoCopyWith<$Res> get limits {
    return $BillingLimitsDtoCopyWith<$Res>(_value.limits, (value) {
      return _then(_value.copyWith(limits: value) as $Val);
    });
  }

  /// Create a copy of BillingStatusDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AiUsageDtoCopyWith<$Res> get aiUsage {
    return $AiUsageDtoCopyWith<$Res>(_value.aiUsage, (value) {
      return _then(_value.copyWith(aiUsage: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$BillingStatusDtoImplCopyWith<$Res>
    implements $BillingStatusDtoCopyWith<$Res> {
  factory _$$BillingStatusDtoImplCopyWith(_$BillingStatusDtoImpl value,
          $Res Function(_$BillingStatusDtoImpl) then) =
      __$$BillingStatusDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'paid_access') bool paidAccess,
      @JsonKey(name: 'has_billing_account') bool hasBillingAccount,
      String status,
      @JsonKey(name: 'paid_through') String? paidThrough,
      @JsonKey(name: 'store_customer_id') String? storeCustomerId,
      @JsonKey(name: 'manage_url') String? manageUrl,
      String? plan,
      String? source,
      BillingLimitsDto limits,
      @JsonKey(name: 'ai_usage') AiUsageDto aiUsage});

  @override
  $BillingLimitsDtoCopyWith<$Res> get limits;
  @override
  $AiUsageDtoCopyWith<$Res> get aiUsage;
}

/// @nodoc
class __$$BillingStatusDtoImplCopyWithImpl<$Res>
    extends _$BillingStatusDtoCopyWithImpl<$Res, _$BillingStatusDtoImpl>
    implements _$$BillingStatusDtoImplCopyWith<$Res> {
  __$$BillingStatusDtoImplCopyWithImpl(_$BillingStatusDtoImpl _value,
      $Res Function(_$BillingStatusDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of BillingStatusDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? paidAccess = null,
    Object? hasBillingAccount = null,
    Object? status = null,
    Object? paidThrough = freezed,
    Object? storeCustomerId = freezed,
    Object? manageUrl = freezed,
    Object? plan = freezed,
    Object? source = freezed,
    Object? limits = null,
    Object? aiUsage = null,
  }) {
    return _then(_$BillingStatusDtoImpl(
      paidAccess: null == paidAccess
          ? _value.paidAccess
          : paidAccess // ignore: cast_nullable_to_non_nullable
              as bool,
      hasBillingAccount: null == hasBillingAccount
          ? _value.hasBillingAccount
          : hasBillingAccount // ignore: cast_nullable_to_non_nullable
              as bool,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      paidThrough: freezed == paidThrough
          ? _value.paidThrough
          : paidThrough // ignore: cast_nullable_to_non_nullable
              as String?,
      storeCustomerId: freezed == storeCustomerId
          ? _value.storeCustomerId
          : storeCustomerId // ignore: cast_nullable_to_non_nullable
              as String?,
      manageUrl: freezed == manageUrl
          ? _value.manageUrl
          : manageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      plan: freezed == plan
          ? _value.plan
          : plan // ignore: cast_nullable_to_non_nullable
              as String?,
      source: freezed == source
          ? _value.source
          : source // ignore: cast_nullable_to_non_nullable
              as String?,
      limits: null == limits
          ? _value.limits
          : limits // ignore: cast_nullable_to_non_nullable
              as BillingLimitsDto,
      aiUsage: null == aiUsage
          ? _value.aiUsage
          : aiUsage // ignore: cast_nullable_to_non_nullable
              as AiUsageDto,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$BillingStatusDtoImpl extends _BillingStatusDto {
  const _$BillingStatusDtoImpl(
      {@JsonKey(name: 'paid_access') required this.paidAccess,
      @JsonKey(name: 'has_billing_account') required this.hasBillingAccount,
      required this.status,
      @JsonKey(name: 'paid_through') this.paidThrough,
      @JsonKey(name: 'store_customer_id') this.storeCustomerId,
      @JsonKey(name: 'manage_url') this.manageUrl,
      this.plan,
      this.source,
      required this.limits,
      @JsonKey(name: 'ai_usage') required this.aiUsage})
      : super._();

  factory _$BillingStatusDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$BillingStatusDtoImplFromJson(json);

  @override
  @JsonKey(name: 'paid_access')
  final bool paidAccess;
  @override
  @JsonKey(name: 'has_billing_account')
  final bool hasBillingAccount;
  @override
  final String status;
  @override
  @JsonKey(name: 'paid_through')
  final String? paidThrough;
  @override
  @JsonKey(name: 'store_customer_id')
  final String? storeCustomerId;
  @override
  @JsonKey(name: 'manage_url')
  final String? manageUrl;
  @override
  final String? plan;
  @override
  final String? source;
  @override
  final BillingLimitsDto limits;
  @override
  @JsonKey(name: 'ai_usage')
  final AiUsageDto aiUsage;

  @override
  String toString() {
    return 'BillingStatusDto(paidAccess: $paidAccess, hasBillingAccount: $hasBillingAccount, status: $status, paidThrough: $paidThrough, storeCustomerId: $storeCustomerId, manageUrl: $manageUrl, plan: $plan, source: $source, limits: $limits, aiUsage: $aiUsage)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BillingStatusDtoImpl &&
            (identical(other.paidAccess, paidAccess) ||
                other.paidAccess == paidAccess) &&
            (identical(other.hasBillingAccount, hasBillingAccount) ||
                other.hasBillingAccount == hasBillingAccount) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.paidThrough, paidThrough) ||
                other.paidThrough == paidThrough) &&
            (identical(other.storeCustomerId, storeCustomerId) ||
                other.storeCustomerId == storeCustomerId) &&
            (identical(other.manageUrl, manageUrl) ||
                other.manageUrl == manageUrl) &&
            (identical(other.plan, plan) || other.plan == plan) &&
            (identical(other.source, source) || other.source == source) &&
            (identical(other.limits, limits) || other.limits == limits) &&
            (identical(other.aiUsage, aiUsage) || other.aiUsage == aiUsage));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      paidAccess,
      hasBillingAccount,
      status,
      paidThrough,
      storeCustomerId,
      manageUrl,
      plan,
      source,
      limits,
      aiUsage);

  /// Create a copy of BillingStatusDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BillingStatusDtoImplCopyWith<_$BillingStatusDtoImpl> get copyWith =>
      __$$BillingStatusDtoImplCopyWithImpl<_$BillingStatusDtoImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$BillingStatusDtoImplToJson(
      this,
    );
  }
}

abstract class _BillingStatusDto extends BillingStatusDto {
  const factory _BillingStatusDto(
          {@JsonKey(name: 'paid_access') required final bool paidAccess,
          @JsonKey(name: 'has_billing_account')
          required final bool hasBillingAccount,
          required final String status,
          @JsonKey(name: 'paid_through') final String? paidThrough,
          @JsonKey(name: 'store_customer_id') final String? storeCustomerId,
          @JsonKey(name: 'manage_url') final String? manageUrl,
          final String? plan,
          final String? source,
          required final BillingLimitsDto limits,
          @JsonKey(name: 'ai_usage') required final AiUsageDto aiUsage}) =
      _$BillingStatusDtoImpl;
  const _BillingStatusDto._() : super._();

  factory _BillingStatusDto.fromJson(Map<String, dynamic> json) =
      _$BillingStatusDtoImpl.fromJson;

  @override
  @JsonKey(name: 'paid_access')
  bool get paidAccess;
  @override
  @JsonKey(name: 'has_billing_account')
  bool get hasBillingAccount;
  @override
  String get status;
  @override
  @JsonKey(name: 'paid_through')
  String? get paidThrough;
  @override
  @JsonKey(name: 'store_customer_id')
  String? get storeCustomerId;
  @override
  @JsonKey(name: 'manage_url')
  String? get manageUrl;
  @override
  String? get plan;
  @override
  String? get source;
  @override
  BillingLimitsDto get limits;
  @override
  @JsonKey(name: 'ai_usage')
  AiUsageDto get aiUsage;

  /// Create a copy of BillingStatusDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BillingStatusDtoImplCopyWith<_$BillingStatusDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

BillingLimitsDto _$BillingLimitsDtoFromJson(Map<String, dynamic> json) {
  return _BillingLimitsDto.fromJson(json);
}

/// @nodoc
mixin _$BillingLimitsDto {
  int? get wallets => throw _privateConstructorUsedError;
  int? get categories => throw _privateConstructorUsedError;
  @JsonKey(name: 'bank_connections')
  int? get bankConnections => throw _privateConstructorUsedError;

  /// Serializes this BillingLimitsDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of BillingLimitsDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BillingLimitsDtoCopyWith<BillingLimitsDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BillingLimitsDtoCopyWith<$Res> {
  factory $BillingLimitsDtoCopyWith(
          BillingLimitsDto value, $Res Function(BillingLimitsDto) then) =
      _$BillingLimitsDtoCopyWithImpl<$Res, BillingLimitsDto>;
  @useResult
  $Res call(
      {int? wallets,
      int? categories,
      @JsonKey(name: 'bank_connections') int? bankConnections});
}

/// @nodoc
class _$BillingLimitsDtoCopyWithImpl<$Res, $Val extends BillingLimitsDto>
    implements $BillingLimitsDtoCopyWith<$Res> {
  _$BillingLimitsDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BillingLimitsDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? wallets = freezed,
    Object? categories = freezed,
    Object? bankConnections = freezed,
  }) {
    return _then(_value.copyWith(
      wallets: freezed == wallets
          ? _value.wallets
          : wallets // ignore: cast_nullable_to_non_nullable
              as int?,
      categories: freezed == categories
          ? _value.categories
          : categories // ignore: cast_nullable_to_non_nullable
              as int?,
      bankConnections: freezed == bankConnections
          ? _value.bankConnections
          : bankConnections // ignore: cast_nullable_to_non_nullable
              as int?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$BillingLimitsDtoImplCopyWith<$Res>
    implements $BillingLimitsDtoCopyWith<$Res> {
  factory _$$BillingLimitsDtoImplCopyWith(_$BillingLimitsDtoImpl value,
          $Res Function(_$BillingLimitsDtoImpl) then) =
      __$$BillingLimitsDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int? wallets,
      int? categories,
      @JsonKey(name: 'bank_connections') int? bankConnections});
}

/// @nodoc
class __$$BillingLimitsDtoImplCopyWithImpl<$Res>
    extends _$BillingLimitsDtoCopyWithImpl<$Res, _$BillingLimitsDtoImpl>
    implements _$$BillingLimitsDtoImplCopyWith<$Res> {
  __$$BillingLimitsDtoImplCopyWithImpl(_$BillingLimitsDtoImpl _value,
      $Res Function(_$BillingLimitsDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of BillingLimitsDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? wallets = freezed,
    Object? categories = freezed,
    Object? bankConnections = freezed,
  }) {
    return _then(_$BillingLimitsDtoImpl(
      wallets: freezed == wallets
          ? _value.wallets
          : wallets // ignore: cast_nullable_to_non_nullable
              as int?,
      categories: freezed == categories
          ? _value.categories
          : categories // ignore: cast_nullable_to_non_nullable
              as int?,
      bankConnections: freezed == bankConnections
          ? _value.bankConnections
          : bankConnections // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$BillingLimitsDtoImpl extends _BillingLimitsDto {
  const _$BillingLimitsDtoImpl(
      {this.wallets,
      this.categories,
      @JsonKey(name: 'bank_connections') this.bankConnections})
      : super._();

  factory _$BillingLimitsDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$BillingLimitsDtoImplFromJson(json);

  @override
  final int? wallets;
  @override
  final int? categories;
  @override
  @JsonKey(name: 'bank_connections')
  final int? bankConnections;

  @override
  String toString() {
    return 'BillingLimitsDto(wallets: $wallets, categories: $categories, bankConnections: $bankConnections)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BillingLimitsDtoImpl &&
            (identical(other.wallets, wallets) || other.wallets == wallets) &&
            (identical(other.categories, categories) ||
                other.categories == categories) &&
            (identical(other.bankConnections, bankConnections) ||
                other.bankConnections == bankConnections));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, wallets, categories, bankConnections);

  /// Create a copy of BillingLimitsDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BillingLimitsDtoImplCopyWith<_$BillingLimitsDtoImpl> get copyWith =>
      __$$BillingLimitsDtoImplCopyWithImpl<_$BillingLimitsDtoImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$BillingLimitsDtoImplToJson(
      this,
    );
  }
}

abstract class _BillingLimitsDto extends BillingLimitsDto {
  const factory _BillingLimitsDto(
          {final int? wallets,
          final int? categories,
          @JsonKey(name: 'bank_connections') final int? bankConnections}) =
      _$BillingLimitsDtoImpl;
  const _BillingLimitsDto._() : super._();

  factory _BillingLimitsDto.fromJson(Map<String, dynamic> json) =
      _$BillingLimitsDtoImpl.fromJson;

  @override
  int? get wallets;
  @override
  int? get categories;
  @override
  @JsonKey(name: 'bank_connections')
  int? get bankConnections;

  /// Create a copy of BillingLimitsDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BillingLimitsDtoImplCopyWith<_$BillingLimitsDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

AiUsageDto _$AiUsageDtoFromJson(Map<String, dynamic> json) {
  return _AiUsageDto.fromJson(json);
}

/// @nodoc
mixin _$AiUsageDto {
  int get used => throw _privateConstructorUsedError;
  int get allowance => throw _privateConstructorUsedError;
  int get remaining => throw _privateConstructorUsedError;
  @JsonKey(name: 'period_end')
  String? get periodEnd => throw _privateConstructorUsedError;

  /// Serializes this AiUsageDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AiUsageDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AiUsageDtoCopyWith<AiUsageDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AiUsageDtoCopyWith<$Res> {
  factory $AiUsageDtoCopyWith(
          AiUsageDto value, $Res Function(AiUsageDto) then) =
      _$AiUsageDtoCopyWithImpl<$Res, AiUsageDto>;
  @useResult
  $Res call(
      {int used,
      int allowance,
      int remaining,
      @JsonKey(name: 'period_end') String? periodEnd});
}

/// @nodoc
class _$AiUsageDtoCopyWithImpl<$Res, $Val extends AiUsageDto>
    implements $AiUsageDtoCopyWith<$Res> {
  _$AiUsageDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AiUsageDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? used = null,
    Object? allowance = null,
    Object? remaining = null,
    Object? periodEnd = freezed,
  }) {
    return _then(_value.copyWith(
      used: null == used
          ? _value.used
          : used // ignore: cast_nullable_to_non_nullable
              as int,
      allowance: null == allowance
          ? _value.allowance
          : allowance // ignore: cast_nullable_to_non_nullable
              as int,
      remaining: null == remaining
          ? _value.remaining
          : remaining // ignore: cast_nullable_to_non_nullable
              as int,
      periodEnd: freezed == periodEnd
          ? _value.periodEnd
          : periodEnd // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AiUsageDtoImplCopyWith<$Res>
    implements $AiUsageDtoCopyWith<$Res> {
  factory _$$AiUsageDtoImplCopyWith(
          _$AiUsageDtoImpl value, $Res Function(_$AiUsageDtoImpl) then) =
      __$$AiUsageDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int used,
      int allowance,
      int remaining,
      @JsonKey(name: 'period_end') String? periodEnd});
}

/// @nodoc
class __$$AiUsageDtoImplCopyWithImpl<$Res>
    extends _$AiUsageDtoCopyWithImpl<$Res, _$AiUsageDtoImpl>
    implements _$$AiUsageDtoImplCopyWith<$Res> {
  __$$AiUsageDtoImplCopyWithImpl(
      _$AiUsageDtoImpl _value, $Res Function(_$AiUsageDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of AiUsageDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? used = null,
    Object? allowance = null,
    Object? remaining = null,
    Object? periodEnd = freezed,
  }) {
    return _then(_$AiUsageDtoImpl(
      used: null == used
          ? _value.used
          : used // ignore: cast_nullable_to_non_nullable
              as int,
      allowance: null == allowance
          ? _value.allowance
          : allowance // ignore: cast_nullable_to_non_nullable
              as int,
      remaining: null == remaining
          ? _value.remaining
          : remaining // ignore: cast_nullable_to_non_nullable
              as int,
      periodEnd: freezed == periodEnd
          ? _value.periodEnd
          : periodEnd // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$AiUsageDtoImpl extends _AiUsageDto {
  const _$AiUsageDtoImpl(
      {required this.used,
      required this.allowance,
      required this.remaining,
      @JsonKey(name: 'period_end') this.periodEnd})
      : super._();

  factory _$AiUsageDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$AiUsageDtoImplFromJson(json);

  @override
  final int used;
  @override
  final int allowance;
  @override
  final int remaining;
  @override
  @JsonKey(name: 'period_end')
  final String? periodEnd;

  @override
  String toString() {
    return 'AiUsageDto(used: $used, allowance: $allowance, remaining: $remaining, periodEnd: $periodEnd)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AiUsageDtoImpl &&
            (identical(other.used, used) || other.used == used) &&
            (identical(other.allowance, allowance) ||
                other.allowance == allowance) &&
            (identical(other.remaining, remaining) ||
                other.remaining == remaining) &&
            (identical(other.periodEnd, periodEnd) ||
                other.periodEnd == periodEnd));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, used, allowance, remaining, periodEnd);

  /// Create a copy of AiUsageDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AiUsageDtoImplCopyWith<_$AiUsageDtoImpl> get copyWith =>
      __$$AiUsageDtoImplCopyWithImpl<_$AiUsageDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AiUsageDtoImplToJson(
      this,
    );
  }
}

abstract class _AiUsageDto extends AiUsageDto {
  const factory _AiUsageDto(
      {required final int used,
      required final int allowance,
      required final int remaining,
      @JsonKey(name: 'period_end') final String? periodEnd}) = _$AiUsageDtoImpl;
  const _AiUsageDto._() : super._();

  factory _AiUsageDto.fromJson(Map<String, dynamic> json) =
      _$AiUsageDtoImpl.fromJson;

  @override
  int get used;
  @override
  int get allowance;
  @override
  int get remaining;
  @override
  @JsonKey(name: 'period_end')
  String? get periodEnd;

  /// Create a copy of AiUsageDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AiUsageDtoImplCopyWith<_$AiUsageDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
