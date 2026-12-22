enum AuthStatus {
  unknown,
  authenticated,
  unauthenticated,

  /// Token revoked but the data is still here; only signing in opens it.
  signedOut,
}
