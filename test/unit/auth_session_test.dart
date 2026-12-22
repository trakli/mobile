import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:drift_sync_core/drift_sync_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trakli/core/constants/config_constants.dart';
import 'package:trakli/core/network/interceptors/sync_plan_interceptor.dart';
import 'package:trakli/core/network/interceptors/token_interceptor.dart';
import 'package:trakli/core/network/sign_in_request.dart';
import 'package:trakli/core/services/auth_service.dart';
import 'package:trakli/core/sync/sync_plan_gate.dart';
import 'package:trakli/data/database/app_database.dart';
import 'package:trakli/data/datasources/auth/auth_local_data_source.dart';
import 'package:trakli/data/datasources/auth/auth_remote_data_source.dart';
import 'package:trakli/data/datasources/auth/dto/auth_response_dto.dart';
import 'package:trakli/data/datasources/auth/preference_manager.dart';
import 'package:trakli/data/datasources/auth/token_manager.dart';
import 'package:trakli/data/datasources/configuration/configuration_remote_datasource.dart';
import 'package:trakli/data/datasources/group/group_remote_datasource.dart';
import 'package:trakli/data/datasources/holding/holding_local_datasource.dart';
import 'package:trakli/data/datasources/holding/holding_remote_datasource.dart';
import 'package:trakli/data/datasources/wallet/wallet_remote_datasource.dart';
import 'package:trakli/data/repositories/auth_repository_imp.dart';
import 'package:trakli/data/repositories/holding_repository_impl.dart';
import 'package:trakli/data/sync/config_sync_handler.dart';
import 'package:trakli/data/sync/group_sync_handler.dart';
import 'package:trakli/data/sync/wallet_sync_handler.dart';
import 'package:trakli/domain/entities/auth_status.dart';
import 'package:trakli/domain/entities/config_entity.dart';
import 'package:trakli/domain/entities/holding_entity.dart';
import 'package:trakli/domain/entities/sign_in_result.dart';
import 'package:trakli/domain/repositories/auth_repository.dart';

class _MockAuthRemote extends Mock implements AuthRemoteDataSource {}

class _MockConfigRemote extends Mock implements ConfigRemoteDataSource {}

class _MockGroupRemote extends Mock implements GroupRemoteDataSource {}

class _MockWalletRemote extends Mock implements WalletRemoteDataSource {}

class _MockConfigHandler extends Mock implements ConfigSyncHandler {}

class _MockGroupHandler extends Mock implements GroupSyncHandler {}

class _MockWalletHandler extends Mock implements WalletSyncHandler {}

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockAuthService extends Mock implements AuthService {}

class _MockHoldingRemote extends Mock implements HoldingRemoteDataSource {}

class _MockHoldingLocal extends Mock implements HoldingLocalDataSource {}

class _FakeHoldingDraft extends Fake implements HoldingDraft {}

/// Handlers whose outcome the tests do not await.
class _QuietErrorHandler extends ErrorInterceptorHandler {
  _QuietErrorHandler() {
    future.ignore();
  }
}

class _QuietRequestHandler extends RequestInterceptorHandler {
  _QuietRequestHandler() {
    future.ignore();
  }
}

class _FakeTokens implements TokenManager {
  String? value;

  @override
  Future<String?> get token async => value;

  @override
  Future<bool> get hasToken async => value != null;

  @override
  Future<void> persistToken(String token) async => value = token;

  @override
  Future<void> persistRefreshToken(String token) async {}

  @override
  Future<void> clearToken() async => value = null;
}

class _FakePrefs extends Mock implements PreferenceManager {
  int? userId;

  @override
  Future<int?> getUserId() async => userId;

  @override
  Future<void> saveUserId(int id) async => userId = id;

  @override
  Future<void> clearAll() async => userId = null;
}

User _user(int id) =>
    User(id: id, email: 'user$id@trakli.app', firstName: 'U$id');

Config _config(String key, Object? value) => Config(
      clientId: 'client-$key',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      key: key,
      type: ConfigType.string,
      value: value,
    );

Group _group(String clientId) => Group(
      clientId: clientId,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      name: clientId,
    );

PendingLocalChange _change(
  String entityId, {
  String? error,
  DateTime? concludedMoment,
  bool dismissed = false,
  DateTime? quarantinedAt,
}) {
  return PendingLocalChange(
    entityType: 'category',
    entityId: entityId,
    entityRev: '1',
    deleted: false,
    data: const {'k': 'v'},
    createMoment: DateTime(2026, 1, 1),
    concluded: error != null,
    concludedMoment: concludedMoment,
    error: error,
    dismissed: dismissed,
    attemptCount: error != null ? 1 : 0,
    quarantinedAt: quarantinedAt,
  );
}

DioException _dioError(RequestOptions options, int status, {Object? data}) {
  return DioException(
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: status, data: data),
  );
}

RequestOptions _signInRequest(String path) =>
    SignInRequest.options('new-token').compose(BaseOptions(), path);

RequestOptions _sessionRequest(String path) =>
    Options(headers: {'Authorization': 'Bearer old'})
        .compose(BaseOptions(), path);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  setUpAll(() {
    registerFallbackValue(Options());
    registerFallbackValue(<Group>[]);
    registerFallbackValue(<Wallet>[]);
    registerFallbackValue(<Config>[]);
    registerFallbackValue(_FakeHoldingDraft());
  });

  late AppDatabase db;
  late AuthLocalDataSource local;
  late _FakeTokens tokens;
  late _FakePrefs prefs;
  late _MockAuthRemote remote;
  late _MockConfigRemote configRemote;
  late _MockGroupRemote groupRemote;
  late _MockWalletRemote walletRemote;
  late _MockConfigHandler configHandler;
  late _MockGroupHandler groupHandler;
  late _MockWalletHandler walletHandler;
  late SyncPlanGate gate;
  late AuthRepositoryImpl repo;

  void stubLogin(int id) {
    when(() => remote.loginWithEmailPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        )).thenAnswer((_) async => AuthResponseDto(
          accessToken: 'token-$id',
          user: {'id': id, 'email': 'user$id@trakli.app', 'first_name': 'U$id'},
        ));
  }

  Future<SignInResult> signIn(int id) async {
    stubLogin(id);
    final result = await repo.loginWithEmailPassword(email: 'e', password: 'p');
    return result.getOrElse((f) => throw StateError('sign-in failed: $f'));
  }

  Future<List<int>> userIds() async =>
      (await db.users.select().get()).map((u) => u.id).toList();

  Future<int> changeCount() async =>
      (await db.select(db.localChanges).get()).length;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    local = AuthLocalDataSourceImpl(db);
    tokens = _FakeTokens();
    prefs = _FakePrefs();
    remote = _MockAuthRemote();
    configRemote = _MockConfigRemote();
    groupRemote = _MockGroupRemote();
    walletRemote = _MockWalletRemote();
    configHandler = _MockConfigHandler();
    groupHandler = _MockGroupHandler();
    walletHandler = _MockWalletHandler();
    gate = SyncPlanGate();

    when(() => configRemote.getAllConfigs(options: any(named: 'options')))
        .thenAnswer((_) async => []);
    when(() => groupRemote.getAllGroups(options: any(named: 'options')))
        .thenAnswer((_) async => []);
    when(() => walletRemote.getAllWallets(options: any(named: 'options')))
        .thenAnswer((_) async => []);
    when(() => configRemote.deleteConfig(any(), options: any(named: 'options')))
        .thenAnswer((_) async {});
    when(() => configHandler.upsertAllLocal(any())).thenAnswer((_) async {});
    when(() => groupHandler.upsertAllLocal(any())).thenAnswer((_) async {});
    when(() => walletHandler.upsertAllLocal(any())).thenAnswer((_) async {});

    repo = AuthRepositoryImpl(
      remoteDataSource: remote,
      localDataSource: local,
      tokenManager: tokens,
      preferenceManager: prefs,
      configRemoteDataSource: configRemote,
      groupRemoteDataSource: groupRemote,
      walletRemoteDataSource: walletRemote,
      configSyncHandler: configHandler,
      groupSyncHandler: groupHandler,
      walletSyncHandler: walletHandler,
      database: db,
      syncPlanGate: gate,
    );
  });

  tearDown(() async {
    repo.dispose();
    await db.close();
  });

  /// A signed-in account 1 with one change the server has not received.
  Future<void> seedSignedInWithChange() async {
    await local.saveUser(_user(1));
    prefs.userId = 1;
    tokens.value = 'token-1';
    await db.insertLocalChange(_change('c1'));
  }

  group('a revoked session', () {
    test('ends the session but keeps the data, and emits signedOut', () async {
      await seedSignedInWithChange();
      final events = <AuthStatus>[];
      final sub = repo.authStatus.listen(events.add);
      await pumpEventQueue();

      await repo.expireSession();
      await pumpEventQueue();
      await sub.cancel();

      expect(events, [AuthStatus.authenticated, AuthStatus.signedOut]);
      expect(tokens.value, isNull);
      expect(prefs.userId, 1);
      expect(await userIds(), [1]);
      expect(await changeCount(), 1);
    });

    test('signing in as the SAME account keeps data and the outbox', () async {
      await seedSignedInWithChange();
      await repo.expireSession();

      final result = await signIn(1);

      expect(result, isA<SignInDone>());
      expect(await changeCount(), 1);
      expect(await userIds(), [1]);
      expect(tokens.value, 'token-1');
      verifyNever(() => groupHandler.upsertAllLocal(any()));
      verifyNever(() => configHandler.upsertAllLocal(any()));
    });

    test('at startup a user row without a token is signedOut, data kept',
        () async {
      await local.saveUser(_user(1));
      prefs.userId = 1;
      await db.insertLocalChange(_change('c1'));

      expect(await repo.authStatus.first, AuthStatus.signedOut);
      expect(await userIds(), [1]);
      expect(await changeCount(), 1);
    });

    test('a token nobody owns is dropped and the phone stays a guest',
        () async {
      tokens.value = 'orphan';
      await db.insertLocalChange(_change('guest'));

      expect(await repo.authStatus.first, AuthStatus.unauthenticated);
      expect(tokens.value, isNull);
      expect(await changeCount(), 1);
    });

    test('the user row wins over a stale cached userId', () async {
      await local.saveUser(_user(1));
      prefs.userId = 7;
      tokens.value = 'token-1';

      expect(await repo.authStatus.first, AuthStatus.authenticated);
      expect(prefs.userId, 1);
    });
  });

  group('signing in as a DIFFERENT account with unsynced changes', () {
    setUp(() async {
      await seedSignedInWithChange();
      await repo.expireSession();
    });

    test('asks first and writes nothing, not even the token', () async {
      final result = await signIn(2);

      expect(
        result,
        isA<SignInNeedsConfirmation>()
            .having((r) => r.previousEmail, 'previousEmail', 'user1@trakli.app')
            .having((r) => r.user.id, 'user', 2),
      );
      expect(tokens.value, isNull);
      expect(prefs.userId, 1);
      expect(await userIds(), [1]);
      expect(await changeCount(), 1);
    });

    test('Cancel changes nothing', () async {
      await signIn(2);
      await repo.cancelPendingSignIn();

      expect((await repo.confirmPendingSignIn()).isLeft(), isTrue);
      expect(tokens.value, isNull);
      expect(await userIds(), [1]);
      expect(await changeCount(), 1);
    });

    test('Confirm replaces the data and saves the token last', () async {
      await signIn(2);
      final confirmed = await repo.confirmPendingSignIn();

      expect(confirmed.getOrElse((_) => throw StateError('')).id, 2);
      expect(await userIds(), [2]);
      expect(await changeCount(), 0);
      expect(prefs.userId, 2);
      expect(tokens.value, 'token-2');
    });
  });

  group('signing in as a different account without unsynced changes', () {
    test('clears without asking', () async {
      await local.saveUser(_user(1));
      prefs.userId = 1;

      expect(await signIn(2), isA<SignInDone>());
      expect(await userIds(), [2]);
    });

    test(
        'after a crash between the transaction and saving userId, the old '
        'account is treated as different and cleared without asking', () async {
      // The transaction committed account 2; preferences still name 1.
      await local.saveUser(_user(2));
      prefs.userId = 1;

      expect(await repo.authStatus.first, AuthStatus.signedOut);

      expect(await signIn(1), isA<SignInDone>());
      expect(await userIds(), [1]);
      expect(prefs.userId, 1);
    });
  });

  group('more than one user row', () {
    setUp(() async {
      await local.saveUser(_user(1));
      await local.saveUser(_user(2));
      tokens.value = 'token-1';
    });

    test('is treated as signed out', () async {
      expect(await repo.authStatus.first, AuthStatus.signedOut);
      expect(tokens.value, isNull);
    });

    test('asks with no previous email when changes are unsynced', () async {
      await db.insertLocalChange(_change('c1'));

      expect(
        await signIn(1),
        isA<SignInNeedsConfirmation>()
            .having((r) => r.previousEmail, 'previousEmail', isNull),
      );
    });

    test('clears without asking when nothing is unsynced', () async {
      expect(await signIn(1), isA<SignInDone>());
      expect(await userIds(), [1]);
    });
  });

  group('a phone with no user row (guest data)', () {
    setUp(() async {
      await db.insertLocalChange(_change('guest'));
    });

    test('a sign-in never asks, and wipes as before', () async {
      expect(await signIn(1), isA<SignInDone>());
      expect(await changeCount(), 0);
    });

    test('registration keeps the data', () async {
      when(() => remote.createUser(
            firstName: any(named: 'firstName'),
            lastName: any(named: 'lastName'),
            username: any(named: 'username'),
            phone: any(named: 'phone'),
            password: any(named: 'password'),
            email: any(named: 'email'),
          )).thenAnswer((_) async => const AuthResponseDto(
            accessToken: 'token-1',
            user: {'id': 1, 'email': 'user1@trakli.app', 'first_name': 'U1'},
          ));

      final result = await repo.createUser(
        firstName: 'U1',
        email: 'user1@trakli.app',
        password: 'p',
      );

      expect(result.getOrElse((_) => throw StateError('')), isA<SignInDone>());
      expect(await changeCount(), 1);
      expect(await userIds(), [1]);
    });
  });

  group('a failed sign-in', () {
    test('when a read throws, nothing local changes and no token is saved',
        () async {
      await seedSignedInWithChange();
      await repo.expireSession();
      when(() => configRemote.getAllConfigs(options: any(named: 'options')))
          .thenThrow(DioException(requestOptions: RequestOptions()));

      stubLogin(2);
      final result =
          await repo.loginWithEmailPassword(email: 'e', password: 'p');

      expect(result.isLeft(), isTrue);
      expect(tokens.value, isNull);
      expect(prefs.userId, 1);
      expect(await userIds(), [1]);
      expect(await changeCount(), 1);
      expect(gate.refused.value, isFalse);
      verifyNever(() =>
          configRemote.deleteConfig(any(), options: any(named: 'options')));
    });

    test('the reads carry the new token and the sign-in flag', () async {
      await signIn(1);

      final options = verify(() =>
              groupRemote.getAllGroups(options: captureAny(named: 'options')))
          .captured
          .single as Options;
      final request = options.compose(BaseOptions(), 'groups');
      expect(request.headers['Authorization'], 'Bearer token-1');
      expect(SignInRequest.isSignIn(request), isTrue);
    });
  });

  group('server and global state wait for the commit', () {
    setUp(() async {
      await seedSignedInWithChange();
      await repo.expireSession();
      // A default pointing at a group the server does not have is stale.
      when(() => configRemote.getAllConfigs(options: any(named: 'options')))
          .thenAnswer((_) async =>
              [_config(ConfigConstants.defaultGroup, 'missing-group')]);
      when(() => groupRemote.getAllGroups(options: any(named: 'options')))
          .thenAnswer((_) async => [_group('real-group')]);
      // The plan excludes sync: the wallet read is refused.
      when(() => walletRemote.getAllWallets(options: any(named: 'options')))
          .thenThrow(_dioError(RequestOptions(), 402, data: {
        'errors': {'feature': SyncPlanGate.feature},
      }));
    });

    test('Cancel deletes no server config and leaves the sync gate', () async {
      expect(await signIn(2), isA<SignInNeedsConfirmation>());
      await repo.cancelPendingSignIn();

      verifyNever(() =>
          configRemote.deleteConfig(any(), options: any(named: 'options')));
      expect(gate.refused.value, isFalse);
    });

    test('Confirm deletes the stale config, then flips the gate', () async {
      await signIn(2);
      await repo.confirmPendingSignIn();

      verify(() => configRemote.deleteConfig(ConfigConstants.defaultGroup,
          options: any(named: 'options'))).called(1);
      expect(gate.refused.value, isTrue);
    });
  });

  group('unsynced changes query', () {
    test('counts backoff and quarantined rows, skips dismissed ones', () async {
      await db.insertLocalChange(_change('dismissed', dismissed: true));
      expect(await db.hasUnsyncedChanges(), isFalse);

      await db.insertLocalChange(_change('backoff',
          error: 'HTTP 500', concludedMoment: DateTime.now()));
      expect(await db.getPendingLocalChanges(), isEmpty);
      expect(await db.hasUnsyncedChanges(), isTrue);

      await db.cancelAllLocalChanges();
      await db.insertLocalChange(_change('quarantined',
          error: 'HTTP 422', quarantinedAt: DateTime.now()));
      expect(await db.getPendingLocalChanges(), isEmpty);
      expect((await repo.hasUnsyncedChanges()).getOrElse((_) => false), isTrue);
    });
  });

  group('clearDatabase', () {
    test('nests inside a transaction and empties deferredRemoteItems',
        () async {
      await local.saveUser(_user(1));
      await db.parkRemoteItem(const ParkedRemoteItem(
        entityType: 'category',
        clientId: 'parked',
        data: {'k': 'v'},
      ));

      await db.transaction(() async {
        await db.clearDatabase();
        await local.saveUser(_user(2));
      });

      expect(await userIds(), [2]);
      expect(await db.select(db.deferredRemoteItems).get(), isEmpty);
    });
  });

  group('AuthService.handleUnauthorized', () {
    test('three simultaneous 401s end the session once', () async {
      final repository = _MockAuthRepository();
      final gateOpen = Completer<void>();
      when(repository.expireSession).thenAnswer((_) => gateOpen.future);
      final service = AuthService.withRepository(tokens, repository);

      final calls = [
        service.handleUnauthorized(),
        service.handleUnauthorized(),
        service.handleUnauthorized(),
      ];
      gateOpen.complete();
      await Future.wait(calls);

      verify(repository.expireSession).called(1);
    });
  });

  group('interceptors', () {
    late _MockAuthService authService;

    setUp(() {
      authService = _MockAuthService();
      when(authService.handleUnauthorized).thenAnswer((_) async {});
    });

    Future<void> runTokenOnError(RequestOptions request) async {
      final handler = _QuietErrorHandler();
      await TokenInterceptor(tokens, authService)
          .onError(_dioError(request, 401), handler);
    }

    test('a 401 on a sign-in request does not end the session', () async {
      await runTokenOnError(_signInRequest('configurations'));
      verifyNever(authService.handleUnauthorized);
    });

    test('a 401 on a session request ends the session', () async {
      await runTokenOnError(_sessionRequest('transactions'));
      verify(authService.handleUnauthorized).called(1);
    });

    test('the saved token never overwrites a sign-in token', () async {
      tokens.value = 'saved';
      final request = _signInRequest('groups');
      final handler = _QuietRequestHandler();
      await TokenInterceptor(tokens, authService).onRequest(request, handler);

      expect(request.headers['Authorization'], 'Bearer new-token');
    });

    test('a 402 refusal on a sign-in request leaves the sync gate', () {
      final refusal = {
        'errors': {'feature': SyncPlanGate.feature},
      };
      final interceptor = SyncPlanInterceptor(gate);

      final signInHandler = _QuietErrorHandler();
      interceptor.onError(
          _dioError(_signInRequest('wallets'), 402, data: refusal),
          signInHandler);
      expect(gate.refused.value, isFalse);

      final sessionHandler = _QuietErrorHandler();
      interceptor.onError(
          _dioError(_sessionRequest('wallets'), 402, data: refusal),
          sessionHandler);
      expect(gate.refused.value, isTrue);
    });
  });

  group('HoldingRepositoryImpl', () {
    test('stamps the owner from the user row, not preferences', () async {
      await local.saveUser(_user(5));
      prefs.userId = 9;
      final holdingRemote = _MockHoldingRemote();
      when(() => holdingRemote.createHolding(any(),
              ownerId: any(named: 'ownerId')))
          .thenThrow(StateError('stop after capturing the owner'));

      await HoldingRepositoryImpl(holdingRemote, _MockHoldingLocal(), local)
          .createHolding(_FakeHoldingDraft());

      final ownerId = verify(() => holdingRemote.createHolding(any(),
          ownerId: captureAny(named: 'ownerId'))).captured.single;
      expect(ownerId, 5);
    });
  });
}
