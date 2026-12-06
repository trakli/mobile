import 'package:injectable/injectable.dart';
import 'package:update_available/update_available.dart';

/// Provides update availability from the store (e.g. Play / App Store).
abstract class RemoteUpdateCheck {
  Availability get updateAvailability;
  Future<void> initialize();
}

@Singleton(as: RemoteUpdateCheck)
class RemoteUpdateCheckImpl implements RemoteUpdateCheck {
  @override
  late Availability updateAvailability;

  @override
  Future<void> initialize() async {
    // Play / store probes can hang offline or behind VPN; don't block bootstrap.
    updateAvailability = await getUpdateAvailability().timeout(
      const Duration(seconds: 5),
      onTimeout: () => const UnknownAvailability(),
    );
  }
}
