// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'billing_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$BillingState {
  BillingStatusEntity? get status => throw _privateConstructorUsedError;
  bool get isLoading => throw _privateConstructorUsedError;
  bool get isRedirecting => throw _privateConstructorUsedError;
  bool get isPurchasing => throw _privateConstructorUsedError;
  bool get purchaseCompleted => throw _privateConstructorUsedError;
  bool get awaitingReturn => throw _privateConstructorUsedError;

  /// True while polling `billing/status` for server `paid_access` after a
  /// store purchase/restore (or Stripe return).
  bool get isSyncingStatus => throw _privateConstructorUsedError;
  String? get redirectUrl => throw _privateConstructorUsedError;
  Failure get failure => throw _privateConstructorUsedError;
  bool get isLoadingOfferings => throw _privateConstructorUsedError;
  bool get offeringsUnavailable => throw _privateConstructorUsedError;
  String? get monthlyPrice => throw _privateConstructorUsedError;
  String? get yearlyPrice => throw _privateConstructorUsedError;

  /// Whole-percent saving of yearly over twelve monthly payments, derived
  /// from the store's own prices. Null when it cannot be proven, and the
  /// paywall then shows a neutral badge instead of a discount claim.
  int? get yearlySavingsPercent => throw _privateConstructorUsedError;

  /// Yearly price divided by twelve, with the code it is quoted in, so the
  /// yearly plan can show what it costs per month after the discount.
  double? get yearlyPerMonthPrice => throw _privateConstructorUsedError;
  String? get currencyCode => throw _privateConstructorUsedError;

  /// Which plan the store says is actually held (`monthly` | `yearly`), so
  /// the paywall can mark that one as current instead of labelling whichever
  /// card happens to be in view. Null when nothing is held, or when the
  /// entitled product is not one of the two the paywall sells.
  String? get activePlanId => throw _privateConstructorUsedError;

  /// One-shot result of the last Restore purchases tap. A restore that
  /// finds nothing otherwise looks exactly like a button that does not
  /// work, so the UI reports either outcome and then clears this.
  RestoreOutcome? get restoreOutcome => throw _privateConstructorUsedError;

  /// Create a copy of BillingState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BillingStateCopyWith<BillingState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BillingStateCopyWith<$Res> {
  factory $BillingStateCopyWith(
          BillingState value, $Res Function(BillingState) then) =
      _$BillingStateCopyWithImpl<$Res, BillingState>;
  @useResult
  $Res call(
      {BillingStatusEntity? status,
      bool isLoading,
      bool isRedirecting,
      bool isPurchasing,
      bool purchaseCompleted,
      bool awaitingReturn,
      bool isSyncingStatus,
      String? redirectUrl,
      Failure failure,
      bool isLoadingOfferings,
      bool offeringsUnavailable,
      String? monthlyPrice,
      String? yearlyPrice,
      int? yearlySavingsPercent,
      double? yearlyPerMonthPrice,
      String? currencyCode,
      String? activePlanId,
      RestoreOutcome? restoreOutcome});

  $BillingStatusEntityCopyWith<$Res>? get status;
  $FailureCopyWith<$Res> get failure;
}

/// @nodoc
class _$BillingStateCopyWithImpl<$Res, $Val extends BillingState>
    implements $BillingStateCopyWith<$Res> {
  _$BillingStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BillingState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? status = freezed,
    Object? isLoading = null,
    Object? isRedirecting = null,
    Object? isPurchasing = null,
    Object? purchaseCompleted = null,
    Object? awaitingReturn = null,
    Object? isSyncingStatus = null,
    Object? redirectUrl = freezed,
    Object? failure = null,
    Object? isLoadingOfferings = null,
    Object? offeringsUnavailable = null,
    Object? monthlyPrice = freezed,
    Object? yearlyPrice = freezed,
    Object? yearlySavingsPercent = freezed,
    Object? yearlyPerMonthPrice = freezed,
    Object? currencyCode = freezed,
    Object? activePlanId = freezed,
    Object? restoreOutcome = freezed,
  }) {
    return _then(_value.copyWith(
      status: freezed == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as BillingStatusEntity?,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isRedirecting: null == isRedirecting
          ? _value.isRedirecting
          : isRedirecting // ignore: cast_nullable_to_non_nullable
              as bool,
      isPurchasing: null == isPurchasing
          ? _value.isPurchasing
          : isPurchasing // ignore: cast_nullable_to_non_nullable
              as bool,
      purchaseCompleted: null == purchaseCompleted
          ? _value.purchaseCompleted
          : purchaseCompleted // ignore: cast_nullable_to_non_nullable
              as bool,
      awaitingReturn: null == awaitingReturn
          ? _value.awaitingReturn
          : awaitingReturn // ignore: cast_nullable_to_non_nullable
              as bool,
      isSyncingStatus: null == isSyncingStatus
          ? _value.isSyncingStatus
          : isSyncingStatus // ignore: cast_nullable_to_non_nullable
              as bool,
      redirectUrl: freezed == redirectUrl
          ? _value.redirectUrl
          : redirectUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      failure: null == failure
          ? _value.failure
          : failure // ignore: cast_nullable_to_non_nullable
              as Failure,
      isLoadingOfferings: null == isLoadingOfferings
          ? _value.isLoadingOfferings
          : isLoadingOfferings // ignore: cast_nullable_to_non_nullable
              as bool,
      offeringsUnavailable: null == offeringsUnavailable
          ? _value.offeringsUnavailable
          : offeringsUnavailable // ignore: cast_nullable_to_non_nullable
              as bool,
      monthlyPrice: freezed == monthlyPrice
          ? _value.monthlyPrice
          : monthlyPrice // ignore: cast_nullable_to_non_nullable
              as String?,
      yearlyPrice: freezed == yearlyPrice
          ? _value.yearlyPrice
          : yearlyPrice // ignore: cast_nullable_to_non_nullable
              as String?,
      yearlySavingsPercent: freezed == yearlySavingsPercent
          ? _value.yearlySavingsPercent
          : yearlySavingsPercent // ignore: cast_nullable_to_non_nullable
              as int?,
      yearlyPerMonthPrice: freezed == yearlyPerMonthPrice
          ? _value.yearlyPerMonthPrice
          : yearlyPerMonthPrice // ignore: cast_nullable_to_non_nullable
              as double?,
      currencyCode: freezed == currencyCode
          ? _value.currencyCode
          : currencyCode // ignore: cast_nullable_to_non_nullable
              as String?,
      activePlanId: freezed == activePlanId
          ? _value.activePlanId
          : activePlanId // ignore: cast_nullable_to_non_nullable
              as String?,
      restoreOutcome: freezed == restoreOutcome
          ? _value.restoreOutcome
          : restoreOutcome // ignore: cast_nullable_to_non_nullable
              as RestoreOutcome?,
    ) as $Val);
  }

  /// Create a copy of BillingState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $BillingStatusEntityCopyWith<$Res>? get status {
    if (_value.status == null) {
      return null;
    }

    return $BillingStatusEntityCopyWith<$Res>(_value.status!, (value) {
      return _then(_value.copyWith(status: value) as $Val);
    });
  }

  /// Create a copy of BillingState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $FailureCopyWith<$Res> get failure {
    return $FailureCopyWith<$Res>(_value.failure, (value) {
      return _then(_value.copyWith(failure: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$BillingStateImplCopyWith<$Res>
    implements $BillingStateCopyWith<$Res> {
  factory _$$BillingStateImplCopyWith(
          _$BillingStateImpl value, $Res Function(_$BillingStateImpl) then) =
      __$$BillingStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {BillingStatusEntity? status,
      bool isLoading,
      bool isRedirecting,
      bool isPurchasing,
      bool purchaseCompleted,
      bool awaitingReturn,
      bool isSyncingStatus,
      String? redirectUrl,
      Failure failure,
      bool isLoadingOfferings,
      bool offeringsUnavailable,
      String? monthlyPrice,
      String? yearlyPrice,
      int? yearlySavingsPercent,
      double? yearlyPerMonthPrice,
      String? currencyCode,
      String? activePlanId,
      RestoreOutcome? restoreOutcome});

  @override
  $BillingStatusEntityCopyWith<$Res>? get status;
  @override
  $FailureCopyWith<$Res> get failure;
}

/// @nodoc
class __$$BillingStateImplCopyWithImpl<$Res>
    extends _$BillingStateCopyWithImpl<$Res, _$BillingStateImpl>
    implements _$$BillingStateImplCopyWith<$Res> {
  __$$BillingStateImplCopyWithImpl(
      _$BillingStateImpl _value, $Res Function(_$BillingStateImpl) _then)
      : super(_value, _then);

  /// Create a copy of BillingState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? status = freezed,
    Object? isLoading = null,
    Object? isRedirecting = null,
    Object? isPurchasing = null,
    Object? purchaseCompleted = null,
    Object? awaitingReturn = null,
    Object? isSyncingStatus = null,
    Object? redirectUrl = freezed,
    Object? failure = null,
    Object? isLoadingOfferings = null,
    Object? offeringsUnavailable = null,
    Object? monthlyPrice = freezed,
    Object? yearlyPrice = freezed,
    Object? yearlySavingsPercent = freezed,
    Object? yearlyPerMonthPrice = freezed,
    Object? currencyCode = freezed,
    Object? activePlanId = freezed,
    Object? restoreOutcome = freezed,
  }) {
    return _then(_$BillingStateImpl(
      status: freezed == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as BillingStatusEntity?,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isRedirecting: null == isRedirecting
          ? _value.isRedirecting
          : isRedirecting // ignore: cast_nullable_to_non_nullable
              as bool,
      isPurchasing: null == isPurchasing
          ? _value.isPurchasing
          : isPurchasing // ignore: cast_nullable_to_non_nullable
              as bool,
      purchaseCompleted: null == purchaseCompleted
          ? _value.purchaseCompleted
          : purchaseCompleted // ignore: cast_nullable_to_non_nullable
              as bool,
      awaitingReturn: null == awaitingReturn
          ? _value.awaitingReturn
          : awaitingReturn // ignore: cast_nullable_to_non_nullable
              as bool,
      isSyncingStatus: null == isSyncingStatus
          ? _value.isSyncingStatus
          : isSyncingStatus // ignore: cast_nullable_to_non_nullable
              as bool,
      redirectUrl: freezed == redirectUrl
          ? _value.redirectUrl
          : redirectUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      failure: null == failure
          ? _value.failure
          : failure // ignore: cast_nullable_to_non_nullable
              as Failure,
      isLoadingOfferings: null == isLoadingOfferings
          ? _value.isLoadingOfferings
          : isLoadingOfferings // ignore: cast_nullable_to_non_nullable
              as bool,
      offeringsUnavailable: null == offeringsUnavailable
          ? _value.offeringsUnavailable
          : offeringsUnavailable // ignore: cast_nullable_to_non_nullable
              as bool,
      monthlyPrice: freezed == monthlyPrice
          ? _value.monthlyPrice
          : monthlyPrice // ignore: cast_nullable_to_non_nullable
              as String?,
      yearlyPrice: freezed == yearlyPrice
          ? _value.yearlyPrice
          : yearlyPrice // ignore: cast_nullable_to_non_nullable
              as String?,
      yearlySavingsPercent: freezed == yearlySavingsPercent
          ? _value.yearlySavingsPercent
          : yearlySavingsPercent // ignore: cast_nullable_to_non_nullable
              as int?,
      yearlyPerMonthPrice: freezed == yearlyPerMonthPrice
          ? _value.yearlyPerMonthPrice
          : yearlyPerMonthPrice // ignore: cast_nullable_to_non_nullable
              as double?,
      currencyCode: freezed == currencyCode
          ? _value.currencyCode
          : currencyCode // ignore: cast_nullable_to_non_nullable
              as String?,
      activePlanId: freezed == activePlanId
          ? _value.activePlanId
          : activePlanId // ignore: cast_nullable_to_non_nullable
              as String?,
      restoreOutcome: freezed == restoreOutcome
          ? _value.restoreOutcome
          : restoreOutcome // ignore: cast_nullable_to_non_nullable
              as RestoreOutcome?,
    ));
  }
}

/// @nodoc

class _$BillingStateImpl implements _BillingState {
  const _$BillingStateImpl(
      {required this.status,
      required this.isLoading,
      required this.isRedirecting,
      required this.isPurchasing,
      required this.purchaseCompleted,
      required this.awaitingReturn,
      required this.isSyncingStatus,
      required this.redirectUrl,
      required this.failure,
      required this.isLoadingOfferings,
      required this.offeringsUnavailable,
      required this.monthlyPrice,
      required this.yearlyPrice,
      required this.yearlySavingsPercent,
      required this.yearlyPerMonthPrice,
      required this.currencyCode,
      required this.activePlanId,
      required this.restoreOutcome});

  @override
  final BillingStatusEntity? status;
  @override
  final bool isLoading;
  @override
  final bool isRedirecting;
  @override
  final bool isPurchasing;
  @override
  final bool purchaseCompleted;
  @override
  final bool awaitingReturn;

  /// True while polling `billing/status` for server `paid_access` after a
  /// store purchase/restore (or Stripe return).
  @override
  final bool isSyncingStatus;
  @override
  final String? redirectUrl;
  @override
  final Failure failure;
  @override
  final bool isLoadingOfferings;
  @override
  final bool offeringsUnavailable;
  @override
  final String? monthlyPrice;
  @override
  final String? yearlyPrice;

  /// Whole-percent saving of yearly over twelve monthly payments, derived
  /// from the store's own prices. Null when it cannot be proven, and the
  /// paywall then shows a neutral badge instead of a discount claim.
  @override
  final int? yearlySavingsPercent;

  /// Yearly price divided by twelve, with the code it is quoted in, so the
  /// yearly plan can show what it costs per month after the discount.
  @override
  final double? yearlyPerMonthPrice;
  @override
  final String? currencyCode;

  /// Which plan the store says is actually held (`monthly` | `yearly`), so
  /// the paywall can mark that one as current instead of labelling whichever
  /// card happens to be in view. Null when nothing is held, or when the
  /// entitled product is not one of the two the paywall sells.
  @override
  final String? activePlanId;

  /// One-shot result of the last Restore purchases tap. A restore that
  /// finds nothing otherwise looks exactly like a button that does not
  /// work, so the UI reports either outcome and then clears this.
  @override
  final RestoreOutcome? restoreOutcome;

  @override
  String toString() {
    return 'BillingState(status: $status, isLoading: $isLoading, isRedirecting: $isRedirecting, isPurchasing: $isPurchasing, purchaseCompleted: $purchaseCompleted, awaitingReturn: $awaitingReturn, isSyncingStatus: $isSyncingStatus, redirectUrl: $redirectUrl, failure: $failure, isLoadingOfferings: $isLoadingOfferings, offeringsUnavailable: $offeringsUnavailable, monthlyPrice: $monthlyPrice, yearlyPrice: $yearlyPrice, yearlySavingsPercent: $yearlySavingsPercent, yearlyPerMonthPrice: $yearlyPerMonthPrice, currencyCode: $currencyCode, activePlanId: $activePlanId, restoreOutcome: $restoreOutcome)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BillingStateImpl &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isRedirecting, isRedirecting) ||
                other.isRedirecting == isRedirecting) &&
            (identical(other.isPurchasing, isPurchasing) ||
                other.isPurchasing == isPurchasing) &&
            (identical(other.purchaseCompleted, purchaseCompleted) ||
                other.purchaseCompleted == purchaseCompleted) &&
            (identical(other.awaitingReturn, awaitingReturn) ||
                other.awaitingReturn == awaitingReturn) &&
            (identical(other.isSyncingStatus, isSyncingStatus) ||
                other.isSyncingStatus == isSyncingStatus) &&
            (identical(other.redirectUrl, redirectUrl) ||
                other.redirectUrl == redirectUrl) &&
            (identical(other.failure, failure) || other.failure == failure) &&
            (identical(other.isLoadingOfferings, isLoadingOfferings) ||
                other.isLoadingOfferings == isLoadingOfferings) &&
            (identical(other.offeringsUnavailable, offeringsUnavailable) ||
                other.offeringsUnavailable == offeringsUnavailable) &&
            (identical(other.monthlyPrice, monthlyPrice) ||
                other.monthlyPrice == monthlyPrice) &&
            (identical(other.yearlyPrice, yearlyPrice) ||
                other.yearlyPrice == yearlyPrice) &&
            (identical(other.yearlySavingsPercent, yearlySavingsPercent) ||
                other.yearlySavingsPercent == yearlySavingsPercent) &&
            (identical(other.yearlyPerMonthPrice, yearlyPerMonthPrice) ||
                other.yearlyPerMonthPrice == yearlyPerMonthPrice) &&
            (identical(other.currencyCode, currencyCode) ||
                other.currencyCode == currencyCode) &&
            (identical(other.activePlanId, activePlanId) ||
                other.activePlanId == activePlanId) &&
            (identical(other.restoreOutcome, restoreOutcome) ||
                other.restoreOutcome == restoreOutcome));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      status,
      isLoading,
      isRedirecting,
      isPurchasing,
      purchaseCompleted,
      awaitingReturn,
      isSyncingStatus,
      redirectUrl,
      failure,
      isLoadingOfferings,
      offeringsUnavailable,
      monthlyPrice,
      yearlyPrice,
      yearlySavingsPercent,
      yearlyPerMonthPrice,
      currencyCode,
      activePlanId,
      restoreOutcome);

  /// Create a copy of BillingState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BillingStateImplCopyWith<_$BillingStateImpl> get copyWith =>
      __$$BillingStateImplCopyWithImpl<_$BillingStateImpl>(this, _$identity);
}

abstract class _BillingState implements BillingState {
  const factory _BillingState(
      {required final BillingStatusEntity? status,
      required final bool isLoading,
      required final bool isRedirecting,
      required final bool isPurchasing,
      required final bool purchaseCompleted,
      required final bool awaitingReturn,
      required final bool isSyncingStatus,
      required final String? redirectUrl,
      required final Failure failure,
      required final bool isLoadingOfferings,
      required final bool offeringsUnavailable,
      required final String? monthlyPrice,
      required final String? yearlyPrice,
      required final int? yearlySavingsPercent,
      required final double? yearlyPerMonthPrice,
      required final String? currencyCode,
      required final String? activePlanId,
      required final RestoreOutcome? restoreOutcome}) = _$BillingStateImpl;

  @override
  BillingStatusEntity? get status;
  @override
  bool get isLoading;
  @override
  bool get isRedirecting;
  @override
  bool get isPurchasing;
  @override
  bool get purchaseCompleted;
  @override
  bool get awaitingReturn;

  /// True while polling `billing/status` for server `paid_access` after a
  /// store purchase/restore (or Stripe return).
  @override
  bool get isSyncingStatus;
  @override
  String? get redirectUrl;
  @override
  Failure get failure;
  @override
  bool get isLoadingOfferings;
  @override
  bool get offeringsUnavailable;
  @override
  String? get monthlyPrice;
  @override
  String? get yearlyPrice;

  /// Whole-percent saving of yearly over twelve monthly payments, derived
  /// from the store's own prices. Null when it cannot be proven, and the
  /// paywall then shows a neutral badge instead of a discount claim.
  @override
  int? get yearlySavingsPercent;

  /// Yearly price divided by twelve, with the code it is quoted in, so the
  /// yearly plan can show what it costs per month after the discount.
  @override
  double? get yearlyPerMonthPrice;
  @override
  String? get currencyCode;

  /// Which plan the store says is actually held (`monthly` | `yearly`), so
  /// the paywall can mark that one as current instead of labelling whichever
  /// card happens to be in view. Null when nothing is held, or when the
  /// entitled product is not one of the two the paywall sells.
  @override
  String? get activePlanId;

  /// One-shot result of the last Restore purchases tap. A restore that
  /// finds nothing otherwise looks exactly like a button that does not
  /// work, so the UI reports either outcome and then clears this.
  @override
  RestoreOutcome? get restoreOutcome;

  /// Create a copy of BillingState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BillingStateImplCopyWith<_$BillingStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
