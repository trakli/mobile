import 'package:injectable/injectable.dart';
import 'package:trakli/core/services/auth_service.dart';
import 'package:trakli/core/sync/sync_plan_gate.dart';
import 'package:drift_sync_core/drift_sync_core.dart';

/// Service to control when sync operations can be performed based on authentication status
@Injectable(as: RequestAuthorizationService)
class RequestAuthorizationServiceImpl implements RequestAuthorizationService {
  final AuthService _authService;
  final SyncPlanGate _plan;

  RequestAuthorizationServiceImpl(this._authService, this._plan);

  /// Check if sync operations are allowed
  @override
  Future<bool> canSync() async {
    if (_plan.refused.value) return false;
    return await _authService.isAuthenticated();
  }
}
