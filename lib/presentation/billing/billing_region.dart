import 'dart:ui';

const _euCountries = {
  'AT', 'BE', 'BG', 'HR', 'CY', 'CZ', 'DK', 'EE', 'FI', 'FR', 'DE', 'GR', //
  'HU', 'IE', 'IT', 'LV', 'LT', 'LU', 'MT', 'NL', 'PL', 'PT', 'RO', 'SK',
  'SI', 'ES', 'SE',
};

/// Maps the device locale to a pricing region the backend knows: us | eu | uk.
/// Anything unrecognised falls back to `us`, matching the server default.
String resolveBillingRegion([Locale? locale]) {
  final country =
      (locale ?? PlatformDispatcher.instance.locale).countryCode?.toUpperCase();
  if (country == 'GB') return 'uk';
  if (country != null && _euCountries.contains(country)) return 'eu';
  return 'us';
}
