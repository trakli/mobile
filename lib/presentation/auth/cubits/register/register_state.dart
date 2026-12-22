part of 'register_cubit.dart';

@freezed
class RegisterState with _$RegisterState {
  const factory RegisterState.initial() = _Initial;
  const factory RegisterState.submitting() = _Submitting;
  const factory RegisterState.success(UserEntity user) = _Success;

  /// Registering as [user] would delete another account's unsynced changes.
  const factory RegisterState.needsConfirmation({
    required UserEntity user,
    String? previousEmail,
  }) = _NeedsConfirmation;
  const factory RegisterState.process(ApiResponse response) = _Process;
  const factory RegisterState.error(Failure failure) = _Error;
}
