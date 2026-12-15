import 'package:flutter_test/flutter_test.dart';
import 'package:trakli/core/utils/pending_paywall.dart';

/// The paywall sends a signed-out visitor to log in, and logging in replaces
/// the whole navigation stack. This is what carries their chosen plan across
/// that rebuild, so the post-login navigation can put the offer back.
void main() {
  setUp(PendingPaywall.clear);

  test('nothing is pending until a plan is remembered', () {
    expect(PendingPaywall.isPending, isFalse);
    expect(PendingPaywall.take(), isNull);
  });

  test('a remembered plan comes back once, then stops', () {
    PendingPaywall.remember('yearly');

    expect(PendingPaywall.isPending, isTrue);
    expect(PendingPaywall.take(), 'yearly');

    // An unrelated sign-in weeks later must not resurrect the paywall.
    expect(PendingPaywall.isPending, isFalse);
    expect(PendingPaywall.take(), isNull);
  });

  test('backing out of the login screen drops the intent', () {
    PendingPaywall.remember('monthly');
    PendingPaywall.clear();

    expect(PendingPaywall.isPending, isFalse);
    expect(PendingPaywall.take(), isNull);
  });

  test('switching plan before signing in keeps only the last choice', () {
    PendingPaywall.remember('yearly');
    PendingPaywall.remember('monthly');

    expect(PendingPaywall.take(), 'monthly');
  });
}
