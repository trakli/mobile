import 'dart:async';

import 'package:dio/dio.dart';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/constants/config_constants.dart';
import 'package:trakli/core/error/error_handler.dart';
import 'package:trakli/core/error/exceptions.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/error/repository_error_handler.dart';
import 'package:trakli/core/network/network_info.dart';
import 'package:trakli/core/sync/sync_plan_gate.dart';
import 'package:trakli/core/utils/services/logger.dart';
import 'package:trakli/data/database/app_database.dart';
import 'package:trakli/data/datasources/auth/auth_local_data_source.dart';
import 'package:trakli/data/datasources/auth/auth_remote_data_source.dart';
import 'package:trakli/data/datasources/auth/dto/auth_response_dto.dart';
import 'package:trakli/data/datasources/auth/preference_manager.dart';
import 'package:trakli/data/datasources/auth/token_manager.dart';
import 'package:trakli/data/datasources/configuration/configuration_remote_datasource.dart';
import 'package:trakli/data/datasources/core/api_response.dart';
import 'package:trakli/data/mappers/user_mapper.dart';
import 'package:trakli/data/sync/config_sync_handler.dart';
import 'package:trakli/data/sync/group_sync_handler.dart';
import 'package:trakli/data/sync/wallet_sync_handler.dart';
import 'package:trakli/domain/entities/auth_status.dart';
import 'package:trakli/domain/entities/user_entity.dart';
import 'package:trakli/domain/repositories/auth_repository.dart';

@Singleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;
  final TokenManager _tokenManager;
  final PreferenceManager _preferenceManager;
  final ConfigRemoteDataSource _configRemoteDataSource;
  final ConfigSyncHandler _configSyncHandler;
  final GroupSyncHandler _groupSyncHandler;
  final WalletSyncHandler _walletSyncHandler;
  final AppDatabase _database;
  final SyncPlanGate _syncPlanGate;
  final _authStatusController = StreamController<AuthStatus>.broadcast();

  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
    required NetworkInfo networkInfo,
    required TokenManager tokenManager,
    required PreferenceManager preferenceManager,
    required ConfigRemoteDataSource configRemoteDataSource,
    required ConfigSyncHandler configSyncHandler,
    required GroupSyncHandler groupSyncHandler,
    required WalletSyncHandler walletSyncHandler,
    required AppDatabase database,
    required SyncPlanGate syncPlanGate,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _tokenManager = tokenManager,
        _preferenceManager = preferenceManager,
        _configRemoteDataSource = configRemoteDataSource,
        _configSyncHandler = configSyncHandler,
        _groupSyncHandler = groupSyncHandler,
        _walletSyncHandler = walletSyncHandler,
        _database = database,
        _syncPlanGate = syncPlanGate;

  @override
  Stream<AuthStatus> get authStatus async* {
    final userId = await _preferenceManager.getUserId();

    if (userId != null) {
      final user = await _localDataSource.getUser(userId);
      if (user != null) {
        yield AuthStatus.authenticated;
        validateAuthConsistency();
      } else {
        yield AuthStatus.unauthenticated;
      }
    } else {
      yield AuthStatus.unauthenticated;
    }

    yield* _authStatusController.stream;
  }

  /// Checks for token/userId mismatches and logs out user if needed
  @override
  Future<void> validateAuthConsistency() async {
    final userId = await _preferenceManager.getUserId();

    final hasToken = await _tokenManager.hasToken;

    if (userId != null && !hasToken) {
      await _performLogout();
    }

    if (hasToken && userId == null) {
      await _performLogout();
    }
  }

  /// Shared logout logic
  Future<void> _performLogout() async {
    await _tokenManager.clearToken();
    await _preferenceManager.clearAll();
    await _localDataSource.deleteUser();
    await _localDataSource.clearDatabase();
    // Onboarding is now managed via ConfigRepository
    _authStatusController.add(AuthStatus.unauthenticated);
  }

  Future<UserEntity> _handleAuthResponse(
    AuthResponseDto authResponse, {
    bool shouldClearCache = false,
  }) async {
    final newUser = User.fromJson(authResponse.user);
    final currentUserId = await _preferenceManager.getUserId();
    if ((currentUserId != null && currentUserId != newUser.id) ||
        (shouldClearCache && currentUserId == null)) {
      await _localDataSource.clearDatabase();
    }

    await _tokenManager.persistToken(authResponse.accessToken);

    // Fetch and save configurations from remote BEFORE emitting authenticated state
    // This will ensure configs are available when onboarding checks run
    await _fetchAndSaveConfigs();

    await _localDataSource.saveUser(newUser);
    await _preferenceManager.saveUserId(newUser.id);

    _authStatusController.add(AuthStatus.authenticated);

    return UserMapper.toDomain(newUser);
  }

  /// Runs one of the remote reads login merges, returning null when the
  /// server refuses it because the account's plan excludes sync.
  ///
  /// Every other failure is raised as it was before, so a real outage still
  /// fails the login rather than quietly signing someone in against stale
  /// local data.
  Future<T?> _pullForLogin<T>(Future<T> Function() read) async {
    try {
      return await read();
    } on DioException catch (err) {
      if (SyncPlanGate.isRefusal(err)) return null;
      throw ErrorHandler.handleDioException(err);
    } catch (error, stackTrace) {
      throw ErrorHandler.handleUnknownException(error, stackTrace);
    }
  }

  /// Fetches configurations from remote and saves them locally
  /// This is called during login to ensure configs are available immediately
  /// for onboarding checks. The sync system will handle future updates.
  Future<void> _fetchAndSaveConfigs() async {
    try {
      // Fetch all configs, groups and wallets from remote
      final remoteConfigs = await _pullForLogin(
        () => _configRemoteDataSource.getAllConfigs(),
      );
      final remoteGroups = await _pullForLogin(
        () => _groupSyncHandler.restGetAllRemote(),
      );
      final remoteWallets = await _pullForLogin(
        () => _walletSyncHandler.restGetAllRemote(),
      );

      // The server refuses the group and wallet reads when the plan excludes
      // sync. That is the ordinary state of a free account, not a broken
      // login: it has nothing on the server to pull down. Whatever did come
      // back is still merged — the configs carry the onboarding state, and
      // throwing them away would send the user back through setup.
      final syncRefused = remoteGroups == null || remoteWallets == null;
      if (syncRefused) {
        _syncPlanGate.refuse();
        logger.i(
          'The plan does not include sync, so the server refused the group '
          'and wallet reads. Login continues with configs only.',
        );
      }

      // Build lookup sets for clientIds so we can validate default refs
      final groupClientIds =
          (remoteGroups ?? const []).map((g) => g.clientId).toSet();
      final walletClientIds =
          (remoteWallets ?? const []).map((w) => w.clientId).toSet();

      // Identify any default-group/default-wallet configs that reference
      // non-existent groups or wallets. We will delete those configs remotely
      // so the app can create/set new defaults.
      final partition = partitionLoginConfigs(
        configs: remoteConfigs ?? const [],
        groupClientIds: groupClientIds,
        walletClientIds: walletClientIds,
      );
      final invalidDefaultConfigs = partition.stale;
      final filteredConfigs = partition.keep;

      // Attempt to delete invalid default configs on the server so the app
      // is free to create new defaults. Failures here are fatal.
      for (final bad in invalidDefaultConfigs) {
        try {
          await _configRemoteDataSource.deleteConfig(bad.key);
          logger.i('Deleted invalid remote config with key=${bad.key}');
        } catch (e, st) {
          logger.e('Failed to delete invalid remote config ${bad.key}: $e',
              error: e, stackTrace: st);
          rethrow;
        }
      }

      // Upsert groups, wallets and configs in a single transaction so local
      // state remains consistent after login.
      await _database.transaction(() async {
        if (remoteGroups != null && remoteGroups.isNotEmpty) {
          await _groupSyncHandler.upsertAllLocal(remoteGroups);
        }

        if (remoteWallets != null && remoteWallets.isNotEmpty) {
          await _walletSyncHandler.upsertAllLocal(remoteWallets);
        }

        if (filteredConfigs.isNotEmpty) {
          await _configSyncHandler.upsertAllLocal(filteredConfigs);
        }
      });

      logger.i(
          'Successfully fetched and saved ${remoteConfigs?.length ?? 0} configurations, '
          '${remoteGroups?.length ?? 0} groups and ${remoteWallets?.length ?? 0} wallets after login');
    } catch (e, stackTrace) {
      // Clear any tokens and user data that were set before this failure
      await _tokenManager.clearToken();
      await _preferenceManager.clearAll();
      await _localDataSource.deleteUser();
      await _localDataSource.clearDatabase();

      logger.e('Failed to fetch configurations after login: $e',
          error: e, stackTrace: stackTrace);

      // Rethrow so login completely fails and user is not authenticated
      rethrow;
    }
  }

  @override
  Future<Either<Failure, UserEntity>> loginWithEmailPassword({
    required String email,
    required String password,
  }) async {
    return RepositoryErrorHandler.handleApiCall<UserEntity>(() async {
      final authResponse = await _remoteDataSource.loginWithEmailPassword(
        email: email,
        password: password,
      );
      return _handleAuthResponse(authResponse, shouldClearCache: true);
    });
  }

  @override
  Future<Either<Failure, UserEntity>> loginAppleAndGoogle({
    required String idToken,
    required SocialAuthType type,
  }) async {
    return RepositoryErrorHandler.handleApiCall<UserEntity>(() async {
      final authResponse = await _remoteDataSource.loginAppleAndGoogle(
        idToken: idToken,
        type: type,
      );
      return _handleAuthResponse(authResponse, shouldClearCache: true);
    });
  }

  @override
  Future<Either<Failure, UserEntity>> createUser({
    required String firstName,
    String? lastName,
    required String email,
    String? username,
    String? phone,
    required String password,
  }) async {
    return RepositoryErrorHandler.handleApiCall<UserEntity>(() async {
      final authResponse = await _remoteDataSource.createUser(
        firstName: firstName,
        lastName: lastName,
        username: username,
        phone: phone,
        password: password,
        email: email,
      );
      return _handleAuthResponse(authResponse);
    });
  }

  @override
  Future<Either<Failure, UserEntity>> loginWithPhonePassword({
    required String phone,
    required String password,
  }) async {
    return RepositoryErrorHandler.handleApiCall<UserEntity>(() async {
      final authResponse = await _remoteDataSource.loginWithPhonePassword(
        phone: phone,
        password: password,
      );
      return _handleAuthResponse(authResponse, shouldClearCache: true);
    });
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    return RepositoryErrorHandler.handleApiCall<Unit>(() async {
      await _performLogout();
      return unit;
    });
  }

  void dispose() {
    _authStatusController.close();
  }

  @override
  Future<Either<Failure, UserEntity>> getLoggedInUser() async {
    return RepositoryErrorHandler.handleApiCall<UserEntity>(() async {
      final userId = await _preferenceManager.getUserId();

      if (userId == null) {
        throw NotFoundException('User not found');
      }

      final user = await _localDataSource.getUser(userId);

      if (user == null) {
        throw NotFoundException('User not found');
      }

      return UserMapper.toDomain(user);
    });
  }

  @override
  Future<Either<Failure, bool>> isOnboardingCompleted() async {
    return RepositoryErrorHandler.handleApiCall<bool>(() async {
      return await _preferenceManager.isOnboardingCompleted();
    });
  }

  @override
  Future<Either<Failure, Unit>> onboardingCompleted() async {
    return RepositoryErrorHandler.handleApiCall<Unit>(() async {
      await _preferenceManager.onboardingCompleted();
      return unit;
    });
  }

  @override
  Future<Either<Failure, bool>> isWelcomeOfferSeen() async {
    return RepositoryErrorHandler.handleApiCall<bool>(() async {
      return await _preferenceManager.isWelcomeOfferSeen();
    });
  }

  @override
  Future<Either<Failure, Unit>> markWelcomeOfferSeen() async {
    return RepositoryErrorHandler.handleApiCall<Unit>(() async {
      await _preferenceManager.markWelcomeOfferSeen();
      return unit;
    });
  }

  @override
  Future<Either<Failure, ApiResponse>> passwordResetCode({
    required String email,
  }) async {
    return RepositoryErrorHandler.handleApiCall<ApiResponse>(() async {
      final authResponse = await _remoteDataSource.passwordResetCode(
        email: email,
      );
      return authResponse;
    });
  }

  @override
  Future<Either<Failure, ApiResponse>> passwordReset({
    required String email,
    required int code,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    return RepositoryErrorHandler.handleApiCall<ApiResponse>(() async {
      final authResponse = await _remoteDataSource.passwordReset(
        email: email,
        code: code,
        newPassword: newPassword,
        newPasswordConfirmation: newPasswordConfirmation,
      );
      return authResponse;
    });
  }

  @override
  Future<Either<Failure, ApiResponse>> getOtpCode({
    String? email,
    String? phone,
    required String type,
  }) async {
    return RepositoryErrorHandler.handleApiCall<ApiResponse>(() async {
      final authResponse = await _remoteDataSource.getOtpCode(
        email: email,
        phone: phone,
        type: type,
      );
      return authResponse;
    });
  }

  @override
  Future<Either<Failure, ApiResponse>> verifyEmail({
    String? email,
    String? phone,
    required String type,
    required String code,
  }) async {
    return RepositoryErrorHandler.handleApiCall<ApiResponse>(() async {
      final authResponse = await _remoteDataSource.verifyEmail(
        email: email,
        phone: phone,
        code: code,
        type: type,
      );
      return authResponse;
    });
  }

  @override
  Future<Either<Failure, Unit>> deleteAccount({String? reason}) async {
    return RepositoryErrorHandler.handleApiCall<Unit>(() async {
      await _remoteDataSource.deleteAccount(reason: reason);
      return unit;
    });
  }
}

/// The two piles login sorts the account's configs into: the ones it keeps
/// and saves locally, and the stale defaults it may delete on the server.
class LoginConfigPartition {
  const LoginConfigPartition({required this.keep, required this.stale});

  final List<Config> keep;
  final List<Config> stale;
}

/// Sorts [configs] into the ones login keeps and the stale defaults it may
/// delete.
///
/// A `defaultGroup` or `defaultWallet` is only called stale when it fails to
/// match a list that actually arrived carrying entries. A read the plan
/// refused yields an empty set, and so does one that quietly came back with
/// nothing — on either, every default would look dangling. Deleting on that
/// guess strips the config from the server for every device on the account,
/// and `_isOnboardingCompleteWithDefaults` then fails forever because it
/// wants all four configs. So each list gates only its own default, and only
/// once it has something to match against.
LoginConfigPartition partitionLoginConfigs({
  required List<Config> configs,
  required Set<String> groupClientIds,
  required Set<String> walletClientIds,
}) {
  final canValidateGroups = groupClientIds.isNotEmpty;
  final canValidateWallets = walletClientIds.isNotEmpty;

  final keep = <Config>[];
  final stale = <Config>[];

  for (final c in configs) {
    try {
      final key = c.key;
      final value = c.value;
      if (key == ConfigConstants.defaultGroup) {
        if (!canValidateGroups ||
            (value is String && groupClientIds.contains(value))) {
          keep.add(c);
        } else {
          stale.add(c);
        }
        continue;
      }
      if (key == ConfigConstants.defaultWallet) {
        if (!canValidateWallets ||
            (value is String && walletClientIds.contains(value))) {
          keep.add(c);
        } else {
          stale.add(c);
        }
        continue;
      }
      keep.add(c);
    } catch (_) {
      keep.add(c);
    }
  }

  return LoginConfigPartition(keep: keep, stale: stale);
}
