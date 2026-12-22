import 'package:flutter_test/flutter_test.dart';
import 'package:trakli/data/datasources/subscription/dto/subscription_dto.dart';

Map<String, dynamic> _plan(Object features) => {
      'overview': {'title': 'Upgrade', 'description': 'Premium'},
      'region': 'United States',
      'currency': 'USD',
      'free_plan_enabled': true,
      'plans': [
        {
          'id': 'monthly',
          'name': 'Monthly',
          'interval': 'month',
          'features': features,
          'cta': {'text': 'Start', 'button_text': 'Get Started'},
          'price': 8.99,
          'price_formatted': r'$8.99',
        },
      ],
    };

void main() {
  test('feature sentences are kept as sent', () {
    final plan = SubscriptionDto.fromJson(
      _plan(['Unlimited wallets and categories', 'Premium support']),
    ).toEntity().plans.single;

    expect(plan.features, [
      'Unlimited wallets and categories',
      'Premium support',
    ]);
  });

  test('a structured feature is shown through its label', () {
    final plan = SubscriptionDto.fromJson(
      _plan([
        {
          'key': 'ai-tokens-monthly',
          'params': {'count': 100000},
          'label': '100,000 AI tokens per UTC calendar month',
        },
      ]),
    ).toEntity().plans.single;

    expect(plan.features, [
      '100,000 AI tokens per UTC calendar month',
    ]);
  });

  test('feature sentences survive the plans cache round-trip', () {
    final entity = SubscriptionDto.fromJson(
      _plan(['Synchronisation sur tous vos appareils']),
    ).toEntity();

    final restored = SubscriptionDto.fromJson(
      SubscriptionDto.fromEntity(entity).toJson(),
    ).toEntity();

    expect(
      restored.plans.single.features,
      ['Synchronisation sur tous vos appareils'],
    );
  });
}
