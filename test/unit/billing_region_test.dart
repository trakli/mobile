import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:trakli/presentation/billing/billing_region.dart';

void main() {
  group('resolveBillingRegion', () {
    test('maps Great Britain to the uk pricing region', () {
      expect(resolveBillingRegion(const Locale('en', 'GB')), 'uk');
    });

    test('maps eurozone countries to the eu pricing region', () {
      for (final country in ['DE', 'FR', 'IT', 'ES', 'NL', 'IE', 'PT']) {
        expect(
          resolveBillingRegion(Locale('en', country)),
          'eu',
          reason: '$country should price in eu',
        );
      }
    });

    test('falls back to us for countries outside the EU and UK', () {
      for (final country in ['US', 'CM', 'NG', 'JP', 'CA', 'AU']) {
        expect(
          resolveBillingRegion(Locale('en', country)),
          'us',
          reason: '$country should price in us',
        );
      }
    });

    test('falls back to us when the locale carries no country', () {
      expect(resolveBillingRegion(const Locale('en')), 'us');
    });

    test('is case insensitive about the country subtag', () {
      expect(resolveBillingRegion(const Locale('en', 'gb')), 'uk');
      expect(resolveBillingRegion(const Locale('de', 'de')), 'eu');
    });

    test('does not treat non-EU European countries as eu', () {
      // Switzerland and Norway are in Europe but not the EU, so they take the
      // us default rather than eu pricing.
      expect(resolveBillingRegion(const Locale('de', 'CH')), 'us');
      expect(resolveBillingRegion(const Locale('nb', 'NO')), 'us');
    });
  });
}
