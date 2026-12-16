// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'billing_status_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$BillingStatusEntity {
  bool get paidAccess => throw _privateConstructorUsedError;
  bool get hasBillingAccount => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  DateTime? get paidThrough => throw _privateConstructorUsedError;

  /// Stable UUID from the server for RevenueCat `Purchases.logIn`.
  String? get storeCustomerId => throw _privateConstructorUsedError;

  /// Store subscription management URL when the user is on an app-store plan.
  String? get manageUrl => throw _privateConstructorUsedError;

  /// `monthly` | `yearly` for the account's latest subscription. The server
  /// keeps reporting it after that subscription ends, so it only means a
  /// held plan while [paidAccess] is true.
  String? get plan => throw _privateConstructorUsedError;

  /// [BillingSources] value for that same subscription, with the same
  /// caveat as [plan].
  String? get source => throw _privateConstructorUsedError;
  BillingLimitsEntity get limits => throw _privateConstructorUsedError;
  AiUsageEntity get aiUsage => throw _privateConstructorUsedError;

  /// Create a copy of BillingStatusEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BillingStatusEntityCopyWith<BillingStatusEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BillingStatusEntityCopyWith<$Res> {
  factory $BillingStatusEntityCopyWith(
          BillingStatusEntity value, $Res Function(BillingStatusEntity) then) =
      _$BillingStatusEntityCopyWithImpl<$Res, BillingStatusEntity>;
  @useResult
  $Res call(
      {bool paidAccess,
      bool hasBillingAccount,
      String status,
      DateTime? paidThrough,
      String? storeCustomerId,
      String? manageUrl,
      String? plan,
      String? source,
      BillingLimitsEntity limits,
      AiUsageEntity aiUsage});

  $BillingLimitsEntityCopyWith<$Res> get limits;
  $AiUsageEntityCopyWith<$Res> get aiUsage;
}

/// @nodoc
class _$BillingStatusEntityCopyWithImpl<$Res, $Val extends BillingStatusEntity>
    implements $BillingStatusEntityCopyWith<$Res> {
  _$BillingStatusEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BillingStatusEntity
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
              as DateTime?,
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
              as BillingLimitsEntity,
      aiUsage: null == aiUsage
          ? _value.aiUsage
          : aiUsage // ignore: cast_nullable_to_non_nullable
              as AiUsageEntity,
    ) as $Val);
  }

  /// Create a copy of BillingStatusEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $BillingLimitsEntityCopyWith<$Res> get limits {
    return $BillingLimitsEntityCopyWith<$Res>(_value.limits, (value) {
      return _then(_value.copyWith(limits: value) as $Val);
    });
  }

  /// Create a copy of BillingStatusEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AiUsageEntityCopyWith<$Res> get aiUsage {
    return $AiUsageEntityCopyWith<$Res>(_value.aiUsage, (value) {
      return _then(_value.copyWith(aiUsage: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$BillingStatusEntityImplCopyWith<$Res>
    implements $BillingStatusEntityCopyWith<$Res> {
  factory _$$BillingStatusEntityImplCopyWith(_$BillingStatusEntityImpl value,
          $Res Function(_$BillingStatusEntityImpl) then) =
      __$$BillingStatusEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool paidAccess,
      bool hasBillingAccount,
      String status,
      DateTime? paidThrough,
      String? storeCustomerId,
      String? manageUrl,
      String? plan,
      String? source,
      BillingLimitsEntity limits,
      AiUsageEntity aiUsage});

  @override
  $BillingLimitsEntityCopyWith<$Res> get limits;
  @override
  $AiUsageEntityCopyWith<$Res> get aiUsage;
}

/// @nodoc
class __$$BillingStatusEntityImplCopyWithImpl<$Res>
    extends _$BillingStatusEntityCopyWithImpl<$Res, _$BillingStatusEntityImpl>
    implements _$$BillingStatusEntityImplCopyWith<$Res> {
  __$$BillingStatusEntityImplCopyWithImpl(_$BillingStatusEntityImpl _value,
      $Res Function(_$BillingStatusEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of BillingStatusEntity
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
    return _then(_$BillingStatusEntityImpl(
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
              as DateTime?,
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
              as BillingLimitsEntity,
      aiUsage: null == aiUsage
          ? _value.aiUsage
          : aiUsage // ignore: cast_nullable_to_non_nullable
              as AiUsageEntity,
    ));
  }
}

/// @nodoc

class _$BillingStatusEntityImpl implements _BillingStatusEntity {
  const _$BillingStatusEntityImpl(
      {required this.paidAccess,
      required this.hasBillingAccount,
      required this.status,
      this.paidThrough,
      this.storeCustomerId,
      this.manageUrl,
      this.plan,
      this.source,
      required this.limits,
      required this.aiUsage});

  @override
  final bool paidAccess;
  @override
  final bool hasBillingAccount;
  @override
  final String status;
  @override
  final DateTime? paidThrough;

  /// Stable UUID from the server for RevenueCat `Purchases.logIn`.
  @override
  final String? storeCustomerId;

  /// Store subscription management URL when the user is on an app-store plan.
  @override
  final String? manageUrl;

  /// `monthly` | `yearly` for the account's latest subscription. The server
  /// keeps reporting it after that subscription ends, so it only means a
  /// held plan while [paidAccess] is true.
  @override
  final String? plan;

  /// [BillingSources] value for that same subscription, with the same
  /// caveat as [plan].
  @override
  final String? source;
  @override
  final BillingLimitsEntity limits;
  @override
  final AiUsageEntity aiUsage;

  @override
  String toString() {
    return 'BillingStatusEntity(paidAccess: $paidAccess, hasBillingAccount: $hasBillingAccount, status: $status, paidThrough: $paidThrough, storeCustomerId: $storeCustomerId, manageUrl: $manageUrl, plan: $plan, source: $source, limits: $limits, aiUsage: $aiUsage)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BillingStatusEntityImpl &&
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

  /// Create a copy of BillingStatusEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BillingStatusEntityImplCopyWith<_$BillingStatusEntityImpl> get copyWith =>
      __$$BillingStatusEntityImplCopyWithImpl<_$BillingStatusEntityImpl>(
          this, _$identity);
}

abstract class _BillingStatusEntity implements BillingStatusEntity {
  const factory _BillingStatusEntity(
      {required final bool paidAccess,
      required final bool hasBillingAccount,
      required final String status,
      final DateTime? paidThrough,
      final String? storeCustomerId,
      final String? manageUrl,
      final String? plan,
      final String? source,
      required final BillingLimitsEntity limits,
      required final AiUsageEntity aiUsage}) = _$BillingStatusEntityImpl;

  @override
  bool get paidAccess;
  @override
  bool get hasBillingAccount;
  @override
  String get status;
  @override
  DateTime? get paidThrough;

  /// Stable UUID from the server for RevenueCat `Purchases.logIn`.
  @override
  String? get storeCustomerId;

  /// Store subscription management URL when the user is on an app-store plan.
  @override
  String? get manageUrl;

  /// `monthly` | `yearly` for the account's latest subscription. The server
  /// keeps reporting it after that subscription ends, so it only means a
  /// held plan while [paidAccess] is true.
  @override
  String? get plan;

  /// [BillingSources] value for that same subscription, with the same
  /// caveat as [plan].
  @override
  String? get source;
  @override
  BillingLimitsEntity get limits;
  @override
  AiUsageEntity get aiUsage;

  /// Create a copy of BillingStatusEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BillingStatusEntityImplCopyWith<_$BillingStatusEntityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$BillingLimitsEntity {
  int? get wallets => throw _privateConstructorUsedError;
  int? get categories => throw _privateConstructorUsedError;
  int? get bankConnections => throw _privateConstructorUsedError;

  /// Create a copy of BillingLimitsEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BillingLimitsEntityCopyWith<BillingLimitsEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BillingLimitsEntityCopyWith<$Res> {
  factory $BillingLimitsEntityCopyWith(
          BillingLimitsEntity value, $Res Function(BillingLimitsEntity) then) =
      _$BillingLimitsEntityCopyWithImpl<$Res, BillingLimitsEntity>;
  @useResult
  $Res call({int? wallets, int? categories, int? bankConnections});
}

/// @nodoc
class _$BillingLimitsEntityCopyWithImpl<$Res, $Val extends BillingLimitsEntity>
    implements $BillingLimitsEntityCopyWith<$Res> {
  _$BillingLimitsEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BillingLimitsEntity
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
abstract class _$$BillingLimitsEntityImplCopyWith<$Res>
    implements $BillingLimitsEntityCopyWith<$Res> {
  factory _$$BillingLimitsEntityImplCopyWith(_$BillingLimitsEntityImpl value,
          $Res Function(_$BillingLimitsEntityImpl) then) =
      __$$BillingLimitsEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int? wallets, int? categories, int? bankConnections});
}

/// @nodoc
class __$$BillingLimitsEntityImplCopyWithImpl<$Res>
    extends _$BillingLimitsEntityCopyWithImpl<$Res, _$BillingLimitsEntityImpl>
    implements _$$BillingLimitsEntityImplCopyWith<$Res> {
  __$$BillingLimitsEntityImplCopyWithImpl(_$BillingLimitsEntityImpl _value,
      $Res Function(_$BillingLimitsEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of BillingLimitsEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? wallets = freezed,
    Object? categories = freezed,
    Object? bankConnections = freezed,
  }) {
    return _then(_$BillingLimitsEntityImpl(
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

class _$BillingLimitsEntityImpl implements _BillingLimitsEntity {
  const _$BillingLimitsEntityImpl(
      {this.wallets, this.categories, this.bankConnections});

  @override
  final int? wallets;
  @override
  final int? categories;
  @override
  final int? bankConnections;

  @override
  String toString() {
    return 'BillingLimitsEntity(wallets: $wallets, categories: $categories, bankConnections: $bankConnections)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BillingLimitsEntityImpl &&
            (identical(other.wallets, wallets) || other.wallets == wallets) &&
            (identical(other.categories, categories) ||
                other.categories == categories) &&
            (identical(other.bankConnections, bankConnections) ||
                other.bankConnections == bankConnections));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, wallets, categories, bankConnections);

  /// Create a copy of BillingLimitsEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BillingLimitsEntityImplCopyWith<_$BillingLimitsEntityImpl> get copyWith =>
      __$$BillingLimitsEntityImplCopyWithImpl<_$BillingLimitsEntityImpl>(
          this, _$identity);
}

abstract class _BillingLimitsEntity implements BillingLimitsEntity {
  const factory _BillingLimitsEntity(
      {final int? wallets,
      final int? categories,
      final int? bankConnections}) = _$BillingLimitsEntityImpl;

  @override
  int? get wallets;
  @override
  int? get categories;
  @override
  int? get bankConnections;

  /// Create a copy of BillingLimitsEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BillingLimitsEntityImplCopyWith<_$BillingLimitsEntityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$AiUsageEntity {
  int get used => throw _privateConstructorUsedError;
  int get allowance => throw _privateConstructorUsedError;
  int get remaining => throw _privateConstructorUsedError;
  DateTime? get periodEnd => throw _privateConstructorUsedError;

  /// Create a copy of AiUsageEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AiUsageEntityCopyWith<AiUsageEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AiUsageEntityCopyWith<$Res> {
  factory $AiUsageEntityCopyWith(
          AiUsageEntity value, $Res Function(AiUsageEntity) then) =
      _$AiUsageEntityCopyWithImpl<$Res, AiUsageEntity>;
  @useResult
  $Res call({int used, int allowance, int remaining, DateTime? periodEnd});
}

/// @nodoc
class _$AiUsageEntityCopyWithImpl<$Res, $Val extends AiUsageEntity>
    implements $AiUsageEntityCopyWith<$Res> {
  _$AiUsageEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AiUsageEntity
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
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AiUsageEntityImplCopyWith<$Res>
    implements $AiUsageEntityCopyWith<$Res> {
  factory _$$AiUsageEntityImplCopyWith(
          _$AiUsageEntityImpl value, $Res Function(_$AiUsageEntityImpl) then) =
      __$$AiUsageEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int used, int allowance, int remaining, DateTime? periodEnd});
}

/// @nodoc
class __$$AiUsageEntityImplCopyWithImpl<$Res>
    extends _$AiUsageEntityCopyWithImpl<$Res, _$AiUsageEntityImpl>
    implements _$$AiUsageEntityImplCopyWith<$Res> {
  __$$AiUsageEntityImplCopyWithImpl(
      _$AiUsageEntityImpl _value, $Res Function(_$AiUsageEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of AiUsageEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? used = null,
    Object? allowance = null,
    Object? remaining = null,
    Object? periodEnd = freezed,
  }) {
    return _then(_$AiUsageEntityImpl(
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
              as DateTime?,
    ));
  }
}

/// @nodoc

class _$AiUsageEntityImpl implements _AiUsageEntity {
  const _$AiUsageEntityImpl(
      {required this.used,
      required this.allowance,
      required this.remaining,
      this.periodEnd});

  @override
  final int used;
  @override
  final int allowance;
  @override
  final int remaining;
  @override
  final DateTime? periodEnd;

  @override
  String toString() {
    return 'AiUsageEntity(used: $used, allowance: $allowance, remaining: $remaining, periodEnd: $periodEnd)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AiUsageEntityImpl &&
            (identical(other.used, used) || other.used == used) &&
            (identical(other.allowance, allowance) ||
                other.allowance == allowance) &&
            (identical(other.remaining, remaining) ||
                other.remaining == remaining) &&
            (identical(other.periodEnd, periodEnd) ||
                other.periodEnd == periodEnd));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, used, allowance, remaining, periodEnd);

  /// Create a copy of AiUsageEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AiUsageEntityImplCopyWith<_$AiUsageEntityImpl> get copyWith =>
      __$$AiUsageEntityImplCopyWithImpl<_$AiUsageEntityImpl>(this, _$identity);
}

abstract class _AiUsageEntity implements AiUsageEntity {
  const factory _AiUsageEntity(
      {required final int used,
      required final int allowance,
      required final int remaining,
      final DateTime? periodEnd}) = _$AiUsageEntityImpl;

  @override
  int get used;
  @override
  int get allowance;
  @override
  int get remaining;
  @override
  DateTime? get periodEnd;

  /// Create a copy of AiUsageEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AiUsageEntityImplCopyWith<_$AiUsageEntityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
