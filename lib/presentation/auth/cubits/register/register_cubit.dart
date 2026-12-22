import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/data/datasources/core/api_response.dart';
import 'package:trakli/domain/entities/user_entity.dart';
import 'package:trakli/domain/usecases/auth/cancel_sign_in_usecase.dart';
import 'package:trakli/domain/usecases/auth/confirm_sign_in_usecase.dart';
import 'package:trakli/domain/usecases/auth/get_otp_usecase.dart';
import 'package:trakli/domain/usecases/auth/register_usecase.dart';
import 'package:trakli/domain/usecases/auth/verify_email_usecase.dart';

part 'register_cubit.freezed.dart';
part 'register_state.dart';

@injectable
class RegisterCubit extends Cubit<RegisterState> {
  final RegisterUseCase _registerUseCase;
  final GetOtpCodeUseCase _getOtpCodeUseCase;
  final VerifyEmailUseCase _verifyEmailUseCase;
  final ConfirmSignInUseCase _confirmSignIn;
  final CancelSignInUseCase _cancelSignIn;

  RegisterCubit(
    this._registerUseCase,
    this._getOtpCodeUseCase,
    this._verifyEmailUseCase,
    this._confirmSignIn,
    this._cancelSignIn,
  ) : super(const RegisterState.initial());

  Future<void> register({
    required String firstName,
    String? lastName,
    required String username,
    required String phone,
    required String password,
    required String email,
  }) async {
    emit(const RegisterState.submitting());

    final result = await _registerUseCase(
      RegisterParams(
        firstName: firstName,
        lastName: lastName,
        username: username,
        phone: phone,
        password: password,
        email: email,
      ),
    );

    result.fold(
      (failure) => emit(RegisterState.error(failure)),
      (signIn) => signIn.when(
        done: (user) => emit(RegisterState.success(user)),
        needsConfirmation: (user, previousEmail) => emit(
          RegisterState.needsConfirmation(
            user: user,
            previousEmail: previousEmail,
          ),
        ),
      ),
    );
  }

  /// The user agreed to delete the other account's unsynced changes.
  Future<void> confirmSignIn() async {
    if (state is! _NeedsConfirmation) return;
    emit(const RegisterState.submitting());
    final result = await _confirmSignIn(NoParams());
    result.fold(
      (failure) => emit(RegisterState.error(failure)),
      (user) => emit(RegisterState.success(user)),
    );
  }

  /// The user kept the other account's changes; nothing was written.
  Future<void> cancelSignIn() async {
    if (state is! _NeedsConfirmation) return;
    await _cancelSignIn(NoParams());
    emit(const RegisterState.initial());
  }

  Future<void> getOtpCode({
    String? email,
    String? phone,
    required String type,
  }) async {
    emit(const RegisterState.submitting());

    final result = await _getOtpCodeUseCase(
      GetOtpCodeParams(
        email: email,
        phone: phone,
        type: type,
      ),
    );

    result.fold(
      (failure) {
        emit(RegisterState.error(failure));
      },
      (response) {
        emit(RegisterState.process(response));
      },
    );
  }

  Future<void> verifyEmail({
    String? email,
    String? phone,
    required String type,
    required String code,
  }) async {
    emit(const RegisterState.submitting());

    final result = await _verifyEmailUseCase(
      VerifyEmailParams(
        email: email,
        phone: phone,
        code: code,
        type: type,
      ),
    );

    result.fold(
      (failure) {
        emit(RegisterState.error(failure));
      },
      (response) {
        emit(RegisterState.process(response));
      },
    );
  }
}
