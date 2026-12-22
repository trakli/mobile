import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:trakli/core/constants/plan_constants.dart';
import 'package:trakli/presentation/utils/globals.dart';

String currentAcceptLanguage() {
  try {
    final context = navigatorKey.currentContext;
    if (context != null) return context.locale.languageCode;
    return WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  } catch (_) {
    return AppLocales.fallbackLanguage;
  }
}

class LocaleInterceptor extends Interceptor {
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    options.headers[ApiHeaders.acceptLanguage] = currentAcceptLanguage();
    return handler.next(options);
  }
}
