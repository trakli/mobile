/// Remembers that a signed-out visitor was at the paywall when they were sent
/// to sign in.
///
/// A purchase must belong to an account: the store attaches it to whichever
/// RevenueCat user is current, and only `Purchases.logIn` with the server's
/// `store_customer_id` makes that the real one. So the paywall sends a
/// signed-out visitor to log in first — but signing in replaces the whole
/// navigation stack, which would drop the offer they were looking at.
///
/// This survives that rebuild, so the post-login navigation can put the
/// paywall back with the same plan still chosen.
class PendingPaywall {
  PendingPaywall._();

  static String? _planId;

  /// True while a visitor is expected back at the paywall.
  static bool get isPending => _planId != null;

  /// Records the plan they were looking at. Call this immediately before
  /// sending them to log in.
  static void remember(String planId) => _planId = planId;

  /// Returns the remembered plan and clears it, so one sign-in reopens the
  /// paywall exactly once — a later unrelated login must not resurrect it.
  static String? take() {
    final planId = _planId;
    _planId = null;
    return planId;
  }

  /// Drops the intent without acting on it, for a visitor who backs out of
  /// signing in.
  static void clear() => _planId = null;
}
