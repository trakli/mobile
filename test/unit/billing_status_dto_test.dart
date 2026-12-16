import 'package:flutter_test/flutter_test.dart';
import 'package:trakli/data/datasources/billing/dto/billing_status_dto.dart';

void main() {
  Map<String, dynamic> statusJson({
    bool paidAccess = true,
    bool hasBillingAccount = true,
    String status = 'active',
    String? paidThrough = '2026-12-31T23:59:59Z',
    String? storeCustomerId = '4991a026-8093-49a1-9e56-08f5c680df97',
    String? manageUrl,
    String? plan,
    String? source,
    Map<String, dynamic>? limits,
    Map<String, dynamic>? aiUsage,
  }) {
    return {
      'paid_access': paidAccess,
      'has_billing_account': hasBillingAccount,
      'status': status,
      'paid_through': paidThrough,
      'store_customer_id': storeCustomerId,
      'manage_url': manageUrl,
      if (plan != null) 'plan': plan,
      if (source != null) 'source': source,
      'limits':
          limits ?? {'wallets': 3, 'categories': 10, 'bank_connections': 1},
      'ai_usage': aiUsage ??
          {
            'used': 12,
            'allowance': 100,
            'remaining': 88,
            'period_end': '2026-12-01T00:00:00Z',
          },
    };
  }

  group('BillingStatusDto', () {
    test('reads the snake_case keys the billing API sends', () {
      final dto = BillingStatusDto.fromJson(statusJson());

      expect(dto.paidAccess, isTrue);
      expect(dto.hasBillingAccount, isTrue);
      expect(dto.status, 'active');
      expect(dto.storeCustomerId, '4991a026-8093-49a1-9e56-08f5c680df97');
      expect(dto.manageUrl, isNull);
      expect(dto.limits.bankConnections, 1);
      expect(dto.aiUsage.periodEnd, '2026-12-01T00:00:00Z');
    });

    test('carries plan and source through to the entity', () {
      final entity = BillingStatusDto.fromJson(
        statusJson(plan: 'yearly', source: 'web'),
      ).toEntity();

      expect(entity.plan, 'yearly');
      expect(entity.source, 'web');
      expect(BillingStatusDto.fromEntity(entity).toEntity(), entity);
    });

    test('reads a server that does not send plan or source yet', () {
      final entity = BillingStatusDto.fromJson(statusJson()).toEntity();

      expect(entity.plan, isNull);
      expect(entity.source, isNull);
    });

    test('maps store_customer_id onto the entity for RevenueCat logIn', () {
      final entity = BillingStatusDto.fromJson(statusJson()).toEntity();

      expect(
        entity.storeCustomerId,
        '4991a026-8093-49a1-9e56-08f5c680df97',
      );
    });

    test('parses timestamps into DateTime on the entity', () {
      final entity = BillingStatusDto.fromJson(statusJson()).toEntity();

      expect(entity.paidThrough, isNotNull);
      expect(entity.paidThrough!.toUtc().year, 2026);
      expect(entity.paidThrough!.toUtc().month, 12);
      expect(entity.paidThrough!.toUtc().day, 31);
      expect(entity.aiUsage.periodEnd!.toUtc().month, 12);
    });

    test('keeps a null paid_through null rather than defaulting a date', () {
      final entity =
          BillingStatusDto.fromJson(statusJson(paidThrough: null)).toEntity();

      expect(entity.paidThrough, isNull);
    });

    test('maps an unparseable timestamp to null instead of throwing', () {
      final entity =
          BillingStatusDto.fromJson(statusJson(paidThrough: 'not-a-date'))
              .toEntity();

      expect(entity.paidThrough, isNull);
    });

    test('treats missing limits as unlimited (null), not as zero', () {
      final entity = BillingStatusDto.fromJson(
        statusJson(limits: const <String, dynamic>{}),
      ).toEntity();

      expect(entity.limits.wallets, isNull);
      expect(entity.limits.categories, isNull);
      expect(entity.limits.bankConnections, isNull);
    });

    test('carries the free-tier shape through to the entity', () {
      final entity = BillingStatusDto.fromJson(
        statusJson(
          paidAccess: false,
          hasBillingAccount: false,
          status: 'free',
          paidThrough: null,
          limits: const {'wallets': 2, 'categories': 5, 'bank_connections': 0},
          aiUsage: const {'used': 0, 'allowance': 0, 'remaining': 0},
        ),
      ).toEntity();

      expect(entity.paidAccess, isFalse);
      expect(entity.hasBillingAccount, isFalse);
      expect(entity.status, 'free');
      expect(entity.limits.wallets, 2);
      expect(entity.aiUsage.allowance, 0);
      expect(entity.aiUsage.periodEnd, isNull);
    });
  });
}
