import 'package:flutter_test/flutter_test.dart';
import 'package:trakli/domain/entities/subscription_entity.dart';
import 'package:trakli/presentation/plans/plan_labels.dart';

void main() {
  test('the hardcoded yearly savings line is not shown', () {
    const plan = PlanEntity(
      id: 'yearly',
      name: 'Yearly',
      interval: 'year',
      features: [
        'Everything in Monthly',
        'Save 20% with yearly billing',
        'Save with yearly billing',
        'Premium support',
      ],
      cta: CtaEntity(text: 'Start', buttonText: 'Get Started'),
      price: 86.28,
      priceFormatted: r'$86.28',
    );

    expect(planFeatureLines(plan), [
      'Everything in Monthly',
      'Premium support',
    ]);
    expect(
        isYearlySavingsMarketingLine('Save 17% with yearly billing'), isTrue);
    expect(isYearlySavingsMarketingLine('Premium support'), isFalse);
  });

  test('plan sentences are shown as the server sent them', () {
    const plan = PlanEntity(
      id: 'monthly',
      name: 'Mensuel',
      interval: 'month',
      features: [
        'Synchronisation sur tous vos appareils',
        'Portefeuilles et catégories illimités',
      ],
      cta: CtaEntity(text: 'Start', buttonText: 'Get Started'),
      price: 8.99,
      priceFormatted: '€8.99',
    );

    expect(planFeatureLines(plan), [
      'Synchronisation sur tous vos appareils',
      'Portefeuilles et catégories illimités',
    ]);
  });
}
