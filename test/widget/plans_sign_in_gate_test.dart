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
import 'package:trakli/domain/entities/billing_status_entity.dart';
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

  testWidgets('refuses an IAP when the subscription was not bought here',
      (tester) async {
    when(() => auth.state).thenReturn(
      const AuthState.authenticated(
        UserEntity(id: 1, firstName: 'Ada', email: 'ada@example.com'),
      ),
    );
    // Paid, but the store cannot name the plan — the subscription came from
    // somewhere else (Stripe, typically).
    when(() => billing.state).thenReturn(
      BillingState.initial().copyWith(
        monthlyPrice: r'$4.99',
        yearlyPrice: r'$49.99',
        currencyCode: 'USD',
        status: const BillingStatusEntity(
          paidAccess: true,
          hasBillingAccount: true,
          status: 'active',
          limits: BillingLimitsEntity(),
          aiUsage: AiUsageEntity(used: 0, allowance: 0, remaining: 0),
        ),
        activePlanId: null,
      ),
    );

    await pumpPaywall(tester);

    expect(find.text(LocaleKeys.plansManagedElsewhere.tr()), findsOneWidget);
    // A hero note tells them where to make changes.
    expect(
      find.text(LocaleKeys.plansManagedElsewhereNote.tr()),
      findsOneWidget,
    );
    // The buttons that would double-charge are gone.
    expect(find.text(LocaleKeys.plansStartPremium.tr()), findsNothing);
    expect(
      find.textContaining(LocaleKeys.plansSwitchTo.tr(args: ['Monthly'])),
      findsNothing,
    );
  });

  testWidgets('marks a web subscriber\'s plan as current from the server',
      (tester) async {
    when(() => auth.state).thenReturn(
      const AuthState.authenticated(
        UserEntity(id: 1, firstName: 'Ada', email: 'ada@example.com'),
      ),
    );
    // Yearly through Stripe: the store knows nothing, the server names it.
    when(() => billing.state).thenReturn(
      BillingState.initial().copyWith(
        monthlyPrice: r'$4.99',
        yearlyPrice: r'$49.99',
        currencyCode: 'USD',
        status: const BillingStatusEntity(
          paidAccess: true,
          hasBillingAccount: true,
          status: 'active',
          plan: 'yearly',
          source: 'web',
          limits: BillingLimitsEntity(),
          aiUsage: AiUsageEntity(used: 0, allowance: 0, remaining: 0),
        ),
        activePlanId: null,
      ),
    );

    await pumpPaywall(tester);

    // The yearly card opens first and carries the current-plan chip...
    expect(find.text(LocaleKeys.paidAccessActive.tr()), findsOneWidget);
    // ...while the bar still refuses to sell anything, and says where to go.
    expect(find.text(LocaleKeys.plansManagedOnWeb.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.plansManagedOnWebNote.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.plansManagedElsewhere.tr()), findsNothing);
    expect(find.text(LocaleKeys.plansManagedElsewhereNote.tr()), findsNothing);
    expect(find.text(LocaleKeys.plansSwitchTo.tr(args: ['Monthly'])),
        findsNothing);
  });

  testWidgets('keeps the generic wording when another store holds the plan',
      (tester) async {
    when(() => auth.state).thenReturn(
      const AuthState.authenticated(
        UserEntity(id: 1, firstName: 'Ada', email: 'ada@example.com'),
      ),
    );
    // Bought through RevenueCat, but not on this store: "store" does not say
    // which one, so no place is named.
    when(() => billing.state).thenReturn(
      BillingState.initial().copyWith(
        monthlyPrice: r'$4.99',
        yearlyPrice: r'$49.99',
        currencyCode: 'USD',
        status: const BillingStatusEntity(
          paidAccess: true,
          hasBillingAccount: true,
          status: 'active',
          plan: 'yearly',
          source: 'store',
          limits: BillingLimitsEntity(),
          aiUsage: AiUsageEntity(used: 0, allowance: 0, remaining: 0),
        ),
        activePlanId: null,
      ),
    );

    await pumpPaywall(tester);

    expect(find.text(LocaleKeys.plansManagedElsewhere.tr()), findsOneWidget);
    expect(
      find.text(LocaleKeys.plansManagedElsewhereNote.tr()),
      findsOneWidget,
    );
    expect(find.text(LocaleKeys.plansManagedOnWeb.tr()), findsNothing);
  });

  testWidgets('offers a plan switch when the store names the active plan',
      (tester) async {
    when(() => auth.state).thenReturn(
      const AuthState.authenticated(
        UserEntity(id: 1, firstName: 'Ada', email: 'ada@example.com'),
      ),
    );
    // Store-paid for monthly, looking at the yearly card: the switch is the
    // right CTA, not Managed elsewhere.
    when(() => billing.state).thenReturn(
      BillingState.initial().copyWith(
        monthlyPrice: r'$4.99',
        yearlyPrice: r'$49.99',
        currencyCode: 'USD',
        status: const BillingStatusEntity(
          paidAccess: true,
          hasBillingAccount: false,
          status: 'active',
          limits: BillingLimitsEntity(),
          aiUsage: AiUsageEntity(used: 0, allowance: 0, remaining: 0),
        ),
        activePlanId: 'monthly',
      ),
    );

    await pumpPaywall(tester);

    expect(find.text(LocaleKeys.plansManagedElsewhere.tr()), findsNothing);
  });
}
