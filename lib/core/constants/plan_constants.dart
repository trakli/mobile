abstract final class PlanIds {
  static const String free = 'free';
  static const String monthly = 'monthly';
  static const String yearly = 'yearly';
}

abstract final class PlanIntervals {
  static const String month = 'month';
  static const String year = 'year';
  static const String lifetime = 'lifetime';
}

abstract final class PlanFeatureFields {
  static const String label = 'label';
}

abstract final class BillingRegions {
  static const String us = 'us';
  static const String eu = 'eu';
  static const String uk = 'uk';
  static const String unitedKingdom = 'GB';
}

abstract final class BillingStatuses {
  static const String free = 'free';
  static const String active = 'active';

  /// In the free trial: `paid_through` is the first charge, not a renewal.
  static const String trialing = 'trialing';

  /// Subscription cancelled by the user. Access runs until `paid_through`
  /// and will not renew after that. While `paid_access` is still true the
  /// UI must say so explicitly, so a user does not think they will be
  /// charged again.
  static const String canceled = 'canceled';
}

/// Where the subscription behind `billing/status` was bought. `store` means
/// through RevenueCat, which covers both Google Play and the App Store, so it
/// does not say whether this device's store can manage it.
abstract final class BillingSources {
  static const String store = 'store';
  static const String web = 'web';
}

abstract final class StorePackages {
  static const String annual = r'$rc_annual';
  static const String monthly = r'$rc_monthly';
}

abstract final class ApiHeaders {
  static const String acceptLanguage = 'Accept-Language';
}

abstract final class AppLocales {
  static const String fallbackLanguage = 'en';
}
