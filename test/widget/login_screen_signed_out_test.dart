// Uses easy_localization src: its public widget loads too late for tests.
// ignore_for_file: implementation_imports
library;

import 'dart:convert';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_localization/src/localization.dart';
import 'package:easy_localization/src/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trakli/domain/entities/user_entity.dart';
import 'package:trakli/gen/translations/codegen_loader.g.dart';
import 'package:trakli/presentation/auth/cubits/auth/auth_cubit.dart';
import 'package:trakli/presentation/auth/cubits/oauth/oauth_cubit.dart';
import 'package:trakli/presentation/auth/pages/login_screen.dart';
import 'package:trakli/presentation/config/theme_cubit/theme_cubit.dart';
import 'package:trakli/presentation/utils/theme.dart';

class _MockAuthCubit extends MockCubit<AuthState> implements AuthCubit {}

class _MockOAuthCubit extends MockCubit<OAuthState> implements OAuthCubit {}

class _MockThemeCubit extends MockCubit<ThemeMode> implements ThemeCubit {}

const _newUser = UserEntity(id: 3, firstName: 'Cy', email: 'user3@trakli.app');

/// Signed-out sign-in screen: explains why, hides Skip; guest unchanged.
void main() {
  late _MockAuthCubit auth;
  late _MockOAuthCubit oauth;
  late _MockThemeCubit theme;

  setUpAll(() async {
    final strings = jsonDecode(
      await File('assets/translations/en.json').readAsString(),
    ) as Map<String, dynamic>;
    Localization.load(
      const Locale('en'),
      translations: Translations(strings),
      fallbackTranslations: Translations(strings),
    );
  });

  setUp(() {
    auth = _MockAuthCubit();
    oauth = _MockOAuthCubit();
    theme = _MockThemeCubit();
    when(() => oauth.state).thenReturn(const OAuthState.initial());
    when(() => theme.state).thenReturn(ThemeMode.light);
    when(() => oauth.confirmSignIn()).thenAnswer((_) async {});
    when(() => oauth.cancelSignIn()).thenAnswer((_) async {});
  });

  Future<void> pumpLogin(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: auth),
          BlocProvider<OAuthCubit>.value(value: oauth),
          BlocProvider<ThemeCubit>.value(value: theme),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('en'),
            theme: AppTheme.lightTheme,
            home: const LoginScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a signed-out phone explains itself and offers no Skip',
      (tester) async {
    when(() => auth.state).thenReturn(const AuthState.signedOut());

    await pumpLogin(tester);

    expect(find.text(LocaleKeys.signedOutNote.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.loginPickMethodSignedOut.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.skip.tr()), findsNothing);
    expect(find.text(LocaleKeys.login.tr()), findsWidgets);
    expect(find.text(LocaleKeys.loginGoogle.tr()), findsOneWidget);
  });

  testWidgets('a guest phone keeps Skip and sees no note', (tester) async {
    when(() => auth.state).thenReturn(const AuthState.unauthenticated());

    await pumpLogin(tester);

    expect(find.text(LocaleKeys.skip.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.loginPickMethod.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.signedOutNote.tr()), findsNothing);
  });

  group('signing in over another account\'s unsynced changes', () {
    setUp(() {
      when(() => auth.state).thenReturn(const AuthState.signedOut());
      whenListen(
        oauth,
        Stream.fromIterable(const [
          OAuthState.submitting(),
          OAuthState.needsConfirmation(
            user: _newUser,
            previousEmail: 'user2@trakli.app',
          ),
        ]),
        initialState: const OAuthState.initial(),
      );
    });

    testWidgets('asks, naming both accounts, and confirms on Delete',
        (tester) async {
      await pumpLogin(tester);

      expect(
          find.text(LocaleKeys.signInOtherAccountTitle.tr()), findsOneWidget);
      expect(find.textContaining('user2@trakli.app'), findsOneWidget);
      expect(find.textContaining('user3@trakli.app'), findsOneWidget);

      await tester.tap(find.text(LocaleKeys.signInOtherAccountConfirm.tr()));
      await tester.pumpAndSettle();

      verify(() => oauth.confirmSignIn()).called(1);
      verifyNever(() => oauth.cancelSignIn());
    });

    testWidgets('cancels when the user keeps the changes', (tester) async {
      await pumpLogin(tester);

      await tester.tap(find.text(LocaleKeys.cancel.tr()));
      await tester.pumpAndSettle();

      verify(() => oauth.cancelSignIn()).called(1);
      verifyNever(() => oauth.confirmSignIn());
    });
  });
}
