import 'package:flutter_test/flutter_test.dart';
import 'package:trakli/domain/entities/billing_status_entity.dart';
import 'package:trakli/presentation/billing/cubit/billing_cubit.dart';

BillingStatusEntity _status({
  required bool paidAccess,
  String? plan,
  String? source,
}) {
  return BillingStatusEntity(
    paidAccess: paidAccess,
    hasBillingAccount: true,
    status: paidAccess ? 'active' : 'canceled',
    plan: plan,
    source: source,
    limits: const BillingLimitsEntity(),
    aiUsage: const AiUsageEntity(used: 0, allowance: 0, remaining: 0),
  );
}

BillingState _state({BillingStatusEntity? status, String? storePlan}) =>
    BillingState.initial().copyWith(status: status, activePlanId: storePlan);

void main() {
  group('currentPlanId', () {
    test('takes the store\'s plan first, since it updates before the server',
        () {
      final state = _state(
        status: _status(paidAccess: true, plan: 'monthly', source: 'store'),
        storePlan: 'yearly',
      );

      expect(state.currentPlanId, 'yearly');
    });

    test('falls back to the server for a plan the store cannot see', () {
      final state = _state(
        status: _status(paidAccess: true, plan: 'monthly', source: 'web'),
      );

      expect(state.currentPlanId, 'monthly');
    });

    test('ignores the server plan once access has ended', () {
      // The server keeps naming the last subscription after it lapses.
      final state = _state(
        status: _status(paidAccess: false, plan: 'monthly', source: 'store'),
      );

      expect(state.currentPlanId, isNull);
    });

    test('ignores a plan key the paywall does not sell', () {
      final state = _state(
        status: _status(paidAccess: true, plan: 'lifetime', source: 'web'),
      );

      expect(state.currentPlanId, isNull);
    });
  });

  group('isManagedElsewhere', () {
    test('is true for a web subscription', () {
      final state = _state(
        status: _status(paidAccess: true, plan: 'yearly', source: 'web'),
      );

      expect(state.isManagedElsewhere, isTrue);
    });

    test('is true for a store subscription this store cannot name', () {
      // Bought on the App Store, opened on Android: source is still "store".
      final state = _state(
        status: _status(paidAccess: true, plan: 'yearly', source: 'store'),
      );

      expect(state.isManagedElsewhere, isTrue);
    });

    test('is false when this store names the plan', () {
      final state = _state(
        status: _status(paidAccess: true, plan: 'yearly', source: 'store'),
        storePlan: 'yearly',
      );

      expect(state.isManagedElsewhere, isFalse);
    });

    test('is false without paid access', () {
      final state = _state(
        status: _status(paidAccess: false, plan: 'yearly', source: 'web'),
      );

      expect(state.isManagedElsewhere, isFalse);
    });
  });

  group('isManagedOnWeb', () {
    test('is true for a web subscription', () {
      final state = _state(
        status: _status(paidAccess: true, plan: 'yearly', source: 'web'),
      );

      expect(state.isManagedOnWeb, isTrue);
    });

    test('is false for a store subscription this store cannot name', () {
      // Could be the other app store, or a store read that failed: the app
      // cannot tell, so it must not name a place.
      final state = _state(
        status: _status(paidAccess: true, plan: 'yearly', source: 'store'),
      );

      expect(state.isManagedOnWeb, isFalse);
    });

    test('is false when the server does not send a source', () {
      final state = _state(status: _status(paidAccess: true));

      expect(state.isManagedOnWeb, isFalse);
    });

    test('is false when this store can sell here anyway', () {
      final state = _state(
        status: _status(paidAccess: true, plan: 'yearly', source: 'web'),
        storePlan: 'monthly',
      );

      expect(state.isManagedOnWeb, isFalse);
    });

    test('is false once access has ended', () {
      final state = _state(
        status: _status(paidAccess: false, plan: 'yearly', source: 'web'),
      );

      expect(state.isManagedOnWeb, isFalse);
    });
  });
}
