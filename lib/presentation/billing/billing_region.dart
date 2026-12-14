import 'dart:ui';

import 'package:trakli/core/constants/plan_constants.dart';

const _euCountries = {
  'AT', 'BE', 'BG', 'HR', 'CY', 'CZ', 'DK', 'EE', 'FI', 'FR', 'DE', 'GR', //
  'HU', 'IE', 'IT', 'LV', 'LT', 'LU', 'MT', 'NL', 'PL', 'PT', 'RO', 'SK',
  'SI', 'ES', 'SE',
};

String resolveBillingRegion([Locale? locale]) {
  final country =
      (locale ?? PlatformDispatcher.instance.locale).countryCode?.toUpperCase();
  if (country == BillingRegions.unitedKingdom) return BillingRegions.uk;
  if (country != null && _euCountries.contains(country)) {
    return BillingRegions.eu;
  }
  return BillingRegions.us;
}
