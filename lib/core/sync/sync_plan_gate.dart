import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// Whether the server has refused to sync this device because the account's
/// plan does not include it. Data keeps being saved on the phone meanwhile.
@lazySingleton
class SyncPlanGate {
  final ValueNotifier<bool> refused = ValueNotifier(false);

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

  void refuse() => refused.value = true;

  void allow() => refused.value = false;
}
