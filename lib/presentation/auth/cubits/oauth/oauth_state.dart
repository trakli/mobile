part of 'oauth_cubit.dart';

@freezed
class OAuthState with _$OAuthState {
  const factory OAuthState.initial() = _Initial;
  const factory OAuthState.submitting() = _Submitting;
  const factory OAuthState.success(UserEntity user) = _Success;

  /// Signing in as [user] would delete another account's unsynced changes.
  const factory OAuthState.needsConfirmation({
    required UserEntity user,
    String? previousEmail,
  }) = _NeedsConfirmation;
  const factory OAuthState.error(Failure failure) = _Error;
}
