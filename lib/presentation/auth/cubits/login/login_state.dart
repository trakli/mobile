part of 'login_cubit.dart';

@freezed
class LoginState with _$LoginState {
  const factory LoginState.initial() = _Initial;
  const factory LoginState.submitting() = _Submitting;
  const factory LoginState.success(UserEntity user) = _Success;

  /// Signing in as [user] would delete another account's unsynced changes.
  const factory LoginState.needsConfirmation({
    required UserEntity user,
    String? previousEmail,
  }) = _NeedsConfirmation;
  const factory LoginState.resetCode(ApiResponse response) = _ResetCode;
  const factory LoginState.resetPassword(ApiResponse response) = _ResetPassword;
  const factory LoginState.error(Failure failure) = _Error;
}
