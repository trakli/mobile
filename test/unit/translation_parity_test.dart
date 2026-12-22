import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the rule in AGENTS.md §9: a user-facing string must be added to
/// *every* locale, not just `en.json`.
void main() {
  const langs = ['en', 'de', 'es', 'fr', 'it', 'ru', 'ar'];

  Map<String, dynamic> load(String lang) {
    final file = File('assets/translations/$lang.json');
    expect(file.existsSync(), isTrue, reason: '${file.path} is missing');
    return json.decode(file.readAsStringSync()) as Map<String, dynamic>;
  }

  test('every locale defines the same keys as en', () {
    final en = load('en').keys.toSet();

    for (final lang in langs.where((l) => l != 'en')) {
      final other = load(lang).keys.toSet();

      expect(
        en.difference(other),
        isEmpty,
        reason: '$lang.json is missing keys present in en.json',
      );
      expect(
        other.difference(en),
        isEmpty,
        reason: '$lang.json defines keys that en.json does not',
      );
    }
  });

  test('no locale leaves a key blank', () {
    for (final lang in langs) {
      load(lang).forEach((key, value) {
        if (value is String) {
          expect(
            value.trim(),
            isNotEmpty,
            reason: '$lang.json has an empty value for "$key"',
          );
        }
      });
    }
  });

  test('the billing strings are translated in every locale', () {
    const billingKeys = [
      'upgrade',
      'getStarted',
      'premiumOverviewDescription',
      'premiumFeatureUnlimitedWalletsCategories',
      'premiumFeatureUnlimitedBankConnections',
      'premiumFeatureAiTokens',
      'premiumFeatureEverythingInMonthly',
      'premiumFeatureYearlySavings',
      'premiumFeaturePremiumSupport',
      'intervalMonth',
      'intervalYear',
      'bankConnectionsLimit',
      'manageInAppStore',
      'manageUnavailable',
      'paymentSyncing',
      'restorePurchasesHint',
      'refreshStatusHint',
      'planLimits',
      'planActions',
      'changePlan',
      'changePlanHint',
      'changePlanHintWeb',
      'changePlanDescription',
      'planTrialUntil',
      'plansManagedOnWebNote',
      'syncPausedTitle',
      'syncPausedBody',
    ];

    for (final lang in langs) {
      final data = load(lang);
      for (final key in billingKeys) {
        expect(
          data[key],
          isA<String>(),
          reason: '$lang.json is missing the billing key "$key"',
        );
      }
    }
  });
}
