// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'login_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$LoginState {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() submitting,
    required TResult Function(UserEntity user) success,
    required TResult Function(UserEntity user, String? previousEmail)
        needsConfirmation,
    required TResult Function(ApiResponse response) resetCode,
    required TResult Function(ApiResponse response) resetPassword,
    required TResult Function(Failure failure) error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? submitting,
    TResult? Function(UserEntity user)? success,
    TResult? Function(UserEntity user, String? previousEmail)?
        needsConfirmation,
    TResult? Function(ApiResponse response)? resetCode,
    TResult? Function(ApiResponse response)? resetPassword,
    TResult? Function(Failure failure)? error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? submitting,
    TResult Function(UserEntity user)? success,
    TResult Function(UserEntity user, String? previousEmail)? needsConfirmation,
    TResult Function(ApiResponse response)? resetCode,
    TResult Function(ApiResponse response)? resetPassword,
    TResult Function(Failure failure)? error,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Submitting value) submitting,
    required TResult Function(_Success value) success,
    required TResult Function(_NeedsConfirmation value) needsConfirmation,
    required TResult Function(_ResetCode value) resetCode,
    required TResult Function(_ResetPassword value) resetPassword,
    required TResult Function(_Error value) error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Submitting value)? submitting,
    TResult? Function(_Success value)? success,
    TResult? Function(_NeedsConfirmation value)? needsConfirmation,
    TResult? Function(_ResetCode value)? resetCode,
    TResult? Function(_ResetPassword value)? resetPassword,
    TResult? Function(_Error value)? error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Submitting value)? submitting,
    TResult Function(_Success value)? success,
    TResult Function(_NeedsConfirmation value)? needsConfirmation,
    TResult Function(_ResetCode value)? resetCode,
    TResult Function(_ResetPassword value)? resetPassword,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $LoginStateCopyWith<$Res> {
  factory $LoginStateCopyWith(
          LoginState value, $Res Function(LoginState) then) =
      _$LoginStateCopyWithImpl<$Res, LoginState>;
}

/// @nodoc
class _$LoginStateCopyWithImpl<$Res, $Val extends LoginState>
    implements $LoginStateCopyWith<$Res> {
  _$LoginStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of LoginState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$InitialImplCopyWith<$Res> {
  factory _$$InitialImplCopyWith(
          _$InitialImpl value, $Res Function(_$InitialImpl) then) =
      __$$InitialImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$InitialImplCopyWithImpl<$Res>
    extends _$LoginStateCopyWithImpl<$Res, _$InitialImpl>
    implements _$$InitialImplCopyWith<$Res> {
  __$$InitialImplCopyWithImpl(
      _$InitialImpl _value, $Res Function(_$InitialImpl) _then)
      : super(_value, _then);

  /// Create a copy of LoginState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$InitialImpl implements _Initial {
  const _$InitialImpl();

  @override
  String toString() {
    return 'LoginState.initial()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$InitialImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() submitting,
    required TResult Function(UserEntity user) success,
    required TResult Function(UserEntity user, String? previousEmail)
        needsConfirmation,
    required TResult Function(ApiResponse response) resetCode,
    required TResult Function(ApiResponse response) resetPassword,
    required TResult Function(Failure failure) error,
  }) {
    return initial();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? submitting,
    TResult? Function(UserEntity user)? success,
    TResult? Function(UserEntity user, String? previousEmail)?
        needsConfirmation,
    TResult? Function(ApiResponse response)? resetCode,
    TResult? Function(ApiResponse response)? resetPassword,
    TResult? Function(Failure failure)? error,
  }) {
    return initial?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? submitting,
    TResult Function(UserEntity user)? success,
    TResult Function(UserEntity user, String? previousEmail)? needsConfirmation,
    TResult Function(ApiResponse response)? resetCode,
    TResult Function(ApiResponse response)? resetPassword,
    TResult Function(Failure failure)? error,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Submitting value) submitting,
    required TResult Function(_Success value) success,
    required TResult Function(_NeedsConfirmation value) needsConfirmation,
    required TResult Function(_ResetCode value) resetCode,
    required TResult Function(_ResetPassword value) resetPassword,
    required TResult Function(_Error value) error,
  }) {
    return initial(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Submitting value)? submitting,
    TResult? Function(_Success value)? success,
    TResult? Function(_NeedsConfirmation value)? needsConfirmation,
    TResult? Function(_ResetCode value)? resetCode,
    TResult? Function(_ResetPassword value)? resetPassword,
    TResult? Function(_Error value)? error,
  }) {
    return initial?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Submitting value)? submitting,
    TResult Function(_Success value)? success,
    TResult Function(_NeedsConfirmation value)? needsConfirmation,
    TResult Function(_ResetCode value)? resetCode,
    TResult Function(_ResetPassword value)? resetPassword,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial(this);
    }
    return orElse();
  }
}

abstract class _Initial implements LoginState {
  const factory _Initial() = _$InitialImpl;
}

/// @nodoc
abstract class _$$SubmittingImplCopyWith<$Res> {
  factory _$$SubmittingImplCopyWith(
          _$SubmittingImpl value, $Res Function(_$SubmittingImpl) then) =
      __$$SubmittingImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$SubmittingImplCopyWithImpl<$Res>
    extends _$LoginStateCopyWithImpl<$Res, _$SubmittingImpl>
    implements _$$SubmittingImplCopyWith<$Res> {
  __$$SubmittingImplCopyWithImpl(
      _$SubmittingImpl _value, $Res Function(_$SubmittingImpl) _then)
      : super(_value, _then);

  /// Create a copy of LoginState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$SubmittingImpl implements _Submitting {
  const _$SubmittingImpl();

  @override
  String toString() {
    return 'LoginState.submitting()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$SubmittingImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() submitting,
    required TResult Function(UserEntity user) success,
    required TResult Function(UserEntity user, String? previousEmail)
        needsConfirmation,
    required TResult Function(ApiResponse response) resetCode,
    required TResult Function(ApiResponse response) resetPassword,
    required TResult Function(Failure failure) error,
  }) {
    return submitting();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? submitting,
    TResult? Function(UserEntity user)? success,
    TResult? Function(UserEntity user, String? previousEmail)?
        needsConfirmation,
    TResult? Function(ApiResponse response)? resetCode,
    TResult? Function(ApiResponse response)? resetPassword,
    TResult? Function(Failure failure)? error,
  }) {
    return submitting?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? submitting,
    TResult Function(UserEntity user)? success,
    TResult Function(UserEntity user, String? previousEmail)? needsConfirmation,
    TResult Function(ApiResponse response)? resetCode,
    TResult Function(ApiResponse response)? resetPassword,
    TResult Function(Failure failure)? error,
    required TResult orElse(),
  }) {
    if (submitting != null) {
      return submitting();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Submitting value) submitting,
    required TResult Function(_Success value) success,
    required TResult Function(_NeedsConfirmation value) needsConfirmation,
    required TResult Function(_ResetCode value) resetCode,
    required TResult Function(_ResetPassword value) resetPassword,
    required TResult Function(_Error value) error,
  }) {
    return submitting(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Submitting value)? submitting,
    TResult? Function(_Success value)? success,
    TResult? Function(_NeedsConfirmation value)? needsConfirmation,
    TResult? Function(_ResetCode value)? resetCode,
    TResult? Function(_ResetPassword value)? resetPassword,
    TResult? Function(_Error value)? error,
  }) {
    return submitting?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Submitting value)? submitting,
    TResult Function(_Success value)? success,
    TResult Function(_NeedsConfirmation value)? needsConfirmation,
    TResult Function(_ResetCode value)? resetCode,
    TResult Function(_ResetPassword value)? resetPassword,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (submitting != null) {
      return submitting(this);
    }
    return orElse();
  }
}

abstract class _Submitting implements LoginState {
  const factory _Submitting() = _$SubmittingImpl;
}

/// @nodoc
abstract class _$$SuccessImplCopyWith<$Res> {
  factory _$$SuccessImplCopyWith(
          _$SuccessImpl value, $Res Function(_$SuccessImpl) then) =
      __$$SuccessImplCopyWithImpl<$Res>;
  @useResult
  $Res call({UserEntity user});

  $UserEntityCopyWith<$Res> get user;
}

/// @nodoc
class __$$SuccessImplCopyWithImpl<$Res>
    extends _$LoginStateCopyWithImpl<$Res, _$SuccessImpl>
    implements _$$SuccessImplCopyWith<$Res> {
  __$$SuccessImplCopyWithImpl(
      _$SuccessImpl _value, $Res Function(_$SuccessImpl) _then)
      : super(_value, _then);

  /// Create a copy of LoginState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? user = null,
  }) {
    return _then(_$SuccessImpl(
      null == user
          ? _value.user
          : user // ignore: cast_nullable_to_non_nullable
              as UserEntity,
    ));
  }

  /// Create a copy of LoginState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserEntityCopyWith<$Res> get user {
    return $UserEntityCopyWith<$Res>(_value.user, (value) {
      return _then(_value.copyWith(user: value));
    });
  }
}

/// @nodoc

class _$SuccessImpl implements _Success {
  const _$SuccessImpl(this.user);

  @override
  final UserEntity user;

  @override
  String toString() {
    return 'LoginState.success(user: $user)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SuccessImpl &&
            (identical(other.user, user) || other.user == user));
  }

  @override
  int get hashCode => Object.hash(runtimeType, user);

  /// Create a copy of LoginState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SuccessImplCopyWith<_$SuccessImpl> get copyWith =>
      __$$SuccessImplCopyWithImpl<_$SuccessImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() submitting,
    required TResult Function(UserEntity user) success,
    required TResult Function(UserEntity user, String? previousEmail)
        needsConfirmation,
    required TResult Function(ApiResponse response) resetCode,
    required TResult Function(ApiResponse response) resetPassword,
    required TResult Function(Failure failure) error,
  }) {
    return success(user);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? submitting,
    TResult? Function(UserEntity user)? success,
    TResult? Function(UserEntity user, String? previousEmail)?
        needsConfirmation,
    TResult? Function(ApiResponse response)? resetCode,
    TResult? Function(ApiResponse response)? resetPassword,
    TResult? Function(Failure failure)? error,
  }) {
    return success?.call(user);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? submitting,
    TResult Function(UserEntity user)? success,
    TResult Function(UserEntity user, String? previousEmail)? needsConfirmation,
    TResult Function(ApiResponse response)? resetCode,
    TResult Function(ApiResponse response)? resetPassword,
    TResult Function(Failure failure)? error,
    required TResult orElse(),
  }) {
    if (success != null) {
      return success(user);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Submitting value) submitting,
    required TResult Function(_Success value) success,
    required TResult Function(_NeedsConfirmation value) needsConfirmation,
    required TResult Function(_ResetCode value) resetCode,
    required TResult Function(_ResetPassword value) resetPassword,
    required TResult Function(_Error value) error,
  }) {
    return success(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Submitting value)? submitting,
    TResult? Function(_Success value)? success,
    TResult? Function(_NeedsConfirmation value)? needsConfirmation,
    TResult? Function(_ResetCode value)? resetCode,
    TResult? Function(_ResetPassword value)? resetPassword,
    TResult? Function(_Error value)? error,
  }) {
    return success?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Submitting value)? submitting,
    TResult Function(_Success value)? success,
    TResult Function(_NeedsConfirmation value)? needsConfirmation,
    TResult Function(_ResetCode value)? resetCode,
    TResult Function(_ResetPassword value)? resetPassword,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (success != null) {
      return success(this);
    }
    return orElse();
  }
}

abstract class _Success implements LoginState {
  const factory _Success(final UserEntity user) = _$SuccessImpl;

  UserEntity get user;

  /// Create a copy of LoginState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SuccessImplCopyWith<_$SuccessImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$NeedsConfirmationImplCopyWith<$Res> {
  factory _$$NeedsConfirmationImplCopyWith(_$NeedsConfirmationImpl value,
          $Res Function(_$NeedsConfirmationImpl) then) =
      __$$NeedsConfirmationImplCopyWithImpl<$Res>;
  @useResult
  $Res call({UserEntity user, String? previousEmail});

  $UserEntityCopyWith<$Res> get user;
}

/// @nodoc
class __$$NeedsConfirmationImplCopyWithImpl<$Res>
    extends _$LoginStateCopyWithImpl<$Res, _$NeedsConfirmationImpl>
    implements _$$NeedsConfirmationImplCopyWith<$Res> {
  __$$NeedsConfirmationImplCopyWithImpl(_$NeedsConfirmationImpl _value,
      $Res Function(_$NeedsConfirmationImpl) _then)
      : super(_value, _then);

  /// Create a copy of LoginState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? user = null,
    Object? previousEmail = freezed,
  }) {
    return _then(_$NeedsConfirmationImpl(
      user: null == user
          ? _value.user
          : user // ignore: cast_nullable_to_non_nullable
              as UserEntity,
      previousEmail: freezed == previousEmail
          ? _value.previousEmail
          : previousEmail // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  /// Create a copy of LoginState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserEntityCopyWith<$Res> get user {
    return $UserEntityCopyWith<$Res>(_value.user, (value) {
      return _then(_value.copyWith(user: value));
    });
  }
}

/// @nodoc

class _$NeedsConfirmationImpl implements _NeedsConfirmation {
  const _$NeedsConfirmationImpl({required this.user, this.previousEmail});

  @override
  final UserEntity user;
  @override
  final String? previousEmail;

  @override
  String toString() {
    return 'LoginState.needsConfirmation(user: $user, previousEmail: $previousEmail)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NeedsConfirmationImpl &&
            (identical(other.user, user) || other.user == user) &&
            (identical(other.previousEmail, previousEmail) ||
                other.previousEmail == previousEmail));
  }

  @override
  int get hashCode => Object.hash(runtimeType, user, previousEmail);

  /// Create a copy of LoginState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NeedsConfirmationImplCopyWith<_$NeedsConfirmationImpl> get copyWith =>
      __$$NeedsConfirmationImplCopyWithImpl<_$NeedsConfirmationImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() submitting,
    required TResult Function(UserEntity user) success,
    required TResult Function(UserEntity user, String? previousEmail)
        needsConfirmation,
    required TResult Function(ApiResponse response) resetCode,
    required TResult Function(ApiResponse response) resetPassword,
    required TResult Function(Failure failure) error,
  }) {
    return needsConfirmation(user, previousEmail);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? submitting,
    TResult? Function(UserEntity user)? success,
    TResult? Function(UserEntity user, String? previousEmail)?
        needsConfirmation,
    TResult? Function(ApiResponse response)? resetCode,
    TResult? Function(ApiResponse response)? resetPassword,
    TResult? Function(Failure failure)? error,
  }) {
    return needsConfirmation?.call(user, previousEmail);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? submitting,
    TResult Function(UserEntity user)? success,
    TResult Function(UserEntity user, String? previousEmail)? needsConfirmation,
    TResult Function(ApiResponse response)? resetCode,
    TResult Function(ApiResponse response)? resetPassword,
    TResult Function(Failure failure)? error,
    required TResult orElse(),
  }) {
    if (needsConfirmation != null) {
      return needsConfirmation(user, previousEmail);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Submitting value) submitting,
    required TResult Function(_Success value) success,
    required TResult Function(_NeedsConfirmation value) needsConfirmation,
    required TResult Function(_ResetCode value) resetCode,
    required TResult Function(_ResetPassword value) resetPassword,
    required TResult Function(_Error value) error,
  }) {
    return needsConfirmation(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Submitting value)? submitting,
    TResult? Function(_Success value)? success,
    TResult? Function(_NeedsConfirmation value)? needsConfirmation,
    TResult? Function(_ResetCode value)? resetCode,
    TResult? Function(_ResetPassword value)? resetPassword,
    TResult? Function(_Error value)? error,
  }) {
    return needsConfirmation?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Submitting value)? submitting,
    TResult Function(_Success value)? success,
    TResult Function(_NeedsConfirmation value)? needsConfirmation,
    TResult Function(_ResetCode value)? resetCode,
    TResult Function(_ResetPassword value)? resetPassword,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (needsConfirmation != null) {
      return needsConfirmation(this);
    }
    return orElse();
  }
}

abstract class _NeedsConfirmation implements LoginState {
  const factory _NeedsConfirmation(
      {required final UserEntity user,
      final String? previousEmail}) = _$NeedsConfirmationImpl;

  UserEntity get user;
  String? get previousEmail;

  /// Create a copy of LoginState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NeedsConfirmationImplCopyWith<_$NeedsConfirmationImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ResetCodeImplCopyWith<$Res> {
  factory _$$ResetCodeImplCopyWith(
          _$ResetCodeImpl value, $Res Function(_$ResetCodeImpl) then) =
      __$$ResetCodeImplCopyWithImpl<$Res>;
  @useResult
  $Res call({ApiResponse response});

  $ApiResponseCopyWith<$Res> get response;
}

/// @nodoc
class __$$ResetCodeImplCopyWithImpl<$Res>
    extends _$LoginStateCopyWithImpl<$Res, _$ResetCodeImpl>
    implements _$$ResetCodeImplCopyWith<$Res> {
  __$$ResetCodeImplCopyWithImpl(
      _$ResetCodeImpl _value, $Res Function(_$ResetCodeImpl) _then)
      : super(_value, _then);

  /// Create a copy of LoginState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? response = null,
  }) {
    return _then(_$ResetCodeImpl(
      null == response
          ? _value.response
          : response // ignore: cast_nullable_to_non_nullable
              as ApiResponse,
    ));
  }

  /// Create a copy of LoginState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ApiResponseCopyWith<$Res> get response {
    return $ApiResponseCopyWith<$Res>(_value.response, (value) {
      return _then(_value.copyWith(response: value));
    });
  }
}

/// @nodoc

class _$ResetCodeImpl implements _ResetCode {
  const _$ResetCodeImpl(this.response);

  @override
  final ApiResponse response;

  @override
  String toString() {
    return 'LoginState.resetCode(response: $response)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ResetCodeImpl &&
            (identical(other.response, response) ||
                other.response == response));
  }

  @override
  int get hashCode => Object.hash(runtimeType, response);

  /// Create a copy of LoginState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ResetCodeImplCopyWith<_$ResetCodeImpl> get copyWith =>
      __$$ResetCodeImplCopyWithImpl<_$ResetCodeImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() submitting,
    required TResult Function(UserEntity user) success,
    required TResult Function(UserEntity user, String? previousEmail)
        needsConfirmation,
    required TResult Function(ApiResponse response) resetCode,
    required TResult Function(ApiResponse response) resetPassword,
    required TResult Function(Failure failure) error,
  }) {
    return resetCode(response);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? submitting,
    TResult? Function(UserEntity user)? success,
    TResult? Function(UserEntity user, String? previousEmail)?
        needsConfirmation,
    TResult? Function(ApiResponse response)? resetCode,
    TResult? Function(ApiResponse response)? resetPassword,
    TResult? Function(Failure failure)? error,
  }) {
    return resetCode?.call(response);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? submitting,
    TResult Function(UserEntity user)? success,
    TResult Function(UserEntity user, String? previousEmail)? needsConfirmation,
    TResult Function(ApiResponse response)? resetCode,
    TResult Function(ApiResponse response)? resetPassword,
    TResult Function(Failure failure)? error,
    required TResult orElse(),
  }) {
    if (resetCode != null) {
      return resetCode(response);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Submitting value) submitting,
    required TResult Function(_Success value) success,
    required TResult Function(_NeedsConfirmation value) needsConfirmation,
    required TResult Function(_ResetCode value) resetCode,
    required TResult Function(_ResetPassword value) resetPassword,
    required TResult Function(_Error value) error,
  }) {
    return resetCode(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Submitting value)? submitting,
    TResult? Function(_Success value)? success,
    TResult? Function(_NeedsConfirmation value)? needsConfirmation,
    TResult? Function(_ResetCode value)? resetCode,
    TResult? Function(_ResetPassword value)? resetPassword,
    TResult? Function(_Error value)? error,
  }) {
    return resetCode?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Submitting value)? submitting,
    TResult Function(_Success value)? success,
    TResult Function(_NeedsConfirmation value)? needsConfirmation,
    TResult Function(_ResetCode value)? resetCode,
    TResult Function(_ResetPassword value)? resetPassword,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (resetCode != null) {
      return resetCode(this);
    }
    return orElse();
  }
}

abstract class _ResetCode implements LoginState {
  const factory _ResetCode(final ApiResponse response) = _$ResetCodeImpl;

  ApiResponse get response;

  /// Create a copy of LoginState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ResetCodeImplCopyWith<_$ResetCodeImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ResetPasswordImplCopyWith<$Res> {
  factory _$$ResetPasswordImplCopyWith(
          _$ResetPasswordImpl value, $Res Function(_$ResetPasswordImpl) then) =
      __$$ResetPasswordImplCopyWithImpl<$Res>;
  @useResult
  $Res call({ApiResponse response});

  $ApiResponseCopyWith<$Res> get response;
}

/// @nodoc
class __$$ResetPasswordImplCopyWithImpl<$Res>
    extends _$LoginStateCopyWithImpl<$Res, _$ResetPasswordImpl>
    implements _$$ResetPasswordImplCopyWith<$Res> {
  __$$ResetPasswordImplCopyWithImpl(
      _$ResetPasswordImpl _value, $Res Function(_$ResetPasswordImpl) _then)
      : super(_value, _then);

  /// Create a copy of LoginState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? response = null,
  }) {
    return _then(_$ResetPasswordImpl(
      null == response
          ? _value.response
          : response // ignore: cast_nullable_to_non_nullable
              as ApiResponse,
    ));
  }

  /// Create a copy of LoginState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ApiResponseCopyWith<$Res> get response {
    return $ApiResponseCopyWith<$Res>(_value.response, (value) {
      return _then(_value.copyWith(response: value));
    });
  }
}

/// @nodoc

class _$ResetPasswordImpl implements _ResetPassword {
  const _$ResetPasswordImpl(this.response);

  @override
  final ApiResponse response;

  @override
  String toString() {
    return 'LoginState.resetPassword(response: $response)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ResetPasswordImpl &&
            (identical(other.response, response) ||
                other.response == response));
  }

  @override
  int get hashCode => Object.hash(runtimeType, response);

  /// Create a copy of LoginState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ResetPasswordImplCopyWith<_$ResetPasswordImpl> get copyWith =>
      __$$ResetPasswordImplCopyWithImpl<_$ResetPasswordImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() submitting,
    required TResult Function(UserEntity user) success,
    required TResult Function(UserEntity user, String? previousEmail)
        needsConfirmation,
    required TResult Function(ApiResponse response) resetCode,
    required TResult Function(ApiResponse response) resetPassword,
    required TResult Function(Failure failure) error,
  }) {
    return resetPassword(response);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? submitting,
    TResult? Function(UserEntity user)? success,
    TResult? Function(UserEntity user, String? previousEmail)?
        needsConfirmation,
    TResult? Function(ApiResponse response)? resetCode,
    TResult? Function(ApiResponse response)? resetPassword,
    TResult? Function(Failure failure)? error,
  }) {
    return resetPassword?.call(response);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? submitting,
    TResult Function(UserEntity user)? success,
    TResult Function(UserEntity user, String? previousEmail)? needsConfirmation,
    TResult Function(ApiResponse response)? resetCode,
    TResult Function(ApiResponse response)? resetPassword,
    TResult Function(Failure failure)? error,
    required TResult orElse(),
  }) {
    if (resetPassword != null) {
      return resetPassword(response);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Submitting value) submitting,
    required TResult Function(_Success value) success,
    required TResult Function(_NeedsConfirmation value) needsConfirmation,
    required TResult Function(_ResetCode value) resetCode,
    required TResult Function(_ResetPassword value) resetPassword,
    required TResult Function(_Error value) error,
  }) {
    return resetPassword(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Submitting value)? submitting,
    TResult? Function(_Success value)? success,
    TResult? Function(_NeedsConfirmation value)? needsConfirmation,
    TResult? Function(_ResetCode value)? resetCode,
    TResult? Function(_ResetPassword value)? resetPassword,
    TResult? Function(_Error value)? error,
  }) {
    return resetPassword?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Submitting value)? submitting,
    TResult Function(_Success value)? success,
    TResult Function(_NeedsConfirmation value)? needsConfirmation,
    TResult Function(_ResetCode value)? resetCode,
    TResult Function(_ResetPassword value)? resetPassword,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (resetPassword != null) {
      return resetPassword(this);
    }
    return orElse();
  }
}

abstract class _ResetPassword implements LoginState {
  const factory _ResetPassword(final ApiResponse response) =
      _$ResetPasswordImpl;

  ApiResponse get response;

  /// Create a copy of LoginState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ResetPasswordImplCopyWith<_$ResetPasswordImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ErrorImplCopyWith<$Res> {
  factory _$$ErrorImplCopyWith(
          _$ErrorImpl value, $Res Function(_$ErrorImpl) then) =
      __$$ErrorImplCopyWithImpl<$Res>;
  @useResult
  $Res call({Failure failure});

  $FailureCopyWith<$Res> get failure;
}

/// @nodoc
class __$$ErrorImplCopyWithImpl<$Res>
    extends _$LoginStateCopyWithImpl<$Res, _$ErrorImpl>
    implements _$$ErrorImplCopyWith<$Res> {
  __$$ErrorImplCopyWithImpl(
      _$ErrorImpl _value, $Res Function(_$ErrorImpl) _then)
      : super(_value, _then);

  /// Create a copy of LoginState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? failure = null,
  }) {
    return _then(_$ErrorImpl(
      null == failure
          ? _value.failure
          : failure // ignore: cast_nullable_to_non_nullable
              as Failure,
    ));
  }

  /// Create a copy of LoginState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $FailureCopyWith<$Res> get failure {
    return $FailureCopyWith<$Res>(_value.failure, (value) {
      return _then(_value.copyWith(failure: value));
    });
  }
}

/// @nodoc

class _$ErrorImpl implements _Error {
  const _$ErrorImpl(this.failure);

  @override
  final Failure failure;

  @override
  String toString() {
    return 'LoginState.error(failure: $failure)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ErrorImpl &&
            (identical(other.failure, failure) || other.failure == failure));
  }

  @override
  int get hashCode => Object.hash(runtimeType, failure);

  /// Create a copy of LoginState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ErrorImplCopyWith<_$ErrorImpl> get copyWith =>
      __$$ErrorImplCopyWithImpl<_$ErrorImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() submitting,
    required TResult Function(UserEntity user) success,
    required TResult Function(UserEntity user, String? previousEmail)
        needsConfirmation,
    required TResult Function(ApiResponse response) resetCode,
    required TResult Function(ApiResponse response) resetPassword,
    required TResult Function(Failure failure) error,
  }) {
    return error(failure);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? submitting,
    TResult? Function(UserEntity user)? success,
    TResult? Function(UserEntity user, String? previousEmail)?
        needsConfirmation,
    TResult? Function(ApiResponse response)? resetCode,
    TResult? Function(ApiResponse response)? resetPassword,
    TResult? Function(Failure failure)? error,
  }) {
    return error?.call(failure);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? submitting,
    TResult Function(UserEntity user)? success,
    TResult Function(UserEntity user, String? previousEmail)? needsConfirmation,
    TResult Function(ApiResponse response)? resetCode,
    TResult Function(ApiResponse response)? resetPassword,
    TResult Function(Failure failure)? error,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(failure);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Submitting value) submitting,
    required TResult Function(_Success value) success,
    required TResult Function(_NeedsConfirmation value) needsConfirmation,
    required TResult Function(_ResetCode value) resetCode,
    required TResult Function(_ResetPassword value) resetPassword,
    required TResult Function(_Error value) error,
  }) {
    return error(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Submitting value)? submitting,
    TResult? Function(_Success value)? success,
    TResult? Function(_NeedsConfirmation value)? needsConfirmation,
    TResult? Function(_ResetCode value)? resetCode,
    TResult? Function(_ResetPassword value)? resetPassword,
    TResult? Function(_Error value)? error,
  }) {
    return error?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Submitting value)? submitting,
    TResult Function(_Success value)? success,
    TResult Function(_NeedsConfirmation value)? needsConfirmation,
    TResult Function(_ResetCode value)? resetCode,
    TResult Function(_ResetPassword value)? resetPassword,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(this);
    }
    return orElse();
  }
}

abstract class _Error implements LoginState {
  const factory _Error(final Failure failure) = _$ErrorImpl;

  Failure get failure;

  /// Create a copy of LoginState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ErrorImplCopyWith<_$ErrorImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
