// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sign_in_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$SignInResult {
  UserEntity get user => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(UserEntity user) done,
    required TResult Function(UserEntity user, String? previousEmail)
        needsConfirmation,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(UserEntity user)? done,
    TResult? Function(UserEntity user, String? previousEmail)?
        needsConfirmation,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(UserEntity user)? done,
    TResult Function(UserEntity user, String? previousEmail)? needsConfirmation,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(SignInDone value) done,
    required TResult Function(SignInNeedsConfirmation value) needsConfirmation,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(SignInDone value)? done,
    TResult? Function(SignInNeedsConfirmation value)? needsConfirmation,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(SignInDone value)? done,
    TResult Function(SignInNeedsConfirmation value)? needsConfirmation,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;

  /// Create a copy of SignInResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SignInResultCopyWith<SignInResult> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SignInResultCopyWith<$Res> {
  factory $SignInResultCopyWith(
          SignInResult value, $Res Function(SignInResult) then) =
      _$SignInResultCopyWithImpl<$Res, SignInResult>;
  @useResult
  $Res call({UserEntity user});

  $UserEntityCopyWith<$Res> get user;
}

/// @nodoc
class _$SignInResultCopyWithImpl<$Res, $Val extends SignInResult>
    implements $SignInResultCopyWith<$Res> {
  _$SignInResultCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SignInResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? user = null,
  }) {
    return _then(_value.copyWith(
      user: null == user
          ? _value.user
          : user // ignore: cast_nullable_to_non_nullable
              as UserEntity,
    ) as $Val);
  }

  /// Create a copy of SignInResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserEntityCopyWith<$Res> get user {
    return $UserEntityCopyWith<$Res>(_value.user, (value) {
      return _then(_value.copyWith(user: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$SignInDoneImplCopyWith<$Res>
    implements $SignInResultCopyWith<$Res> {
  factory _$$SignInDoneImplCopyWith(
          _$SignInDoneImpl value, $Res Function(_$SignInDoneImpl) then) =
      __$$SignInDoneImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({UserEntity user});

  @override
  $UserEntityCopyWith<$Res> get user;
}

/// @nodoc
class __$$SignInDoneImplCopyWithImpl<$Res>
    extends _$SignInResultCopyWithImpl<$Res, _$SignInDoneImpl>
    implements _$$SignInDoneImplCopyWith<$Res> {
  __$$SignInDoneImplCopyWithImpl(
      _$SignInDoneImpl _value, $Res Function(_$SignInDoneImpl) _then)
      : super(_value, _then);

  /// Create a copy of SignInResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? user = null,
  }) {
    return _then(_$SignInDoneImpl(
      null == user
          ? _value.user
          : user // ignore: cast_nullable_to_non_nullable
              as UserEntity,
    ));
  }
}

/// @nodoc

class _$SignInDoneImpl implements SignInDone {
  const _$SignInDoneImpl(this.user);

  @override
  final UserEntity user;

  @override
  String toString() {
    return 'SignInResult.done(user: $user)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SignInDoneImpl &&
            (identical(other.user, user) || other.user == user));
  }

  @override
  int get hashCode => Object.hash(runtimeType, user);

  /// Create a copy of SignInResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SignInDoneImplCopyWith<_$SignInDoneImpl> get copyWith =>
      __$$SignInDoneImplCopyWithImpl<_$SignInDoneImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(UserEntity user) done,
    required TResult Function(UserEntity user, String? previousEmail)
        needsConfirmation,
  }) {
    return done(user);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(UserEntity user)? done,
    TResult? Function(UserEntity user, String? previousEmail)?
        needsConfirmation,
  }) {
    return done?.call(user);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(UserEntity user)? done,
    TResult Function(UserEntity user, String? previousEmail)? needsConfirmation,
    required TResult orElse(),
  }) {
    if (done != null) {
      return done(user);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(SignInDone value) done,
    required TResult Function(SignInNeedsConfirmation value) needsConfirmation,
  }) {
    return done(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(SignInDone value)? done,
    TResult? Function(SignInNeedsConfirmation value)? needsConfirmation,
  }) {
    return done?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(SignInDone value)? done,
    TResult Function(SignInNeedsConfirmation value)? needsConfirmation,
    required TResult orElse(),
  }) {
    if (done != null) {
      return done(this);
    }
    return orElse();
  }
}

abstract class SignInDone implements SignInResult {
  const factory SignInDone(final UserEntity user) = _$SignInDoneImpl;

  @override
  UserEntity get user;

  /// Create a copy of SignInResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SignInDoneImplCopyWith<_$SignInDoneImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$SignInNeedsConfirmationImplCopyWith<$Res>
    implements $SignInResultCopyWith<$Res> {
  factory _$$SignInNeedsConfirmationImplCopyWith(
          _$SignInNeedsConfirmationImpl value,
          $Res Function(_$SignInNeedsConfirmationImpl) then) =
      __$$SignInNeedsConfirmationImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({UserEntity user, String? previousEmail});

  @override
  $UserEntityCopyWith<$Res> get user;
}

/// @nodoc
class __$$SignInNeedsConfirmationImplCopyWithImpl<$Res>
    extends _$SignInResultCopyWithImpl<$Res, _$SignInNeedsConfirmationImpl>
    implements _$$SignInNeedsConfirmationImplCopyWith<$Res> {
  __$$SignInNeedsConfirmationImplCopyWithImpl(
      _$SignInNeedsConfirmationImpl _value,
      $Res Function(_$SignInNeedsConfirmationImpl) _then)
      : super(_value, _then);

  /// Create a copy of SignInResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? user = null,
    Object? previousEmail = freezed,
  }) {
    return _then(_$SignInNeedsConfirmationImpl(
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
}

/// @nodoc

class _$SignInNeedsConfirmationImpl implements SignInNeedsConfirmation {
  const _$SignInNeedsConfirmationImpl({required this.user, this.previousEmail});

  @override
  final UserEntity user;
  @override
  final String? previousEmail;

  @override
  String toString() {
    return 'SignInResult.needsConfirmation(user: $user, previousEmail: $previousEmail)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SignInNeedsConfirmationImpl &&
            (identical(other.user, user) || other.user == user) &&
            (identical(other.previousEmail, previousEmail) ||
                other.previousEmail == previousEmail));
  }

  @override
  int get hashCode => Object.hash(runtimeType, user, previousEmail);

  /// Create a copy of SignInResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SignInNeedsConfirmationImplCopyWith<_$SignInNeedsConfirmationImpl>
      get copyWith => __$$SignInNeedsConfirmationImplCopyWithImpl<
          _$SignInNeedsConfirmationImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(UserEntity user) done,
    required TResult Function(UserEntity user, String? previousEmail)
        needsConfirmation,
  }) {
    return needsConfirmation(user, previousEmail);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(UserEntity user)? done,
    TResult? Function(UserEntity user, String? previousEmail)?
        needsConfirmation,
  }) {
    return needsConfirmation?.call(user, previousEmail);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(UserEntity user)? done,
    TResult Function(UserEntity user, String? previousEmail)? needsConfirmation,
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
    required TResult Function(SignInDone value) done,
    required TResult Function(SignInNeedsConfirmation value) needsConfirmation,
  }) {
    return needsConfirmation(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(SignInDone value)? done,
    TResult? Function(SignInNeedsConfirmation value)? needsConfirmation,
  }) {
    return needsConfirmation?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(SignInDone value)? done,
    TResult Function(SignInNeedsConfirmation value)? needsConfirmation,
    required TResult orElse(),
  }) {
    if (needsConfirmation != null) {
      return needsConfirmation(this);
    }
    return orElse();
  }
}

abstract class SignInNeedsConfirmation implements SignInResult {
  const factory SignInNeedsConfirmation(
      {required final UserEntity user,
      final String? previousEmail}) = _$SignInNeedsConfirmationImpl;

  @override
  UserEntity get user;
  String? get previousEmail;

  /// Create a copy of SignInResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SignInNeedsConfirmationImplCopyWith<_$SignInNeedsConfirmationImpl>
      get copyWith => throw _privateConstructorUsedError;
}
