import 'package:dio/dio.dart';
import 'package:trakli/core/sync/sync_plan_gate.dart';

class SyncPlanInterceptor extends Interceptor {
  final SyncPlanGate _gate;

  SyncPlanInterceptor(this._gate);

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (SyncPlanGate.isRefusal(err)) _gate.refuse();
    handler.next(err);
  }
}
