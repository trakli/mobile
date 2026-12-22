import 'package:flutter_test/flutter_test.dart';
import 'package:trakli/core/constants/plan_constants.dart';
import 'package:trakli/data/datasources/subscription/dto/subscription_dto.dart';
import 'package:trakli/domain/entities/subscription_entity.dart';
import 'package:trakli/presentation/billing/sync_entitlement.dart';

PlanEntity _plan(String id, List<String> featureKeys) => PlanEntity(
      id: id,
      name: id,
      interval: PlanIntervals.month,
      features: const ['prose the paywall shows'],
      featureKeys: featureKeys,
      cta: const CtaEntity(text: 'go', buttonText: 'go'),
      price: 0,
      priceFormatted: 'Free',
    );

SubscriptionEntity _catalogue(List<PlanEntity> plans) => SubscriptionEntity(
      overview: const OverviewEntity(title: 't', description: 'd'),
      region: 'United States',
      currency: 'USD',
      freePlanEnabled: true,
      plans: plans,
    );

final _paidCatalogue = _catalogue([
  _plan(PlanIds.free, const []),
  _plan(PlanIds.monthly, const ['sync', 'plaid', 'bank_connections', 'ai']),
]);

void main() {
  group('planCatalogueAllowsSync', () {
    test('says no when the free plan does not list sync', () {
      expect(
        planCatalogueAllowsSync(
          subscription: _paidCatalogue,
          paidAccess: false,
        ),
        isFalse,
      );
    });

    test('says yes when the free plan does list sync', () {
      final catalogue = _catalogue([
        _plan(PlanIds.free, const ['sync']),
        _plan(PlanIds.monthly, const ['sync', 'ai']),
      ]);

      expect(
        planCatalogueAllowsSync(subscription: catalogue, paidAccess: false),
        isTrue,
      );
    });

    test('never judges a paid account against the free plan', () {
      expect(
        planCatalogueAllowsSync(subscription: _paidCatalogue, paidAccess: true),
        isTrue,
      );
    });

    test('cannot answer before the catalogue loads', () {
      expect(
        planCatalogueAllowsSync(subscription: null, paidAccess: false),
        isNull,
      );
    });

    test('cannot answer before billing status is known', () {
      expect(
        planCatalogueAllowsSync(subscription: _paidCatalogue, paidAccess: null),
        isNull,
      );
    });

    test('cannot answer a backend that sends no feature keys at all', () {
      // Absent keys are not the same as an empty entitlement. Reading them
      // as "no sync" would cancel sync for everyone on such a backend.
      final catalogue = _catalogue([
        _plan(PlanIds.free, const []),
        _plan(PlanIds.monthly, const []),
      ]);

      expect(
        planCatalogueAllowsSync(subscription: catalogue, paidAccess: false),
        isNull,
      );
    });

    test('cannot answer when the catalogue holds no free plan', () {
      final catalogue = _catalogue([
        _plan(PlanIds.monthly, const ['sync']),
      ]);

      expect(
        planCatalogueAllowsSync(subscription: catalogue, paidAccess: false),
        isNull,
      );
    });
  });

  group('PlanDto', () {
    test('reads feature_keys from the live payload shape', () {
      final dto = PlanDto.fromJson(const {
        'id': 'monthly',
        'name': 'Monthly',
        'interval': 'month',
        'feature_keys': ['sync', 'plaid', 'bank_connections', 'ai'],
        'features': ['Sync across all your devices'],
        'cta': {'text': 'Start 3-Day Free Trial', 'button_text': 'Get Started'},
        'price': 8.99,
        'price_formatted': r'$8.99',
      });

      expect(dto.featureKeys, ['sync', 'plaid', 'bank_connections', 'ai']);
      expect(dto.toEntity().featureKeys, contains('sync'));
    });

    test('defaults feature_keys to empty when the payload omits them', () {
      final dto = PlanDto.fromJson(const {
        'id': 'free',
        'name': 'Free',
        'interval': 'lifetime',
        'features': <String>[],
        'cta': {'text': 'Current Plan', 'button_text': 'Get Started'},
        'price': 0,
        'price_formatted': 'Free',
      });

      expect(dto.featureKeys, isEmpty);
    });
  });

  group('syncRefusalResponse', () {
    test('never offers an upgrade to an account billing reports as paid', () {
      expect(
        syncRefusalResponse(paidAccess: true),
        SyncRefusalResponse.paused,
      );
    });

    test('offers an upgrade to an account that is not paid', () {
      expect(
        syncRefusalResponse(paidAccess: false),
        SyncRefusalResponse.offerUpgrade,
      );
    });

    test('waits for billing status before deciding', () {
      expect(
        syncRefusalResponse(paidAccess: null),
        SyncRefusalResponse.wait,
      );
    });
  });
}
