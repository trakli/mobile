import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trakli/core/error/crash_reporting/user_context_service.dart';
import 'package:trakli/core/services/oauth_service.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/data/datasources/auth/auth_remote_data_source.dart';
import 'package:trakli/domain/entities/auth_status.dart';
import 'package:trakli/domain/entities/sign_in_result.dart';
import 'package:trakli/domain/entities/user_entity.dart';
import 'package:trakli/domain/usecases/auth/cancel_sign_in_usecase.dart';
import 'package:trakli/domain/usecases/auth/confirm_sign_in_usecase.dart';
import 'package:trakli/domain/usecases/auth/delete_account_usecase.dart';
import 'package:trakli/domain/usecases/auth/get_loggedin_user.dart';
import 'package:trakli/domain/usecases/auth/get_otp_usecase.dart';
import 'package:trakli/domain/usecases/auth/login_with_email_password.dart';
import 'package:trakli/domain/usecases/auth/login_with_phone_password.dart';
import 'package:trakli/domain/usecases/auth/logout_usecase.dart';
import 'package:trakli/domain/usecases/auth/password_reset_code_usecase.dart';
import 'package:trakli/domain/usecases/auth/password_reset_usecase.dart';
import 'package:trakli/domain/usecases/auth/register_usecase.dart';
import 'package:trakli/domain/usecases/auth/stream_auth_status.dart';
import 'package:trakli/domain/usecases/auth/verify_email_usecase.dart';
import 'package:trakli/domain/usecases/billing/identify_purchases_user_usecase.dart';
import 'package:trakli/domain/usecases/billing/logout_purchases_user_usecase.dart';
import 'package:trakli/presentation/auth/cubits/auth/auth_cubit.dart';
import 'package:trakli/presentation/auth/cubits/login/login_cubit.dart';
import 'package:trakli/presentation/auth/cubits/oauth/oauth_cubit.dart';
import 'package:trakli/presentation/auth/cubits/register/register_cubit.dart';

class _MockConfirm extends Mock implements ConfirmSignInUseCase {}

class _MockCancel extends Mock implements CancelSignInUseCase {}

class _MockLoginEmail extends Mock implements LoginWithEmailPassword {}

class _MockLoginPhone extends Mock implements LoginWithPhonePassword {}

class _MockResetCode extends Mock implements PasswordResetCodeUseCase {}

class _MockReset extends Mock implements PasswordResetUseCase {}

class _MockOAuthService extends Mock implements OAuthService {}

class _MockRegister extends Mock implements RegisterUseCase {}

class _MockOtp extends Mock implements GetOtpCodeUseCase {}

class _MockVerifyEmail extends Mock implements VerifyEmailUseCase {}

class _MockStreamAuthStatus extends Mock implements StreamAuthStatus {}

class _MockGetLoggedInUser extends Mock implements GetLoggedInUser {}

class _MockLogout extends Mock implements LogoutUsecase {}

class _MockDeleteAccount extends Mock implements DeleteAccountUseCase {}

class _MockUserContext extends Mock implements UserContextService {}

class _MockIdentifyPurchases extends Mock
    implements IdentifyPurchasesUserUseCase {}

class _MockLogoutPurchases extends Mock implements LogoutPurchasesUserUseCase {}

const _newUser = UserEntity(id: 3, firstName: 'Cy', email: 'user3@trakli.app');

/// Confirming finishes a pending sign-in; cancelling drops it, writing nothing.
void main() {
  late _MockConfirm confirm;
  late _MockCancel cancel;

  setUpAll(() {
    registerFallbackValue(NoParams());
    registerFallbackValue(LoginWithEmailParams(email: '', password: ''));
    registerFallbackValue(LoginWithPhoneParams(phone: '', password: ''));
    registerFallbackValue(
      const RegisterParams(
        firstName: '',
        username: '',
        phone: '',
        password: '',
        email: '',
      ),
    );
  });

  setUp(() {
    confirm = _MockConfirm();
    cancel = _MockCancel();
    when(() => confirm(any())).thenAnswer((_) async => const Right(_newUser));
    when(() => cancel(any())).thenAnswer((_) async => const Right(unit));
  });

  const needsConfirmation = SignInResult.needsConfirmation(
    user: _newUser,
    previousEmail: 'user2@trakli.app',
  );

  group('LoginCubit', () {
    late _MockLoginEmail loginEmail;
    late _MockLoginPhone loginPhone;

    LoginCubit build() => LoginCubit(
          loginEmail,
          loginPhone,
          _MockResetCode(),
          _MockReset(),
          confirm,
          cancel,
        );

    setUp(() {
      loginEmail = _MockLoginEmail();
      loginPhone = _MockLoginPhone();
      when(() => loginEmail(any()))
          .thenAnswer((_) async => const Right(needsConfirmation));
      when(() => loginPhone(any()))
          .thenAnswer((_) async => const Right(needsConfirmation));
    });

    blocTest<LoginCubit, LoginState>(
      'email sign-in that needs confirmation asks instead of finishing',
      build: build,
      act: (c) => c.loginWithEmailPassword(email: 'e', password: 'p'),
      expect: () => const [
        LoginState.submitting(),
        LoginState.needsConfirmation(
          user: _newUser,
          previousEmail: 'user2@trakli.app',
        ),
      ],
      verify: (_) => verifyNever(() => confirm(any())),
    );

    blocTest<LoginCubit, LoginState>(
      'phone sign-in that needs confirmation asks instead of finishing',
      build: build,
      act: (c) => c.loginWithPhonePassword(phone: '1', password: 'p'),
      expect: () => const [
        LoginState.submitting(),
        LoginState.needsConfirmation(
          user: _newUser,
          previousEmail: 'user2@trakli.app',
        ),
      ],
    );

    blocTest<LoginCubit, LoginState>(
      'confirming finishes the sign-in with the returned user',
      build: build,
      seed: () => const LoginState.needsConfirmation(user: _newUser),
      act: (c) => c.confirmSignIn(),
      expect: () => const [
        LoginState.submitting(),
        LoginState.success(_newUser),
      ],
      verify: (_) => verify(() => confirm(any())).called(1),
    );

    blocTest<LoginCubit, LoginState>(
      'cancelling drops the sign-in and never reports success',
      build: build,
      seed: () => const LoginState.needsConfirmation(user: _newUser),
      act: (c) => c.cancelSignIn(),
      expect: () => const [LoginState.initial()],
      verify: (_) {
        verify(() => cancel(any())).called(1);
        verifyNever(() => confirm(any()));
      },
    );

    blocTest<LoginCubit, LoginState>(
      'a sign-in that needs no confirmation succeeds at once',
      build: build,
      setUp: () => when(() => loginEmail(any()))
          .thenAnswer((_) async => const Right(SignInResult.done(_newUser))),
      act: (c) => c.loginWithEmailPassword(email: 'e', password: 'p'),
      expect: () => const [
        LoginState.submitting(),
        LoginState.success(_newUser),
      ],
    );
  });

  group('OAuthCubit', () {
    late _MockOAuthService oauth;

    OAuthCubit build() => OAuthCubit(oauth, confirm, cancel);

    setUp(() {
      oauth = _MockOAuthService();
      when(() => oauth.signInWithSocial(SocialAuthType.google))
          .thenAnswer((_) async => const Right(needsConfirmation));
    });

    blocTest<OAuthCubit, OAuthState>(
      'Google sign-in that needs confirmation asks instead of finishing',
      build: build,
      act: (c) => c.signInWithGoogle(),
      expect: () => const [
        OAuthState.submitting(),
        OAuthState.needsConfirmation(
          user: _newUser,
          previousEmail: 'user2@trakli.app',
        ),
      ],
      verify: (_) => verifyNever(() => confirm(any())),
    );

    blocTest<OAuthCubit, OAuthState>(
      'confirming finishes the sign-in with the returned user',
      build: build,
      seed: () => const OAuthState.needsConfirmation(user: _newUser),
      act: (c) => c.confirmSignIn(),
      expect: () => const [
        OAuthState.submitting(),
        OAuthState.success(_newUser),
      ],
    );

    blocTest<OAuthCubit, OAuthState>(
      'cancelling drops the sign-in and never reports success',
      build: build,
      seed: () => const OAuthState.needsConfirmation(user: _newUser),
      act: (c) => c.cancelSignIn(),
      expect: () => const [OAuthState.initial()],
      verify: (_) {
        verify(() => cancel(any())).called(1);
        verifyNever(() => confirm(any()));
      },
    );
  });

  group('RegisterCubit', () {
    late _MockRegister register;

    RegisterCubit build() => RegisterCubit(
          register,
          _MockOtp(),
          _MockVerifyEmail(),
          confirm,
          cancel,
        );

    setUp(() {
      register = _MockRegister();
      when(() => register(any()))
          .thenAnswer((_) async => const Right(needsConfirmation));
    });

    blocTest<RegisterCubit, RegisterState>(
      'registration that needs confirmation asks instead of finishing',
      build: build,
      act: (c) => c.register(
        firstName: 'Cy',
        username: 'cy',
        phone: '1',
        password: 'p',
        email: 'user3@trakli.app',
      ),
      expect: () => const [
        RegisterState.submitting(),
        RegisterState.needsConfirmation(
          user: _newUser,
          previousEmail: 'user2@trakli.app',
        ),
      ],
    );

    blocTest<RegisterCubit, RegisterState>(
      'confirming finishes the sign-in with the returned user',
      build: build,
      seed: () => const RegisterState.needsConfirmation(user: _newUser),
      act: (c) => c.confirmSignIn(),
      expect: () => const [
        RegisterState.submitting(),
        RegisterState.success(_newUser),
      ],
    );

    blocTest<RegisterCubit, RegisterState>(
      'cancelling drops the sign-in and never reports success',
      build: build,
      seed: () => const RegisterState.needsConfirmation(user: _newUser),
      act: (c) => c.cancelSignIn(),
      expect: () => const [RegisterState.initial()],
      verify: (_) {
        verify(() => cancel(any())).called(1);
        verifyNever(() => confirm(any()));
      },
    );
  });

  group('AuthCubit', () {
    blocTest<AuthCubit, AuthState>(
      'an ended session is signedOut, not unauthenticated',
      build: () {
        final stream = _MockStreamAuthStatus();
        final logoutPurchases = _MockLogoutPurchases();
        final userContext = _MockUserContext();
        when(() => stream(any()))
            .thenAnswer((_) => Stream.value(AuthStatus.signedOut));
        when(() => logoutPurchases(any()))
            .thenAnswer((_) async => const Right(unit));
        when(() => userContext.clearUserContext())
            .thenAnswer((_) async => true);
        return AuthCubit(
          stream,
          _MockGetLoggedInUser(),
          _MockLogout(),
          _MockDeleteAccount(),
          userContext,
          _MockIdentifyPurchases(),
          logoutPurchases,
        );
      },
      act: (c) => c.listenToAuthStatus(),
      wait: const Duration(milliseconds: 50),
      expect: () => const [AuthState.signedOut()],
    );
  });
}
