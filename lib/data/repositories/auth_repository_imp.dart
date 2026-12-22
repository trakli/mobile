import 'dart:async';

import 'package:dio/dio.dart';

import 'package:fpdart/fpdart.dart' hide Group;
import 'package:injectable/injectable.dart';
import 'package:trakli/core/constants/config_constants.dart';
import 'package:trakli/core/error/error_handler.dart';
import 'package:trakli/core/error/exceptions.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/error/repository_error_handler.dart';
import 'package:trakli/core/network/sign_in_request.dart';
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
import 'package:trakli/data/datasources/group/group_remote_datasource.dart';
import 'package:trakli/data/datasources/wallet/wallet_remote_datasource.dart';
import 'package:trakli/data/mappers/user_mapper.dart';
import 'package:trakli/data/sync/config_sync_handler.dart';
import 'package:trakli/data/sync/group_sync_handler.dart';
import 'package:trakli/data/sync/wallet_sync_handler.dart';
import 'package:trakli/domain/entities/auth_status.dart';
import 'package:trakli/domain/entities/sign_in_result.dart';
import 'package:trakli/domain/entities/user_entity.dart';
import 'package:trakli/domain/repositories/auth_repository.dart';

@Singleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;
  final TokenManager _tokenManager;
  final PreferenceManager _preferenceManager;
  final ConfigRemoteDataSource _configRemoteDataSource;
  final GroupRemoteDataSource _groupRemoteDataSource;
  final WalletRemoteDataSource _walletRemoteDataSource;
  final ConfigSyncHandler _configSyncHandler;
  final GroupSyncHandler _groupSyncHandler;
  final WalletSyncHandler _walletSyncHandler;
  final AppDatabase _database;
  final SyncPlanGate _syncPlanGate;
  final _authStatusController = StreamController<AuthStatus>.broadcast();

  /// A sign-in awaiting confirmation; in memory only, nothing written yet.
  PendingSignIn? _pendingSignIn;

  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
    required TokenManager tokenManager,
    required PreferenceManager preferenceManager,
    required ConfigRemoteDataSource configRemoteDataSource,
    required GroupRemoteDataSource groupRemoteDataSource,
    required WalletRemoteDataSource walletRemoteDataSource,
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
        _groupRemoteDataSource = groupRemoteDataSource,
        _walletRemoteDataSource = walletRemoteDataSource,
        _configSyncHandler = configSyncHandler,
        _groupSyncHandler = groupSyncHandler,
        _walletSyncHandler = walletSyncHandler,
        _database = database,
        _syncPlanGate = syncPlanGate;

  @override
  Stream<AuthStatus> get authStatus async* {
    yield await _resolveStatus();
    yield* _authStatusController.stream;
  }

  /// 1 row + token: signed in; no token or 2+ rows: signed out; no row: guest.
  Future<AuthStatus> _resolveStatus() async {
    final rows = await _localDataSource.getUsers();
    final hasToken = await _tokenManager.hasToken;

    if (rows.isEmpty) {
      // A token nobody owns opens nothing; drop it and keep the data.
      if (hasToken) await _tokenManager.clearToken();
      return AuthStatus.unauthenticated;
    }

    if (rows.length > 1 || !hasToken) {
      if (hasToken) await _tokenManager.clearToken();
      return AuthStatus.signedOut;
    }

    final ownerId = rows.single.id;
    if (await _preferenceManager.getUserId() != ownerId) {
      await _preferenceManager.saveUserId(ownerId);
    }
    return AuthStatus.authenticated;
  }

  @override
  Future<void> validateAuthConsistency() async {
    final status = await _resolveStatus();
    if (status != AuthStatus.authenticated) {
      _authStatusController.add(status);
    }
  }

  @override
  Future<void> expireSession() async {
    await _tokenManager.clearToken();
    _authStatusController.add(await _resolveStatus());
  }

  /// Explicit logout or account deletion: the user chose to leave, so wipe.
  Future<void> _performLogout() async {
    _pendingSignIn = null;
    await _tokenManager.clearToken();
    await _preferenceManager.clearAll();
    await _localDataSource.deleteUser();
    await _localDataSource.clearDatabase();
    // Onboarding is now managed via ConfigRepository
    _authStatusController.add(AuthStatus.unauthenticated);
  }

  /// Reads first; asks before replacing another account's unsynced changes.
  Future<SignInResult> _beginSignIn(
    AuthResponseDto authResponse, {
    bool shouldClearCache = false,
  }) async {
    _pendingSignIn = null;
    final newUser = User.fromJson(authResponse.user);
    final token = authResponse.accessToken;

    final data = await _pullLoginData(token);

    final rows = await _localDataSource.getUsers();
    final bool clear;
    var ask = false;
    String? previousEmail;
    if (rows.isEmpty) {
      // Data entered without an account.
      clear = shouldClearCache;
    } else if (rows.length == 1 && rows.single.id == newUser.id) {
      clear = false;
    } else {
      clear = true;
      ask = await _localDataSource.hasUnsyncedChanges();
      previousEmail = rows.length == 1 ? rows.single.email : null;
    }

    final pending = PendingSignIn(
      token: token,
      user: newUser,
      data: data,
      clear: clear,
      keepsLocalData: !clear && rows.isNotEmpty,
    );

    if (ask) {
      _pendingSignIn = pending;
      return SignInResult.needsConfirmation(
        user: UserMapper.toDomain(newUser),
        previousEmail: previousEmail,
      );
    }
    return SignInResult.done(await _commitSignIn(pending));
  }

  /// Writes the sign-in, token last so a crash leaves the data intact.
  Future<UserEntity> _commitSignIn(PendingSignIn pending) async {
    final data = pending.data;
    final options = SignInRequest.options(pending.token);

    // Delete stale server defaults first; nothing local has changed yet.
    for (final bad in data.staleConfigs) {
      await _configRemoteDataSource.deleteConfig(bad.key, options: options);
      logger.i('Deleted invalid remote config with key=${bad.key}');
    }

    await _database.transaction(() async {
      if (pending.clear) await _localDataSource.clearDatabase();

      // Same account: keep its data; a pull would overwrite unsynced edits.
      if (!pending.keepsLocalData) {
        if (data.groups.isNotEmpty) {
          await _groupSyncHandler.upsertAllLocal(data.groups);
        }
        if (data.wallets.isNotEmpty) {
          await _walletSyncHandler.upsertAllLocal(data.wallets);
        }
        if (data.configs.isNotEmpty) {
          await _configSyncHandler.upsertAllLocal(data.configs);
        }
      }

      await _localDataSource.saveUser(pending.user);
    });

    await _preferenceManager.saveUserId(pending.user.id);
    await _tokenManager.persistToken(pending.token);

    if (data.syncRefused) {
      _syncPlanGate.refuse();
      logger.i(
        'The plan does not include sync, so the server refused the group '
        'and wallet reads. Login continues with configs only.',
      );
    }

    logger.i('Signed in with ${data.configs.length} configurations, '
        '${data.groups.length} groups and ${data.wallets.length} wallets');

    _authStatusController.add(AuthStatus.authenticated);
    return UserMapper.toDomain(pending.user);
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

  /// Reads configs, groups and wallets with the new token; writes nothing.
  Future<LoginData> _pullLoginData(String token) async {
    final options = SignInRequest.options(token);
    try {
      final remoteConfigs = await _pullForLogin(
        () => _configRemoteDataSource.getAllConfigs(options: options),
      );
      final remoteGroups = await _pullForLogin(
        () => _groupRemoteDataSource.getAllGroups(options: options),
      );
      final remoteWallets = await _pullForLogin(
        () => _walletRemoteDataSource.getAllWallets(options: options),
      );

      // The server refuses the group and wallet reads when the plan excludes
      // sync. That is the ordinary state of a free account, not a broken
      // login: it has nothing on the server to pull down. Whatever did come
      // back is still merged — the configs carry the onboarding state, and
      // throwing them away would send the user back through setup.
      final syncRefused = remoteGroups == null || remoteWallets == null;

      final partition = partitionLoginConfigs(
        configs: remoteConfigs ?? const [],
        groupClientIds:
            (remoteGroups ?? const []).map((g) => g.clientId).toSet(),
        walletClientIds:
            (remoteWallets ?? const []).map((w) => w.clientId).toSet(),
      );

      return LoginData(
        configs: partition.keep,
        staleConfigs: partition.stale,
        groups: remoteGroups ?? const [],
        wallets: remoteWallets ?? const [],
        syncRefused: syncRefused,
      );
    } catch (e, stackTrace) {
      logger.e('Failed to fetch account data during sign-in: $e',
          error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  @override
  Future<Either<Failure, SignInResult>> loginWithEmailPassword({
    required String email,
    required String password,
  }) async {
    return RepositoryErrorHandler.handleApiCall<SignInResult>(() async {
      final authResponse = await _remoteDataSource.loginWithEmailPassword(
        email: email,
        password: password,
      );
      return _beginSignIn(authResponse, shouldClearCache: true);
    });
  }

  @override
  Future<Either<Failure, SignInResult>> loginAppleAndGoogle({
    required String idToken,
    required SocialAuthType type,
  }) async {
    return RepositoryErrorHandler.handleApiCall<SignInResult>(() async {
      final authResponse = await _remoteDataSource.loginAppleAndGoogle(
        idToken: idToken,
        type: type,
      );
      return _beginSignIn(authResponse, shouldClearCache: true);
    });
  }

  @override
  Future<Either<Failure, SignInResult>> createUser({
    required String firstName,
    String? lastName,
    required String email,
    String? username,
    String? phone,
    required String password,
  }) async {
    return RepositoryErrorHandler.handleApiCall<SignInResult>(() async {
      final authResponse = await _remoteDataSource.createUser(
        firstName: firstName,
        lastName: lastName,
        username: username,
        phone: phone,
        password: password,
        email: email,
      );
      return _beginSignIn(authResponse);
    });
  }

  @override
  Future<Either<Failure, SignInResult>> loginWithPhonePassword({
    required String phone,
    required String password,
  }) async {
    return RepositoryErrorHandler.handleApiCall<SignInResult>(() async {
      final authResponse = await _remoteDataSource.loginWithPhonePassword(
        phone: phone,
        password: password,
      );
      return _beginSignIn(authResponse, shouldClearCache: true);
    });
  }

  @override
  Future<Either<Failure, UserEntity>> confirmPendingSignIn() async {
    return RepositoryErrorHandler.handleApiCall<UserEntity>(() async {
      final pending = _pendingSignIn;
      if (pending == null) {
        throw NotFoundException('No sign-in is waiting for confirmation');
      }
      _pendingSignIn = null;
      return _commitSignIn(pending);
    });
  }

  @override
  Future<void> cancelPendingSignIn() async {
    _pendingSignIn = null;
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    return RepositoryErrorHandler.handleApiCall<Unit>(() async {
      await _performLogout();
      return unit;
    });
  }

  @override
  Future<Either<Failure, bool>> hasUnsyncedChanges() async {
    return RepositoryErrorHandler.handleApiCall<bool>(
      _localDataSource.hasUnsyncedChanges,
    );
  }

  void dispose() {
    _authStatusController.close();
  }

  @override
  Future<Either<Failure, UserEntity>> getLoggedInUser() async {
    return RepositoryErrorHandler.handleApiCall<UserEntity>(() async {
      final rows = await _localDataSource.getUsers();
      if (rows.length != 1) {
        throw NotFoundException('User not found');
      }
      return UserMapper.toDomain(rows.single);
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

/// What a sign-in read from the server, before anything is written.
class LoginData {
  const LoginData({
    required this.configs,
    required this.staleConfigs,
    required this.groups,
    required this.wallets,
    required this.syncRefused,
  });

  final List<Config> configs;
  final List<Config> staleConfigs;
  final List<Group> groups;
  final List<Wallet> wallets;

  /// The plan excludes sync, so the server refused the group/wallet reads.
  final bool syncRefused;
}

/// A sign-in that has read everything it needs but written nothing.
class PendingSignIn {
  const PendingSignIn({
    required this.token,
    required this.user,
    required this.data,
    required this.clear,
    required this.keepsLocalData,
  });

  final String token;
  final User user;
  final LoginData data;

  /// Another account's data (or data entered without one) is replaced.
  final bool clear;

  /// The same account is signing back in, so its data stays as it is.
  final bool keepsLocalData;
}
