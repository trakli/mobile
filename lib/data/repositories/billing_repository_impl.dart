import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/error/repository_error_handler.dart';
import 'package:trakli/data/datasources/auth/preference_manager.dart';
import 'package:trakli/data/datasources/billing/billing_remote_datasource.dart';
import 'package:trakli/data/datasources/billing/dto/billing_status_dto.dart';
import 'package:trakli/domain/entities/billing_defaults.dart';
import 'package:trakli/domain/entities/billing_status_entity.dart';
import 'package:trakli/domain/repositories/billing_repository.dart';

@LazySingleton(as: BillingRepository)
class BillingRepositoryImpl implements BillingRepository {
  final BillingRemoteDataSource _remote;
  final PreferenceManager _prefs;

  BillingRepositoryImpl(this._remote, this._prefs);

  static const _cacheMaxAge = Duration(days: 7);

  @override
  Future<Either<Failure, BillingStatusEntity>> getStatus() async {
    final result = await RepositoryErrorHandler.handleApiCall(() async {
      return (await _remote.getStatus()).toEntity();
    });

    if (result.isRight()) {
      final status = result.getOrElse((_) => freeBillingFallback);
      await _writeCachedStatus(status);
      return Right(status);
    }

    final cached = _readCachedStatus();
    return Right(cached ?? freeBillingFallback);
  }

  BillingStatusEntity? _readCachedStatus() {
    final raw = _prefs.getBillingStatusCache();
    if (raw == null || raw.isEmpty) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) return null;
      final cachedAt = DateTime.tryParse('${json['cached_at']}');
      final status = json['status'];
      if (cachedAt == null || status is! Map<String, dynamic>) return null;
      final age = DateTime.now().difference(cachedAt);
      if (age.isNegative || age > _cacheMaxAge) return null;
      return BillingStatusDto.fromJson(status).toEntity();
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeCachedStatus(BillingStatusEntity status) {
    final json = BillingStatusDto.fromEntity(status).toJson();
    return _prefs.saveBillingStatusCache(jsonEncode({
      'cached_at': DateTime.now().toIso8601String(),
      'status': json,
    }));
  }

  @override
  Future<Either<Failure, String>> createCheckout({
    required String plan,
    required String region,
  }) {
    return RepositoryErrorHandler.handleApiCall(
      () => _remote.createCheckout(plan: plan, region: region),
    );
  }

  @override
  Future<Either<Failure, String>> createPortal() {
    return RepositoryErrorHandler.handleApiCall(() => _remote.createPortal());
  }
}
