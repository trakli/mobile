import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trakli/core/error/exceptions.dart';
import 'package:trakli/data/datasources/auth/preference_manager.dart';
import 'package:trakli/data/datasources/billing/billing_remote_datasource.dart';
import 'package:trakli/data/datasources/billing/dto/billing_status_dto.dart';
import 'package:trakli/data/repositories/billing_repository_impl.dart';
import 'package:trakli/domain/entities/billing_defaults.dart';
import 'package:trakli/domain/entities/billing_status_entity.dart';

class _FailingRemote implements BillingRemoteDataSource {
  @override
  Future<BillingStatusDto> getStatus() async => throw ServerException('boom');

  @override
  Future<String> createCheckout({
    required String plan,
    required String region,
  }) async =>
      '';

  @override
  Future<String> createPortal() async => '';
}

void main() {
  late PreferenceManagerImpl prefs;
  late BillingRepositoryImpl repository;

  const paid = BillingStatusEntity(
    paidAccess: true,
    hasBillingAccount: true,
    status: 'active',
    limits: BillingLimitsEntity(wallets: 50, categories: 50),
    aiUsage: AiUsageEntity(used: 0, allowance: 100, remaining: 100),
  );

  String cacheJson(DateTime cachedAt) => jsonEncode({
        'cached_at': cachedAt.toIso8601String(),
        'status': BillingStatusDto.fromEntity(paid).toJson(),
      });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = PreferenceManagerImpl();
    await prefs.initStart();
    repository = BillingRepositoryImpl(_FailingRemote(), prefs);
  });

  test('a fresh cached status is used when the API fails', () async {
    await prefs.saveBillingStatusCache(cacheJson(DateTime.now()));

    final result = await repository.getStatus();

    expect(result.getRight().toNullable()?.paidAccess, isTrue);
  });

  test('a stale cached status falls back to the free defaults', () async {
    await prefs.saveBillingStatusCache(
      cacheJson(DateTime.now().subtract(const Duration(days: 8))),
    );

    final result = await repository.getStatus();

    expect(result.getRight().toNullable(), freeBillingFallback);
  });

  test('a cached status dated in the future is ignored', () async {
    await prefs.saveBillingStatusCache(
      cacheJson(DateTime.now().add(const Duration(days: 1))),
    );

    final result = await repository.getStatus();

    expect(result.getRight().toNullable(), freeBillingFallback);
  });
}
