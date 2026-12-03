import 'package:flutter_test/flutter_test.dart';
import 'package:trakli/domain/entities/billing_status_entity.dart';
import 'package:trakli/presentation/billing/plan_gate.dart';

BillingStatusEntity _status({
  bool paidAccess = false,
  int? wallets = 3,
  int? categories = 5,
  int? bankConnections,
  int aiUsed = 0,
  int aiAllowance = 10,
  int aiRemaining = 10,
}) {
  return BillingStatusEntity(
    paidAccess: paidAccess,
    hasBillingAccount: false,
    status: paidAccess ? 'active' : 'free',
    limits: BillingLimitsEntity(
      wallets: wallets,
      categories: categories,
      bankConnections: bankConnections,
    ),
    aiUsage: AiUsageEntity(
      used: aiUsed,
      allowance: aiAllowance,
      remaining: aiRemaining,
    ),
  );
}

void main() {
  group('PlanGate', () {
    test('treats a missing status as unlimited (fail open)', () {
      const gate = PlanGate(null);

      expect(gate.limitFor(PremiumFeature.wallets), isNull);
      expect(gate.isAtLimit(PremiumFeature.wallets, 99), isFalse);
      expect(gate.canUseAi, isTrue);
      expect(gate.paidAccess, isFalse);
    });

    test('clears ceilings once the account is paid', () {
      final gate = PlanGate(_status(paidAccess: true, wallets: 3));

      expect(gate.limitFor(PremiumFeature.wallets), isNull);
      expect(gate.isAtLimit(PremiumFeature.wallets, 10), isFalse);
      expect(gate.canUseAi, isTrue);
    });

    test('blocks the next wallet once the free ceiling is reached', () {
      final gate = PlanGate(_status(wallets: 3));

      expect(gate.limitFor(PremiumFeature.wallets), 3);
      expect(gate.isNearLimit(PremiumFeature.wallets, 2), isTrue);
      expect(gate.isAtLimit(PremiumFeature.wallets, 2), isFalse);
      expect(gate.isAtLimit(PremiumFeature.wallets, 3), isTrue);
      expect(gate.remaining(PremiumFeature.wallets, 2), 1);
      expect(gate.remaining(PremiumFeature.wallets, 3), 0);
    });

    test('treats a null per-feature limit as unlimited on free plans', () {
      final gate = PlanGate(_status(wallets: null, categories: 5));

      expect(gate.isUnlimited(PremiumFeature.wallets), isTrue);
      expect(gate.isAtLimit(PremiumFeature.wallets, 100), isFalse);
      expect(gate.isAtLimit(PremiumFeature.categories, 5), isTrue);
    });

    test('blocks free AI when remaining hits zero', () {
      final gate = PlanGate(_status(aiRemaining: 0, aiUsed: 10));

      expect(gate.canUseAi, isFalse);
    });

    test('allows free AI while remaining is positive', () {
      final gate = PlanGate(_status(aiRemaining: 1, aiUsed: 9));

      expect(gate.canUseAi, isTrue);
    });
  });
}
