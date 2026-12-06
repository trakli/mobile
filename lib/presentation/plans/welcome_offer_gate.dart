import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/di/injection.dart';
import 'package:trakli/domain/usecases/auth/is_welcome_offer_seen.dart';
import 'package:trakli/domain/usecases/auth/mark_welcome_offer_seen.dart';

/// Whether the one-time premium offer still has to be shown.
///
/// The offer is the paywall itself, pushed once at the end of onboarding —
/// see `PlansScreen.onDone`. This pair guards it so it is offered once and
/// never nags.
///
/// Fail open (show) when the flag cannot be read, so a prefs error never
/// silently skips the offer forever.
Future<bool> shouldShowWelcomeOffer() async {
  final result = await getIt<IsWelcomeOfferSeen>()(NoParams());
  return result.fold((_) => true, (seen) => !seen);
}

/// Marks the offer as seen. Called as the screen is pushed, so a crash or a
/// force-quit on it cannot turn it into a recurring prompt.
Future<void> markWelcomeOfferSeen() async {
  await getIt<MarkWelcomeOfferSeen>()(NoParams());
}
