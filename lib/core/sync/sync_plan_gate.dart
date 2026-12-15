import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// Whether this device may sync, and why not when it may not. Data keeps
/// being saved on the phone either way.
///
/// The two reasons are kept apart on purpose. [blocked] decides whether a
/// request is worth sending, and both reasons close it. [refused] alone
/// means the server has actually turned a request away, which is the only
/// thing that should make the app offer an upgrade unprompted — knowing in
/// advance that a plan excludes sync is a reason to stay quiet and skip the
/// request, not a reason to interrupt someone.
@lazySingleton
class SyncPlanGate {
  /// The server refused a request because the account's plan excludes sync.
  final ValueNotifier<bool> refused = ValueNotifier(false);

  /// The plans catalogue says the account's plan excludes sync, known before
  /// any request is sent.
  final ValueNotifier<bool> excludedByPlan = ValueNotifier(false);

  static const feature = 'sync';

  static bool isRefusal(Object error) {
    if (error is! DioException) return false;
    final response = error.response;
    if (response?.statusCode != 402) return false;
    final body = response?.data;
    return body is Map &&
        body['errors'] is Map &&
        body['errors']['feature'] == feature;
  }

  /// Whether sync requests are worth sending at all.
  bool get blocked => refused.value || excludedByPlan.value;

  void refuse() => refused.value = true;

  /// Records what the plans catalogue says, so doomed requests are never
  /// sent. Unlike [refuse] this never prompts anyone.
  void excludeByPlan({required bool excluded}) =>
      excludedByPlan.value = excluded;

  /// Paying clears both reasons.
  void allow() {
    refused.value = false;
    excludedByPlan.value = false;
  }
}
