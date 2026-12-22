import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trakli/core/error/exceptions.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/data/datasources/auth/preference_manager.dart';
import 'package:trakli/data/datasources/subscription/dto/subscription_dto.dart';
import 'package:trakli/data/datasources/subscription/subscription_remote_data_source.dart';
import 'package:trakli/data/repositories/subscription_repository_imp.dart';
import 'package:trakli/domain/entities/subscription_entity.dart';

class _FakeRemote implements SubscriptionRemoteDataSource {
  SubscriptionDto? response;
  Object? error;
  int calls = 0;

  @override
  Future<SubscriptionDto> fetchSubscriptionPlans({
    required String region,
  }) async {
    calls++;
    final error = this.error;
    if (error != null) throw error;
    return response!;
  }
}

SubscriptionDto _dto({String region = 'us', String yearlyPrice = r'$79.99'}) {
  return SubscriptionDto(
    overview: const OverviewDto(title: 'Go Premium', description: 'Everything'),
    region: region,
    currency: 'USD',
    freePlanEnabled: true,
    plans: [
      const PlanDto(
        id: 'monthly',
        name: 'Monthly',
        interval: 'month',
        features: ['Unlimited wallets', 'AI tokens'],
        cta: CtaDto(text: 'Upgrade', buttonText: 'Get started'),
        price: 9.99,
        priceFormatted: r'$9.99',
      ),
      PlanDto(
        id: 'yearly',
        name: 'Yearly',
        interval: 'year',
        features: const ['Unlimited wallets', 'AI tokens'],
        cta: const CtaDto(text: 'Upgrade', buttonText: 'Get started'),
        price: 79.99,
        priceFormatted: yearlyPrice,
      ),
    ],
  );
}

void main() {
  late PreferenceManagerImpl prefs;
  late _FakeRemote remote;
  late SubscriptionRepositoryImpl repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = PreferenceManagerImpl();
    await prefs.initStart();
    remote = _FakeRemote();
    repository = SubscriptionRepositoryImpl(remote, prefs);
  });

  void expectSamePlans(SubscriptionEntity actual, SubscriptionEntity expected) {
    expect(actual, expected);
    expect(actual.overview, expected.overview);
    for (var i = 0; i < expected.plans.length; i++) {
      expect(actual.plans[i].cta, expected.plans[i].cta);
      expect(actual.plans[i].features, expected.plans[i].features);
    }
  }

  group('SubscriptionRepositoryImpl plans cache', () {
    test('a successful fetch is returned and written to the cache', () async {
      remote.response = _dto();

      final result = await repository.fetchSubscriptionPlans(region: 'us');

      final plans = result.getOrElse((_) => fail('expected plans'));
      expectSamePlans(plans, _dto().toEntity());
      expect(prefs.getSubscriptionPlansCache('us:en'), isNotEmpty);
    });

    test('a failed fetch falls back to the last cached plans, intact',
        () async {
      remote.response = _dto();
      await repository.fetchSubscriptionPlans(region: 'us');

      remote.error = NetworkException('offline');
      final result = await repository.fetchSubscriptionPlans(region: 'us');

      expect(remote.calls, 2);
      final plans = result.getOrElse((_) => fail('expected cached plans'));
      expectSamePlans(plans, _dto().toEntity());
    });

    test('a failed fetch with no cache returns the failure, not defaults',
        () async {
      remote.error = NetworkException('offline');

      final result = await repository.fetchSubscriptionPlans(region: 'us');

      expect(result.isLeft(), isTrue);
      expect(result.fold((f) => f, (_) => null), const Failure.networkError());
      expect(prefs.getSubscriptionPlansCache('us:en'), isNull);
    });

    test('corrupt cache JSON is ignored and the failure is returned', () async {
      await prefs.saveSubscriptionPlansCache('us:en', '{not json');
      remote.error = NetworkException('offline');

      final result = await repository.fetchSubscriptionPlans(region: 'us');

      expect(result.isLeft(), isTrue);
    });

    test('cache JSON of the wrong shape is ignored', () async {
      await prefs.saveSubscriptionPlansCache('us:en', '[1, 2, 3]');
      remote.error = NetworkException('offline');
      expect((await repository.fetchSubscriptionPlans(region: 'us')).isLeft(),
          isTrue);

      await prefs.saveSubscriptionPlansCache('us:en', '{"region": "us"}');
      expect((await repository.fetchSubscriptionPlans(region: 'us')).isLeft(),
          isTrue);
    });

    test('the cache is per region', () async {
      remote.response = _dto(region: 'eu');
      await repository.fetchSubscriptionPlans(region: 'eu');

      remote.error = NetworkException('offline');
      final us = await repository.fetchSubscriptionPlans(region: 'us');
      final eu = await repository.fetchSubscriptionPlans(region: 'eu');

      expect(us.isLeft(), isTrue);
      expect(eu.getOrElse((_) => fail('expected eu plans')).region, 'eu');
    });

    test('a newer successful fetch replaces the cached snapshot', () async {
      remote.response = _dto();
      await repository.fetchSubscriptionPlans(region: 'us');

      remote.response = _dto(yearlyPrice: r'$69.99');
      await repository.fetchSubscriptionPlans(region: 'us');

      remote.error = ServerException('down');
      final result = await repository.fetchSubscriptionPlans(region: 'us');

      final yearly = result
          .getOrElse((_) => fail('expected cached plans'))
          .plans
          .firstWhere((p) => p.id == 'yearly');
      expect(yearly.priceFormatted, r'$69.99');
    });
  });

  group('SubscriptionDto cache round-trip', () {
    test('fromEntity -> toJson -> fromJson -> toEntity loses nothing', () {
      final entity = _dto().toEntity();

      final restored = SubscriptionDto.fromJson(
        SubscriptionDto.fromEntity(entity).toJson(),
      ).toEntity();

      expectSamePlans(restored, entity);
    });
  });
}
