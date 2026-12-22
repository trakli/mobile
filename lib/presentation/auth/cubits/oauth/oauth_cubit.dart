import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/services/oauth_service.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/data/datasources/auth/auth_remote_data_source.dart';
import 'package:trakli/domain/entities/sign_in_result.dart';
import 'package:trakli/domain/entities/user_entity.dart';
import 'package:trakli/domain/usecases/auth/cancel_sign_in_usecase.dart';
import 'package:trakli/domain/usecases/auth/confirm_sign_in_usecase.dart';

part 'oauth_cubit.freezed.dart';
part 'oauth_state.dart';

@injectable
class OAuthCubit extends Cubit<OAuthState> {
  final OAuthService _oauthService;
  final ConfirmSignInUseCase _confirmSignIn;
  final CancelSignInUseCase _cancelSignIn;

  OAuthCubit(this._oauthService, this._confirmSignIn, this._cancelSignIn)
      : super(const OAuthState.initial());

  /// Unified method for social authentication
  Future<void> signInWithSocial(SocialAuthType type) async {
    if (state is _Submitting) return;
    emit(const OAuthState.submitting());
    _emitSignIn(await _oauthService.signInWithSocial(type));
  }

  /// Sign in with Google
  Future<void> signInWithGoogle() async {
    await signInWithSocial(SocialAuthType.google);
  }

  /// Sign in with Apple
  Future<void> signInWithApple() async {
    await signInWithSocial(SocialAuthType.apple);
  }

  /// The user agreed to delete the other account's unsynced changes.
  Future<void> confirmSignIn() async {
    if (state is! _NeedsConfirmation) return;
    emit(const OAuthState.submitting());
    final result = await _confirmSignIn(NoParams());
    result.fold(
      (failure) => emit(OAuthState.error(failure)),
      (user) => emit(OAuthState.success(user)),
    );
  }

  /// The user kept the other account's changes; nothing was written.
  Future<void> cancelSignIn() async {
    if (state is! _NeedsConfirmation) return;
    await _cancelSignIn(NoParams());
    emit(const OAuthState.initial());
  }

  void _emitSignIn(Either<Failure, SignInResult> result) {
    result.fold(
      (failure) => emit(OAuthState.error(failure)),
      (signIn) => signIn.when(
        done: (user) => emit(OAuthState.success(user)),
        needsConfirmation: (user, previousEmail) => emit(
          OAuthState.needsConfirmation(
            user: user,
            previousEmail: previousEmail,
          ),
        ),
      ),
    );
  }
}
