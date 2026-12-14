// Reaches into easy_localization's `src` on purpose: the public
// EasyLocalization widget loads its JSON from assets asynchronously, which a
// widget test cannot drive, so every screen would shoot blank. Loading the
// strings into the singleton directly is the only synchronous way in.
// ignore_for_file: implementation_imports
@Tags(['golden'])
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:currency_picker/currency_picker.dart';
import 'package:easy_localization/src/localization.dart';
import 'package:easy_localization/src/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trakli/core/constants/config_constants.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/data/datasources/auth/preference_manager.dart';
import 'package:trakli/di/injection.dart';
import 'package:trakli/domain/entities/billing_status_entity.dart';
import 'package:trakli/domain/entities/category_entity.dart';
import 'package:trakli/domain/entities/config_entity.dart';
import 'package:trakli/domain/entities/subscription_entity.dart';
import 'package:trakli/domain/entities/transaction_complete_entity.dart';
import 'package:trakli/domain/entities/user_entity.dart';
import 'package:trakli/domain/entities/wallet_entity.dart';
import 'package:trakli/domain/usecases/auth/is_welcome_offer_seen.dart';
import 'package:trakli/domain/usecases/auth/mark_welcome_offer_seen.dart';
import 'package:trakli/presentation/auth/cubits/auth/auth_cubit.dart';
import 'package:trakli/presentation/billing/billing_screen.dart';
import 'package:trakli/presentation/billing/cubit/billing_cubit.dart';
import 'package:trakli/presentation/billing/plan_gate.dart';
import 'package:trakli/presentation/billing/widgets/upgrade_sheet.dart';
import 'package:trakli/presentation/category/cubit/category_cubit.dart';
import 'package:trakli/presentation/config/cubit/config_cubit.dart';
import 'package:trakli/presentation/currency/cubit/currency_cubit.dart';
import 'package:trakli/presentation/plans/cubit/plans_cubit.dart';
import 'package:trakli/presentation/plans/plans_screen.dart';
import 'package:trakli/presentation/transactions/cubit/transaction_cubit.dart';
import 'package:trakli/presentation/utils/enums.dart';
import 'package:trakli/presentation/utils/theme.dart';
import 'package:trakli/presentation/wallets/cubit/wallet_cubit.dart';
import 'package:trakli/presentation/wallets/wallet_screen.dart';

/// Renders the premium surfaces at phone size in both themes and writes them
/// to `test/golden/shots/`. Run with:
///
///   fvm flutter test --update-goldens --tags golden --run-skipped test/golden
///
/// It exists to review the design, not to assert pixels — it is tagged so the
/// normal `flutter test` run skips it.
class _FakePreferenceManager extends Mock implements PreferenceManager {}

class _MockMarkWelcomeOfferSeen extends Mock implements MarkWelcomeOfferSeen {}

class _MockIsWelcomeOfferSeen extends Mock implements IsWelcomeOfferSeen {}

class _MockBillingCubit extends MockCubit<BillingState>
    implements BillingCubit {}

class _MockAuthCubit extends MockCubit<AuthState> implements AuthCubit {}

class _MockPlansCubit extends MockCubit<PlansState> implements PlansCubit {}

class _MockWalletCubit extends MockCubit<WalletState> implements WalletCubit {}

class _MockCategoryCubit extends MockCubit<CategoryState>
    implements CategoryCubit {}

class _MockTransactionCubit extends MockCubit<TransactionState>
    implements TransactionCubit {}

class _MockConfigCubit extends MockCubit<ConfigState> implements ConfigCubit {}

class _MockCurrencyCubit extends MockCubit<CurrencyState>
    implements CurrencyCubit {}

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    loader.addFont(
      File(path).readAsBytes().then((b) => ByteData.view(b.buffer)),
    );
  }
  await loader.load();
}

Future<void> _loadBundledFont(String family, String assetKey) async {
  final loader = FontLoader(family)..addFont(rootBundle.load(assetKey));
  await loader.load();
}

void main() {
  late _MockBillingCubit billing;
  late _MockAuthCubit auth;
  late _MockPlansCubit plans;
  late _MockWalletCubit wallets;
  late _MockCategoryCubit categories;
  late _MockTransactionCubit transactions;
  late _MockConfigCubit configs;
  late _MockCurrencyCubit currency;

  final now = DateTime(2026, 12, 3);

  const freeLimits = BillingLimitsEntity(
    wallets: 3,
    categories: 10,
    bankConnections: 1,
  );

  const freeStatus = BillingStatusEntity(
    paidAccess: false,
    hasBillingAccount: false,
    status: 'free',
    limits: freeLimits,
    aiUsage: AiUsageEntity(used: 14, allowance: 20, remaining: 6),
  );

  final premiumStatus = BillingStatusEntity(
    paidAccess: true,
    hasBillingAccount: true,
    status: 'active',
    paidThrough: DateTime(2027, 1, 12),
    manageUrl: 'https://play.google.com/store/account/subscriptions',
    limits: const BillingLimitsEntity(),
    aiUsage: const AiUsageEntity(used: 82, allowance: 500, remaining: 418),
  );

  BillingState billingState({
    required BillingStatusEntity? status,
    bool offeringsUnavailable = false,
  }) =>
      BillingState.initial().copyWith(
        status: status,
        monthlyPrice: '\$4.99',
        yearlyPrice: '\$49.99',
        // What those two prices actually work out to, so the badge in the
        // shot is the one the store would produce.
        yearlySavingsPercent: 17,
        yearlyPerMonthPrice: 49.99 / 12,
        currencyCode: 'USD',
        offeringsUnavailable: offeringsUnavailable,
      );

  WalletEntity wallet(String id, String name, WalletType type, String code) =>
      WalletEntity(
        clientId: id,
        type: type,
        name: name,
        balance: 0,
        currencyCode: code,
        createdAt: now,
        updatedAt: now,
      );

  final threeWallets = [
    wallet('w-1', 'Main account', WalletType.bank, 'USD'),
    wallet('w-2', 'Cash', WalletType.cash, 'USD'),
    wallet('w-3', 'Mobile Money', WalletType.mobile, 'USD'),
  ];

  final tenCategories = [
    for (var i = 0; i < 10; i++)
      CategoryEntity(
        clientId: 'c-$i',
        type: TransactionType.expense,
        name: 'Category $i',
        createdAt: now,
      ),
  ];

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    registerFallbackValue(NoParams());
    final prefs = _FakePreferenceManager();
    when(() => prefs.getBool(any())).thenReturn(false);
    when(() => prefs.setBool(any(), any())).thenAnswer((_) async => true);
    if (!getIt.isRegistered<PreferenceManager>()) {
      getIt.registerSingleton<PreferenceManager>(prefs);
    }
    // The welcome offer resolves these from getIt as it opens, to record
    // that it has been shown. Without them the screen throws in initState.
    if (!getIt.isRegistered<MarkWelcomeOfferSeen>()) {
      final mark = _MockMarkWelcomeOfferSeen();
      when(() => mark(any())).thenAnswer((_) async => const Right(unit));
      getIt.registerSingleton<MarkWelcomeOfferSeen>(mark);
    }
    if (!getIt.isRegistered<IsWelcomeOfferSeen>()) {
      final seen = _MockIsWelcomeOfferSeen();
      when(() => seen(any())).thenAnswer((_) async => const Right(false));
      getIt.registerSingleton<IsWelcomeOfferSeen>(seen);
    }
    // Load the real English strings into easy_localization's singleton.
    // The EasyLocalization widget reads assets asynchronously, which a
    // widget test cannot drive, so the screens would render blank.
    final strings = jsonDecode(
      await File('assets/translations/en.json').readAsString(),
    ) as Map<String, dynamic>;
    Localization.load(
      const Locale('en'),
      translations: Translations(strings),
      fallbackTranslations: Translations(strings),
    );
    await _loadFont('Geist', [
      'assets/fonts/Geist-Regular.ttf',
      'assets/fonts/Geist-Medium.ttf',
      'assets/fonts/Geist-SemiBold.ttf',
      'assets/fonts/Geist-Bold.ttf',
      'assets/fonts/Geist-ExtraBold.ttf',
    ]);
    await _loadFont('GeistMono', [
      'assets/fonts/GeistMono-Regular.ttf',
      'assets/fonts/GeistMono-Medium.ttf',
      'assets/fonts/GeistMono-SemiBold.ttf',
      'assets/fonts/GeistMono-Bold.ttf',
    ]);
    await _loadFont('BricolageGrotesque', [
      'assets/fonts/BricolageGrotesque.ttf',
    ]);
    await _loadBundledFont(
      'packages/lucide_icons_flutter/Lucide',
      'packages/lucide_icons_flutter/assets/lucide.ttf',
    );
  });

  setUp(() {
    billing = _MockBillingCubit();
    auth = _MockAuthCubit();
    // Shot as a signed-in account: the paywall's purchase bar offers the
    // sale, not the sign-in gate a visitor would get.
    when(() => auth.state).thenReturn(
      const AuthState.authenticated(
        UserEntity(id: 1, firstName: 'Ada', email: 'ada@example.com'),
      ),
    );
    plans = _MockPlansCubit();
    wallets = _MockWalletCubit();
    categories = _MockCategoryCubit();
    transactions = _MockTransactionCubit();
    configs = _MockConfigCubit();
    currency = _MockCurrencyCubit();

    when(() => billing.state).thenReturn(billingState(status: freeStatus));
    when(() => billing.load()).thenAnswer((_) async {});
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
              features: ['Unlimited wallets', 'AI tokens'],
              cta: CtaEntity(text: 'Upgrade', buttonText: 'Get started'),
              price: 0,
              priceFormatted: '',
            ),
            PlanEntity(
              id: 'yearly',
              name: 'Yearly',
              interval: 'year',
              features: ['Unlimited wallets', 'AI tokens'],
              cta: CtaEntity(text: 'Upgrade', buttonText: 'Get started'),
              price: 0,
              priceFormatted: '',
            ),
          ],
        ),
      ),
    );
    when(() => wallets.state)
        .thenReturn(WalletState.initial().copyWith(wallets: threeWallets));
    when(() => categories.state).thenReturn(
      CategoryState.initial().copyWith(categories: tenCategories),
    );
    when(() => transactions.state).thenReturn(
      TransactionState.initial()
          .copyWith(transactions: <TransactionCompleteEntity>[]),
    );
    when(() => configs.state).thenReturn(
      ConfigState.initial().copyWith(configs: [
        ConfigEntity(
          id: 1,
          userId: 1,
          key: ConfigConstants.defaultWallet,
          type: ConfigType.string,
          value: 'w-1',
          createdAt: now,
          updatedAt: now,
        ),
      ]),
    );
    when(() => currency.state).thenReturn(
      CurrencyState.loaded(
        Currency(
          code: 'USD',
          name: 'US Dollar',
          symbol: '\$',
          flag: 'USD',
          number: 840,
          decimalDigits: 2,
          namePlural: 'US dollars',
          symbolOnLeft: true,
          decimalSeparator: '.',
          thousandsSeparator: ',',
          spaceBetweenAmountAndSymbol: false,
        ),
      ),
    );
  });

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    required Brightness brightness,
    double height = 844,
  }) async {
    tester.view.physicalSize = Size(390, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<BillingCubit>.value(value: billing),
          BlocProvider<AuthCubit>.value(value: auth),
          BlocProvider<PlansCubit>.value(value: plans),
          BlocProvider<WalletCubit>.value(value: wallets),
          BlocProvider<CategoryCubit>.value(value: categories),
          BlocProvider<TransactionCubit>.value(value: transactions),
          BlocProvider<ConfigCubit>.value(value: configs),
          BlocProvider<CurrencyCubit>.value(value: currency),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('en'),
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: brightness == Brightness.dark
                ? ThemeMode.dark
                : ThemeMode.light,
            home: child,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> shoot(WidgetTester tester, String name) async {
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('shots/$name.png'),
    );
  }

  for (final brightness in [Brightness.light, Brightness.dark]) {
    final mode = brightness == Brightness.dark ? 'dark' : 'light';

    testWidgets('paywall · $mode', (tester) async {
      await pump(tester, const PlansScreen(), brightness: brightness);
      await shoot(tester, '1-paywall-$mode');
    });

    testWidgets('manage plan, premium · $mode', (tester) async {
      when(() => billing.state).thenReturn(billingState(status: premiumStatus));
      await pump(tester, const BillingScreen(), brightness: brightness);
      await shoot(tester, '2-manage-premium-$mode');
    });

    testWidgets('manage plan, free · $mode', (tester) async {
      await pump(tester, const BillingScreen(), brightness: brightness);
      await shoot(tester, '3-manage-free-$mode');
    });

    // The first-run offer is the same paywall, entered with onDone: the
    // header offers Skip instead of a close button.
    testWidgets('first-run offer · $mode', (tester) async {
      await pump(
        tester,
        PlansScreen(onDone: (_) {}),
        brightness: brightness,
      );
      await shoot(tester, '4-first-run-offer-$mode');
    });

    testWidgets('wallets at limit · $mode', (tester) async {
      await pump(tester, const WalletScreen(), brightness: brightness);
      await shoot(tester, '5-wallets-gated-$mode');
    });

    testWidgets('upgrade sheet · $mode', (tester) async {
      late BuildContext sheetHost;
      await pump(
        tester,
        Builder(
          builder: (context) {
            sheetHost = context;
            return const WalletScreen();
          },
        ),
        brightness: brightness,
      );
      unawaited(
        showUpgradeSheet(
          sheetHost,
          feature: PremiumFeature.wallets,
          used: 3,
          limit: 3,
        ),
      );
      await tester.pumpAndSettle();
      await shoot(tester, '6-upgrade-sheet-$mode');
    });
  }
}
