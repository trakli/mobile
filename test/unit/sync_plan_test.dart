import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:drift_sync_core/drift_sync_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trakli/core/error/crash_reporting/crash_reporting_service.dart';
import 'package:trakli/core/network/interceptors/sync_plan_interceptor.dart';
import 'package:trakli/core/services/auth_service.dart';
import 'package:trakli/core/services/request_authorization_service.dart';
import 'package:trakli/core/sync/sync_crash_reporter_impl.dart';
import 'package:trakli/core/sync/sync_database.dart';
import 'package:trakli/core/sync/sync_plan_gate.dart';
import 'package:trakli/data/database/app_database.dart';

final _refused =
    File('test/fixtures/sync_refused_response.json').readAsStringSync();

class _Server implements HttpClientAdapter {
  int requests = 0;
  bool paid = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests++;
    return paid
        ? ResponseBody.fromString(
            jsonEncode({
              'success': true,
              'data': {'id': 1},
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          )
        : ResponseBody.fromString(
            _refused,
            402,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
  }

  @override
  void close({bool force = false}) {}
}

class _WalletHandler implements SyncTypeHandler<Object, String, int> {
  _WalletHandler(this.dio);

  final Dio dio;

  @override
  String get entityType => 'wallet';

  @override
  bool get skipDownSync => true;

  @override
  Future<List<Object>> getAllRemote({
    DateTime? syncedSince,
    bool? noClientId,
  }) async =>
      const [];

  @override
  Future<Object> unmarshal(Map<String, dynamic> data) async => data;

  @override
  Future<bool> shouldPersistRemote(Object entity) async => true;

  @override
  Future<Object> putRemote(Object entity) async {
    await dio.post('wallets', data: entity);
    return entity;
  }

  @override
  Future<PersistOutcome<Object>> persistOne(
    Object entity,
    SyncCommitTx tx,
  ) async =>
      PersistOutcome.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _MockAuth extends Mock implements AuthService {}

class _MockCrashReporting extends Mock implements CrashReportingService {}

PendingLocalChange _wallet(String id) => PendingLocalChange(
      entityType: 'wallet',
      entityId: id,
      entityRev: '1',
      deleted: false,
      data: {'client_id': id, 'name': 'Cash'},
      createMoment: DateTime(2026, 12, 1),
      concluded: false,
      dismissed: false,
      attemptCount: 0,
    );

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late SyncPlanGate gate;
  late _Server server;
  late SynchAppDatabase sync;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    gate = SyncPlanGate();
    server = _Server();
    final dio = Dio(BaseOptions(baseUrl: 'https://api.example.invalid/'))
      ..httpClientAdapter = server
      ..interceptors.add(SyncPlanInterceptor(gate));
    final auth = _MockAuth();
    when(auth.isAuthenticated).thenAnswer((_) async => true);
    sync = SynchAppDatabase(
      appDatabase: db,
      typeHandlers: {_WalletHandler(dio)},
      dependencyManager: DefaultSyncDependencyManager(),
      requestAuthorizationService: RequestAuthorizationServiceImpl(auth, gate),
      logger: const NoopSyncLogger(),
      plan: gate,
    );
  });

  tearDown(() async {
    await db.close();
  });

  Future<List<LocalChange>> queued() => db.select(db.localChanges).get();

  test('a plan refusal keeps changes on the phone and stops syncing', () async {
    await db.insertLocalChange(_wallet('w1'));
    await db.insertLocalChange(_wallet('w2'));

    await sync.sync();

    expect(gate.refused.value, isTrue);
    expect(server.requests, 1);
    final waiting = await queued();
    expect(waiting.map((c) => c.entityId), ['w1', 'w2']);
    expect(waiting.every((c) => c.quarantinedAt == null), isTrue);

    await sync.sync();

    expect(server.requests, 1);
  });

  test('waiting changes upload once the account pays', () async {
    await db.insertLocalChange(_wallet('w1'));
    await db.insertLocalChange(_wallet('w2'));
    await sync.sync();

    server.paid = true;
    gate.allow();
    await sync.sync();

    expect(server.requests, 2);
    final pending = await db.getPendingLocalChanges();
    expect(pending, isEmpty);
    final refusedOnce = (await queued()).where((c) => c.error != null);
    expect(refusedOnce.map((c) => c.entityId), ['w1']);
    expect(refusedOnce.single.quarantinedAt, isNull);
  });

  test('the catalogue stops requests without claiming a refusal', () async {
    await db.insertLocalChange(_wallet('w1'));
    await db.insertLocalChange(_wallet('w2'));

    gate.excludeByPlan(excluded: true);
    await sync.sync();

    // Nothing was sent, so there is nothing for the server to refuse. The
    // unprompted upgrade sheet keys off `refused`, which must stay false.
    expect(server.requests, 0);
    expect(gate.refused.value, isFalse);
    expect(gate.blocked, isTrue);

    final waiting = await queued();
    expect(waiting.map((c) => c.entityId), ['w1', 'w2']);
    expect(waiting.every((c) => c.quarantinedAt == null), isTrue);
    expect(waiting.every((c) => c.error == null), isTrue);
  });

  test('paying clears a catalogue exclusion as well as a refusal', () async {
    await db.insertLocalChange(_wallet('w1'));
    gate.excludeByPlan(excluded: true);
    await sync.sync();
    expect(server.requests, 0);

    server.paid = true;
    gate.allow();
    await sync.sync();

    expect(server.requests, 1);
    expect(gate.blocked, isFalse);
    expect(await db.getPendingLocalChanges(), isEmpty);
  });

  test('the catalogue lifting its exclusion reopens the gate', () async {
    gate.excludeByPlan(excluded: true);
    expect(gate.blocked, isTrue);

    gate.excludeByPlan(excluded: false);

    expect(gate.blocked, isFalse);
    expect(gate.excludedByPlan.value, isFalse);
  });

  test('a server refusal still closes the gate on its own', () async {
    await db.insertLocalChange(_wallet('w1'));

    await sync.sync();

    expect(gate.refused.value, isTrue);
    expect(gate.excludedByPlan.value, isFalse);
    expect(gate.blocked, isTrue);
  });

  test('a plan refusal is not reported as a crash', () async {
    final crashes = _MockCrashReporting();
    final options = RequestOptions(path: 'wallets');
    final refusal = DioException.badResponse(
      statusCode: 402,
      requestOptions: options,
      response: Response(
        requestOptions: options,
        statusCode: 402,
        data: jsonDecode(_refused),
      ),
    );

    SyncCrashReporterImpl(crashes).recordError(refusal, StackTrace.empty);

    verifyNever(
      () => crashes.recordError(
        any(),
        stackTrace: any(named: 'stackTrace'),
        reason: any(named: 'reason'),
        information: any(named: 'information'),
      ),
    );
    expect(
        SynchAppDatabase.classifySyncFailure(refusal), FailureClass.transient);
  });
}
