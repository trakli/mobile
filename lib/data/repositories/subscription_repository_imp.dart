import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/error/repository_error_handler.dart';
import 'package:trakli/core/network/interceptors/locale_interceptor.dart';
import 'package:trakli/data/datasources/auth/preference_manager.dart';
import 'package:trakli/data/datasources/subscription/dto/subscription_dto.dart';
import 'package:trakli/data/datasources/subscription/subscription_remote_data_source.dart';
import 'package:trakli/domain/entities/subscription_entity.dart';
import 'package:trakli/domain/repositories/subscription_repository.dart';

@Singleton(as: SubscriptionRepository)
class SubscriptionRepositoryImpl implements SubscriptionRepository {
  final SubscriptionRemoteDataSource _remoteDataSource;
  final PreferenceManager _prefs;

  SubscriptionRepositoryImpl(
    this._remoteDataSource,
    this._prefs,
  );

  @override
  Future<Either<Failure, SubscriptionEntity>> fetchSubscriptionPlans({
    required String region,
  }) async {
    final result = await RepositoryErrorHandler.handleApiCall(() async {
      final response = await _remoteDataSource.fetchSubscriptionPlans(
        region: region,
      );
      return response.toEntity();
    });

    return result.fold(
      (failure) async {
        final cached = _readCachedPlans(_cacheKey(region));
        if (cached != null) {
          return Right(cached);
        }
        return Left(failure);
      },
      (plans) async {
        await _writeCachedPlans(_cacheKey(region), plans);
        return Right(plans);
      },
    );
  }

  String _cacheKey(String region) => '$region:${currentAcceptLanguage()}';

  SubscriptionEntity? _readCachedPlans(String region) {
    final raw = _prefs.getSubscriptionPlansCache(region);
    if (raw == null || raw.isEmpty) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) return null;
      return SubscriptionDto.fromJson(json).toEntity();
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeCachedPlans(String region, SubscriptionEntity plans) {
    final json = SubscriptionDto.fromEntity(plans).toJson();
    return _prefs.saveSubscriptionPlansCache(region, jsonEncode(json));
  }
}
