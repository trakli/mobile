import 'package:trakli/core/constants/plan_constants.dart';
import 'package:trakli/domain/entities/billing_status_entity.dart';

/// Conservative free ceilings when `cloud/billing/status` is missing/offline.
///
/// Matches the published free plan (3 wallets / 5 categories). Used so plan
/// gates do not fail open on API errors.
const freeBillingFallback = BillingStatusEntity(
  paidAccess: false,
  hasBillingAccount: false,
  status: BillingStatuses.free,
  limits: BillingLimitsEntity(wallets: 3, categories: 5),
  aiUsage: AiUsageEntity(used: 0, allowance: 0, remaining: 0),
);
