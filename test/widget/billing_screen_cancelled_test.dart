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
import 'package:trakli/core/constants/plan_constants.dart';
import 'package:trakli/domain/entities/billing_status_entity.dart';
import 'package:trakli/gen/translations/codegen_loader.g.dart';
import 'package:trakli/presentation/billing/billing_screen.dart';
import 'package:trakli/presentation/billing/cubit/billing_cubit.dart';
import 'package:trakli/presentation/category/cubit/category_cubit.dart';
import 'package:trakli/presentation/utils/theme.dart';
import 'package:trakli/presentation/wallets/cubit/wallet_cubit.dart';

class _MockBillingCubit extends MockCubit<BillingState>
    implements BillingCubit {}

class _MockWalletCubit extends MockCubit<WalletState> implements WalletCubit {}

class _MockCategoryCubit extends MockCubit<CategoryState>
    implements CategoryCubit {}

/// A cancelled store subscription keeps paid_access true until paid_through.
/// The user has to see that it is cancelled, or they will think the
/// cancellation did not register and try again.
void main() {
  late _MockBillingCubit billing;
  late _MockWalletCubit wallets;
  late _MockCategoryCubit categories;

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
    wallets = _MockWalletCubit();
    categories = _MockCategoryCubit();
    when(() => billing.load()).thenAnswer((_) async {});
    when(() => wallets.state).thenReturn(WalletState.initial());
    when(() => categories.state).thenReturn(CategoryState.initial());
  });

  BillingStatusEntity status({
    required bool paidAccess,
    required String status,
    DateTime? paidThrough,
  }) =>
      BillingStatusEntity(
        paidAccess: paidAccess,
        hasBillingAccount: true,
        status: status,
        paidThrough: paidThrough,
        limits: const BillingLimitsEntity(),
        aiUsage: const AiUsageEntity(used: 0, allowance: 0, remaining: 0),
      );

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<BillingCubit>.value(value: billing),
          BlocProvider<WalletCubit>.value(value: wallets),
          BlocProvider<CategoryCubit>.value(value: categories),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('en'),
            theme: AppTheme.lightTheme,
            home: const BillingScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a cancelled subscription reads Premium until that date, not Renews',
      (tester) async {
    final endsAt = DateTime.utc(2027, 1, 16, 2, 12);
    when(() => billing.state).thenReturn(
      BillingState.initial().copyWith(
        status: status(
          paidAccess: true,
          status: BillingStatuses.canceled,
          paidThrough: endsAt,
        ),
      ),
    );

    await pumpScreen(tester);

    expect(find.text(LocaleKeys.paidAccessCancelled.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.paidAccessActive.tr()), findsNothing);
    // The date line says Premium until X, not Renews X.
    expect(find.textContaining('Premium until'), findsOneWidget);
    expect(find.textContaining('Renews'), findsNothing);
  });

  testWidgets('an active subscription still reads Renews and Premium active',
      (tester) async {
    final renewsAt = DateTime.utc(2027, 1, 16, 2, 12);
    when(() => billing.state).thenReturn(
      BillingState.initial().copyWith(
        status: status(
          paidAccess: true,
          status: BillingStatuses.active,
          paidThrough: renewsAt,
        ),
      ),
    );

    await pumpScreen(tester);

    expect(find.text(LocaleKeys.paidAccessActive.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.paidAccessCancelled.tr()), findsNothing);
    expect(find.textContaining('Renews'), findsOneWidget);
    expect(find.textContaining('Premium until'), findsNothing);
  });
}
