import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/data/datasources/auth/auth_remote_data_source.dart';
import 'package:trakli/data/datasources/core/api_response.dart';
import 'package:trakli/domain/entities/auth_status.dart';
import 'package:trakli/domain/entities/sign_in_result.dart';
import 'package:trakli/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, SignInResult>> loginWithEmailPassword({
    required String email,
    required String password,
  });

  Future<Either<Failure, SignInResult>> loginWithPhonePassword({
    required String phone,
    required String password,
  });

  Future<Either<Failure, SignInResult>> loginAppleAndGoogle({
    required String idToken,
    required SocialAuthType type,
  });

  /// Completes a pending sign-in, replacing the phone's data.
  Future<Either<Failure, UserEntity>> confirmPendingSignIn();

  /// Drops the sign-in awaiting confirmation. Nothing was written.
  Future<void> cancelPendingSignIn();

  Future<Either<Failure, SignInResult>> createUser({
    required String firstName,
    required String email,
    required String password,
    String? lastName,
    String? username,
    String? phone,
  });

  Future<Either<Failure, ApiResponse>> passwordResetCode({
    required String email,
  });

  Future<Either<Failure, ApiResponse>> passwordReset({
    required String email,
    required int code,
    required String newPassword,
    required String newPasswordConfirmation,
  });

  Future<Either<Failure, ApiResponse>> getOtpCode({
    String? email,
    String? phone,
    required String type,
  });

  Future<Either<Failure, ApiResponse>> verifyEmail({
    String? email,
    String? phone,
    required String type,
    required String code,
  });

  Stream<AuthStatus> get authStatus;

  Future<Either<Failure, Unit>> logout();

  /// Ends a revoked session: drops the token, keeps the user row and data.
  Future<void> expireSession();

  /// Whether any local change has not reached the server yet.
  Future<Either<Failure, bool>> hasUnsyncedChanges();

  Future<Either<Failure, UserEntity>> getLoggedInUser();

  Future<Either<Failure, bool>> isOnboardingCompleted();

  Future<Either<Failure, Unit>> onboardingCompleted();

  Future<Either<Failure, bool>> isWelcomeOfferSeen();

  Future<Either<Failure, Unit>> markWelcomeOfferSeen();

  Future<void> validateAuthConsistency();

  Future<Either<Failure, Unit>> deleteAccount({String? reason});
}
