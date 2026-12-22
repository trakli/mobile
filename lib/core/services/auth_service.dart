import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/data/datasources/auth/token_manager.dart';
import 'package:trakli/di/injection.dart';
import 'package:trakli/domain/repositories/auth_repository.dart';

/// Service to handle authentication state changes globally
/// This service provides methods to handle authentication-related operations
/// such as ending a revoked session and token validation
@injectable
class AuthService {
  final TokenManager _tokenManager;
  final AuthRepository Function() _authRepository;

  // Lazy: the repository needs Dio, whose interceptors need this service.
  AuthService(this._tokenManager)
      : _authRepository = (() => getIt<AuthRepository>());

  @visibleForTesting
  AuthService.withRepository(this._tokenManager, AuthRepository repository)
      : _authRepository = (() => repository);

  /// One 401 burst ends the session once, however many requests failed.
  static Future<void>? _inFlight;

  /// On a 401 the token was revoked: end the session but keep the data.
  Future<void> handleUnauthorized() {
    return _inFlight ??= _expire().whenComplete(() => _inFlight = null);
  }

  Future<void> _expire() async {
    try {
      await _authRepository().expireSession();
    } catch (_) {
      // Whatever failed, the revoked token must not be sent again.
      await _tokenManager.clearToken();
    }
  }

  /// Check if user is currently authenticated
  Future<bool> isAuthenticated() async {
    final hasToken = await _tokenManager.hasToken;
    return hasToken;
  }

  /// Get the current auth token
  Future<String?> getCurrentToken() async {
    return await _tokenManager.token;
  }

  /// Clear all authentication data
  Future<void> clearAuthData() async {
    await _tokenManager.clearToken();
  }
}
