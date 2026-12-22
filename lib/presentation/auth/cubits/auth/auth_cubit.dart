import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/error/crash_reporting/user_context_service.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/core/utils/services/logger.dart';
import 'package:trakli/domain/entities/auth_status.dart';
import 'package:trakli/domain/entities/user_entity.dart';
import 'package:trakli/domain/usecases/auth/delete_account_usecase.dart';
import 'package:trakli/domain/usecases/auth/get_loggedin_user.dart';
import 'package:trakli/domain/usecases/auth/logout_usecase.dart';
import 'package:trakli/domain/usecases/auth/stream_auth_status.dart';
import 'package:trakli/domain/usecases/billing/identify_purchases_user_usecase.dart';
import 'package:trakli/domain/usecases/billing/logout_purchases_user_usecase.dart';

part 'auth_cubit.freezed.dart';
part 'auth_state.dart';

@injectable
class AuthCubit extends Cubit<AuthState> {
  final StreamAuthStatus _streamAuthStatus;
  final GetLoggedInUser _getLoggedInUser;
  StreamSubscription<AuthStatus>? _authSubscription;
  final LogoutUsecase _logoutUsecase;
  final DeleteAccountUseCase _deleteAccountUseCase;
  final UserContextService _userContextService;
  final IdentifyPurchasesUserUseCase _identifyPurchasesUser;
  final LogoutPurchasesUserUseCase _logoutPurchasesUser;

  /// Serializes auth-status handling so a sign-in cannot identify RevenueCat
  /// while the previous sign-out is still logging that user out.
  Future<void> _authQueue = Future<void>.value();

  AuthCubit(
    this._streamAuthStatus,
    this._getLoggedInUser,
    this._logoutUsecase,
    this._deleteAccountUseCase,
    this._userContextService,
    this._identifyPurchasesUser,
    this._logoutPurchasesUser,
  ) : super(const AuthState.initial());

  void listenToAuthStatus() {
    _authSubscription?.cancel();
    _authSubscription = _streamAuthStatus(NoParams()).listen((authStatus) {
      _authQueue = _authQueue.then((_) async {
        try {
          await _handleAuthStatus(authStatus);
        } catch (error) {
          logger.w('Auth status handling failed: $error');
        }
      });
    });
  }

  Future<void> _handleAuthStatus(AuthStatus authStatus) async {
    switch (authStatus) {
      case AuthStatus.authenticated:
        final result = await _getLoggedInUser(NoParams());
        await result.fold(
          (failure) async => emit(AuthState.error(failure)),
          (user) async {
            // Identify RevenueCat with this account before the UI reads
            // billing status. Otherwise sign-in can load the anonymous
            // customer left by sign-out and show the upgrade action again.
            try {
              await _identifyPurchasesUser(NoParams())
                  .timeout(const Duration(seconds: 12));
            } catch (e) {
              logger.w('Failed to identify purchases user: $e');
            }
            if (isClosed) return;
            emit(AuthState.authenticated(user));
            await _setUserContext(user);
          },
        );
        break;
      case AuthStatus.unauthenticated:
        await _logoutPurchasesSafely();
        if (isClosed) return;
        emit(const AuthState.unauthenticated());
        await _clearUserContext();
        break;
      case AuthStatus.signedOut:
        await _logoutPurchasesSafely();
        if (isClosed) return;
        emit(const AuthState.signedOut());
        await _clearUserContext();
        break;
      case AuthStatus.unknown:
        await _logoutPurchasesSafely();
        if (isClosed) return;
        emit(const AuthState.unauthenticated());
        await _clearUserContext();
        break;
    }
  }

  Future<void> _logoutPurchasesSafely() async {
    try {
      await _logoutPurchasesUser(NoParams())
          .timeout(const Duration(seconds: 8));
    } catch (e) {
      logger.w('Failed to log out purchases user: $e');
    }
  }

  /// Set user context in crash reporting
  Future<void> _setUserContext(UserEntity user) async {
    final success = await _userContextService.setUserContext(user);
    if (!success) {
      logger.w('Failed to set user context for user: ${user.email}');
    }
  }

  /// Clear user context when user logs out
  Future<void> _clearUserContext() async {
    final success = await _userContextService.clearUserContext();
    if (!success) {
      logger.w('Failed to clear user context');
    }
  }

  void triggerAuthCheck() {
    listenToAuthStatus();
  }

  Future<void> logout() async {
    final result = await _logoutUsecase(NoParams());

    result.fold(
      (failure) => emit(AuthState.error(failure)),
      (_) {
        // If already unauthenticated, emit to trigger listener
        // If authenticated, stream listener will handle it (no duplicate)
        if (state is _Unauthenticated || state is _SignedOut) {
          emit(const AuthState.initial());
          emit(const AuthState.unauthenticated());
          _clearUserContext();
        }
        // For authenticated users, stream listener already emitted, so do nothing
      },
    );
  }

  Future<void> deleteAccount({String? reason}) async {
    final result =
        await _deleteAccountUseCase(DeleteAccountParams(reason: reason));

    result.fold(
      (failure) => emit(AuthState.error(failure)),
      (_) {
        logout();
      },
    );
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
