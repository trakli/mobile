// Reaches into easy_localization's `src` on purpose: the public
// EasyLocalization widget loads its JSON from assets asynchronously, which a
// widget test cannot drive, so the screen would render blank.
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
import 'package:trakli/domain/entities/subscription_entity.dart';
import 'package:trakli/domain/entities/user_entity.dart';
import 'package:trakli/gen/translations/codegen_loader.g.dart';
import 'package:trakli/presentation/auth/cubits/auth/auth_cubit.dart';
import 'package:trakli/presentation/billing/cubit/billing_cubit.dart';
import 'package:trakli/presentation/plans/cubit/plans_cubit.dart';
import 'package:trakli/presentation/plans/plans_screen.dart';
import 'package:trakli/presentation/utils/theme.dart';

class _MockBillingCubit extends MockCubit<BillingState>
    implements BillingCubit {}

class _MockPlansCubit extends MockCubit<PlansState> implements PlansCubit {}

class _MockAuthCubit extends MockCubit<AuthState> implements AuthCubit {}

/// A purchase belongs to an account, so the paywall shows the whole offer to
/// a signed-out visitor but sends them to sign in before the transaction.
void main() {
  late _MockBillingCubit billing;
  late _MockPlansCubit plans;
  late _MockAuthCubit auth;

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
    billing = _MockBillingCubit();
    plans = _MockPlansCubit();
    auth = _MockAuthCubit();

    when(() => billing.state).thenReturn(
      BillingState.initial().copyWith(
        monthlyPrice: '\$4.99',
        yearlyPrice: '\$49.99',
        currencyCode: 'USD',
      ),
    );
    when(() => billing.loadOfferingPrices()).thenAnswer((_) async {});
    when(() => plans.state).thenReturn(
      PlansState.initial().copyWith(
        subscription: const SubscriptionEntity(
          overview: OverviewEntity(
            title: 'Upgrade to Premium',
            description: 'Unlock powerful tools.',
          ),
          region: 'us',
          currency: 'USD',
          freePlanEnabled: true,
          plans: [
            PlanEntity(
              id: 'monthly',
              name: 'Monthly',
              interval: 'month',
              features: ['Unlimited wallets'],
              cta: CtaEntity(text: 'Upgrade', buttonText: 'Get started'),
              price: 0,
              priceFormatted: '',
            ),
            PlanEntity(
              id: 'yearly',
              name: 'Yearly',
              interval: 'year',
              features: ['Unlimited wallets'],
              cta: CtaEntity(text: 'Upgrade', buttonText: 'Get started'),
              price: 0,
              priceFormatted: '',
            ),
          ],
        ),
      ),
    );
  });

  Future<void> pumpPaywall(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<BillingCubit>.value(value: billing),
          BlocProvider<PlansCubit>.value(value: plans),
          BlocProvider<AuthCubit>.value(value: auth),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('en'),
            theme: AppTheme.lightTheme,
            home: const PlansScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a signed-out visitor is offered sign-in, not the purchase',
      (tester) async {
    when(() => auth.state).thenReturn(const AuthState.unauthenticated());

    await pumpPaywall(tester);

    expect(
      find.text(LocaleKeys.plansSignInToSubscribe.tr()),
      findsOneWidget,
    );
    expect(find.text(LocaleKeys.plansSignInReturnHint.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.plansStartPremium.tr()), findsNothing);
    // The offer itself is not withheld: the price is still on the bar.
    expect(find.textContaining('\$49.99'), findsWidgets);
  });

  testWidgets('a signed-in account is offered the purchase', (tester) async {
    when(() => auth.state).thenReturn(
      const AuthState.authenticated(
        UserEntity(id: 1, firstName: 'Ada', email: 'ada@example.com'),
      ),
    );

    await pumpPaywall(tester);

    expect(find.text(LocaleKeys.plansStartPremium.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.plansSignInToSubscribe.tr()), findsNothing);
    expect(find.text(LocaleKeys.plansSignInReturnHint.tr()), findsNothing);
  });
}
