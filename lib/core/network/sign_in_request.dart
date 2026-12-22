import 'package:dio/dio.dart';

/// Marks pre-commit sign-in requests: a failure fails only the sign-in.
class SignInRequest {
  const SignInRequest._();

  static const _extraKey = 'trakli_sign_in_request';

  static Options options(String token) => Options(
        headers: {'Authorization': 'Bearer $token'},
        extra: {_extraKey: true},
      );

  static bool isSignIn(RequestOptions options) =>
      options.extra[_extraKey] == true;
}
