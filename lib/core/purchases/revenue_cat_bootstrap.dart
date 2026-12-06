import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// Public SDK keys from `--dart-define-from-file=dart_defines/...`.
/// Production / TestFlight store keys are injected in CI — never committed.
const String _revenueCatApiKeyIos = String.fromEnvironment(
  'REVENUECAT_API_KEY_IOS',
);
const String _revenueCatApiKeyAndroid = String.fromEnvironment(
  'REVENUECAT_API_KEY_ANDROID',
);

const String revenueCatPremiumEntitlement = 'premium';

String resolveRevenueCatApiKey() {
  if (defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS) {
    return _revenueCatApiKeyIos;
  }
  return _revenueCatApiKeyAndroid;
}

/// Configures the RevenueCat SDK once at app start.
///
/// Release builds must not ship with a Test Store (`test_…`) key.
Future<void> configureRevenueCat() async {
  final apiKey = resolveRevenueCatApiKey();
  if (apiKey.isEmpty) {
    throw StateError(
      'REVENUECAT_API_KEY_IOS / REVENUECAT_API_KEY_ANDROID is missing. '
      'Pass --dart-define-from-file=dart_defines/<flavor>.json',
    );
  }
  if (kReleaseMode && apiKey.startsWith('test_')) {
    throw StateError(
      'Refusing to configure RevenueCat with a Test Store key in a release '
      'build. Use a real appl_/goog_ key for release, or build --debug for '
      'Test Store.',
    );
  }
  if (kDebugMode) {
    await Purchases.setLogLevel(LogLevel.debug);
  }
  await Purchases.configure(PurchasesConfiguration(apiKey));
}
