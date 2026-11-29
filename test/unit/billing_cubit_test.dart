import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/domain/entities/billing_status_entity.dart';
import 'package:trakli/domain/entities/store_offering_prices.dart';
import 'package:trakli/domain/usecases/billing/create_checkout_usecase.dart';
import 'package:trakli/domain/usecases/billing/create_portal_usecase.dart';
import 'package:trakli/domain/usecases/billing/get_billing_status_usecase.dart';
import 'package:trakli/domain/usecases/billing/get_offering_prices_usecase.dart';
import 'package:trakli/domain/usecases/billing/has_premium_entitlement_usecase.dart';
import 'package:trakli/domain/usecases/billing/purchase_plan_usecase.dart';
import 'package:trakli/domain/usecases/billing/restore_purchases_usecase.dart';
import 'package:trakli/presentation/billing/cubit/billing_cubit.dart';

class _MockGetStatus extends Mock implements GetBillingStatusUseCase {}

class _MockCreateCheckout extends Mock implements CreateCheckoutUseCase {}

class _MockCreatePortal extends Mock implements CreatePortalUseCase {}

class _MockPurchasePlan extends Mock implements PurchasePlanUseCase {}

class _MockRestorePurchases extends Mock implements RestorePurchasesUseCase {}

class _MockHasPremium extends Mock implements HasPremiumEntitlementUseCase {}

class _MockGetOfferingPrices extends Mock implements GetOfferingPricesUseCase {}

BillingStatusEntity _status({
  bool paidAccess = false,
  String status = 'free',
}) {
  return BillingStatusEntity(
    paidAccess: paidAccess,
    hasBillingAccount: false,
    status: status,
    limits: const BillingLimitsEntity(wallets: 2, categories: 5),
    aiUsage: const AiUsageEntity(used: 0, allowance: 0, remaining: 0),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  EasyLocalization.logger.enableBuildModes = [];

  late _MockGetStatus getStatus;
  late _MockCreateCheckout createCheckout;
  late _MockCreatePortal createPortal;
  late _MockPurchasePlan purchasePlan;
  late _MockRestorePurchases restorePurchases;
  late _MockHasPremium hasPremium;
  late _MockGetOfferingPrices getOfferingPrices;

  setUpAll(() {
    registerFallbackValue(NoParams());
    registerFallbackValue(PurchasePlanUseCaseParams(plan: 'monthly'));
    registerFallbackValue(
      CreateCheckoutUseCaseParams(plan: 'monthly', region: 'us'),
    );
  });

  setUp(() {
    getStatus = _MockGetStatus();
    createCheckout = _MockCreateCheckout();
    createPortal = _MockCreatePortal();
    purchasePlan = _MockPurchasePlan();
    restorePurchases = _MockRestorePurchases();
    hasPremium = _MockHasPremium();
    getOfferingPrices = _MockGetOfferingPrices();

    when(() => getStatus(any())).thenAnswer((_) async => Right(_status()));
    when(() => hasPremium(any())).thenAnswer((_) async => const Right(false));
  });

  BillingCubit buildCubit() => BillingCubit(
        getStatus,
        createCheckout,
        createPortal,
        purchasePlan,
        restorePurchases,
        hasPremium,
        getOfferingPrices,
      );

  group('load', () {
    test('surfaces the server status when the store reports no entitlement',
        () async {
      when(() => getStatus(any()))
          .thenAnswer((_) async => Right(_status(paidAccess: true, status: 'active')));

      final cubit = buildCubit();
      await cubit.load();

      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.status!.paidAccess, isTrue);
      expect(cubit.state.status!.status, 'active');
      expect(cubit.state.failure.hasError, isFalse);
    });

    test('promotes a store entitlement the server has not caught up on',
        () async {
      // The store says premium, the server still says free: the user paid
      // through the store and must not be locked out while the webhook lands.
      when(() => hasPremium(any())).thenAnswer((_) async => const Right(true));

      final cubit = buildCubit();
      await cubit.load();

      expect(cubit.state.status!.paidAccess, isTrue);
      expect(cubit.state.status!.status, 'active');
    });

    test('leaves an already-paid server status untouched', () async {
      when(() => getStatus(any())).thenAnswer(
        (_) async => Right(_status(paidAccess: true, status: 'trialing')),
      );
      when(() => hasPremium(any())).thenAnswer((_) async => const Right(true));

      final cubit = buildCubit();
      await cubit.load();

      expect(cubit.state.status!.status, 'trialing');
    });

    test('a failing store lookup does not block the server status', () async {
      when(() => hasPremium(any()))
          .thenAnswer((_) async => const Left(Failure.networkError()));
      when(() => getStatus(any())).thenAnswer(
        (_) async => Right(_status(paidAccess: true, status: 'active')),
      );

      final cubit = buildCubit();
      await cubit.load();

      expect(cubit.state.status!.paidAccess, isTrue);
      expect(cubit.state.failure.hasError, isFalse);
    });

    test('stores a status failure instead of throwing', () async {
      when(() => getStatus(any()))
          .thenAnswer((_) async => const Left(Failure.networkError()));

      final cubit = buildCubit();
      await cubit.load();

      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.failure.hasError, isTrue);
      expect(cubit.state.status, isNull);
    });
  });

  group('purchasePlan', () {
    test('marks the purchase complete and refreshes status', () async {
      when(() => purchasePlan(any())).thenAnswer((_) async => const Right(true));

      final cubit = buildCubit();
      await cubit.purchasePlan(plan: 'yearly');

      expect(cubit.state.isPurchasing, isFalse);
      expect(cubit.state.purchaseCompleted, isTrue);
      verify(() => getStatus(any())).called(1);
      final params =
          verify(() => purchasePlan(captureAny())).captured.single
              as PurchasePlanUseCaseParams;
      expect(params.plan, 'yearly');
    });

    test('does not claim success when the entitlement is still inactive',
        () async {
      when(() => purchasePlan(any()))
          .thenAnswer((_) async => const Right(false));

      final cubit = buildCubit();
      await cubit.purchasePlan(plan: 'monthly');

      expect(cubit.state.purchaseCompleted, isFalse);
      expect(cubit.state.failure.hasError, isFalse);
    });

    test('reports a cancelled purchase as a failure and clears the spinner',
        () async {
      when(() => purchasePlan(any()))
          .thenAnswer((_) async => const Left(Failure.cancel()));

      final cubit = buildCubit();
      await cubit.purchasePlan(plan: 'monthly');

      expect(cubit.state.isPurchasing, isFalse);
      expect(cubit.state.purchaseCompleted, isFalse);
      expect(cubit.state.failure, const Failure.cancel());
      verifyNever(() => getStatus(any()));
    });

    test('clears a previous failure when a new purchase starts', () async {
      when(() => purchasePlan(any()))
          .thenAnswer((_) async => const Left(Failure.cancel()));
      final cubit = buildCubit();
      await cubit.purchasePlan(plan: 'monthly');
      expect(cubit.state.failure.hasError, isTrue);

      when(() => purchasePlan(any())).thenAnswer((_) async => const Right(true));
      await cubit.purchasePlan(plan: 'monthly');

      expect(cubit.state.failure.hasError, isFalse);
      expect(cubit.state.purchaseCompleted, isTrue);
    });
  });

  group('restorePurchases', () {
    test('refreshes status after a successful restore', () async {
      when(() => restorePurchases(any()))
          .thenAnswer((_) async => const Right(true));

      final cubit = buildCubit();
      await cubit.restorePurchases();

      expect(cubit.state.isPurchasing, isFalse);
      verify(() => getStatus(any())).called(1);
    });

    test('keeps the failure in state when restoring fails', () async {
      when(() => restorePurchases(any()))
          .thenAnswer((_) async => const Left(Failure.networkError()));

      final cubit = buildCubit();
      await cubit.restorePurchases();

      expect(cubit.state.isPurchasing, isFalse);
      expect(cubit.state.failure, const Failure.networkError());
      verifyNever(() => getStatus(any()));
    });
  });

  group('loadOfferingPrices', () {
    test('exposes the localized store prices', () async {
      when(() => getOfferingPrices(any())).thenAnswer(
        (_) async => const Right(
          StoreOfferingPrices(
            monthlyPriceString: r'$4.99',
            yearlyPriceString: r'$49.99',
          ),
        ),
      );

      final cubit = buildCubit();
      await cubit.loadOfferingPrices();

      expect(cubit.state.isLoadingOfferings, isFalse);
      expect(cubit.state.monthlyPrice, r'$4.99');
      expect(cubit.state.yearlyPrice, r'$49.99');
      expect(cubit.state.offeringsUnavailable, isFalse);
    });

    test('flags offerings unavailable instead of raising a snackbar failure',
        () async {
      when(() => getOfferingPrices(any()))
          .thenAnswer((_) async => const Left(Failure.notFound()));

      final cubit = buildCubit();
      await cubit.loadOfferingPrices();

      expect(cubit.state.offeringsUnavailable, isTrue);
      expect(cubit.state.monthlyPrice, isNull);
      expect(cubit.state.failure.hasError, isFalse);
    });

    test('treats an empty price set as unavailable', () async {
      when(() => getOfferingPrices(any()))
          .thenAnswer((_) async => const Right(StoreOfferingPrices()));

      final cubit = buildCubit();
      await cubit.loadOfferingPrices();

      expect(cubit.state.offeringsUnavailable, isTrue);
    });

    test('clears stale prices when a reload fails', () async {
      when(() => getOfferingPrices(any())).thenAnswer(
        (_) async =>
            const Right(StoreOfferingPrices(monthlyPriceString: r'$4.99')),
      );
      final cubit = buildCubit();
      await cubit.loadOfferingPrices();
      expect(cubit.state.monthlyPrice, r'$4.99');

      when(() => getOfferingPrices(any()))
          .thenAnswer((_) async => const Left(Failure.networkError()));
      await cubit.loadOfferingPrices();

      expect(cubit.state.monthlyPrice, isNull);
      expect(cubit.state.yearlyPrice, isNull);
      expect(cubit.state.offeringsUnavailable, isTrue);
    });
  });

  group('checkout redirect', () {
    test('hands the url to the UI and waits for the user to come back',
        () async {
      when(() => createCheckout(any()))
          .thenAnswer((_) async => const Right('https://checkout.test/s/1'));

      final cubit = buildCubit();
      await cubit.startCheckout(plan: 'monthly', region: 'eu');

      expect(cubit.state.isRedirecting, isFalse);
      expect(cubit.state.redirectUrl, 'https://checkout.test/s/1');
      expect(cubit.state.awaitingReturn, isTrue);

      final params = verify(() => createCheckout(captureAny())).captured.single
          as CreateCheckoutUseCaseParams;
      expect(params.plan, 'monthly');
      expect(params.region, 'eu');
    });

    test('redirectHandled clears the url so it is not launched twice', () async {
      when(() => createCheckout(any()))
          .thenAnswer((_) async => const Right('https://checkout.test/s/1'));

      final cubit = buildCubit();
      await cubit.startCheckout(plan: 'monthly', region: 'us');
      cubit.redirectHandled();

      expect(cubit.state.redirectUrl, isNull);
      expect(cubit.state.awaitingReturn, isTrue);
    });

    test('does not await a return when checkout fails', () async {
      when(() => createCheckout(any()))
          .thenAnswer((_) async => const Left(Failure.serverError('nope')));

      final cubit = buildCubit();
      await cubit.startCheckout(plan: 'monthly', region: 'us');

      expect(cubit.state.awaitingReturn, isFalse);
      expect(cubit.state.redirectUrl, isNull);
      expect(cubit.state.failure.hasError, isTrue);
    });

    test('openPortal exposes the portal url', () async {
      when(() => createPortal(any()))
          .thenAnswer((_) async => const Right('https://portal.test/p/1'));

      final cubit = buildCubit();
      await cubit.openPortal();

      expect(cubit.state.redirectUrl, 'https://portal.test/p/1');
      expect(cubit.state.awaitingReturn, isTrue);
    });
  });

  group('onAppResumed', () {
    test('refreshes status after returning from a redirect', () async {
      when(() => createPortal(any()))
          .thenAnswer((_) async => const Right('https://portal.test/p/1'));

      final cubit = buildCubit();
      await cubit.openPortal();
      await cubit.onAppResumed();

      // The webhook is the source of truth, so coming back must re-read status.
      verify(() => getStatus(any())).called(1);
      expect(cubit.state.awaitingReturn, isFalse);
    });

    test('does nothing when the user was never sent to a redirect', () async {
      final cubit = buildCubit();
      await cubit.onAppResumed();

      verifyNever(() => getStatus(any()));
    });

    test('only refreshes once per redirect', () async {
      when(() => createPortal(any()))
          .thenAnswer((_) async => const Right('https://portal.test/p/1'));

      final cubit = buildCubit();
      await cubit.openPortal();
      await cubit.onAppResumed();
      await cubit.onAppResumed();

      verify(() => getStatus(any())).called(1);
    });
  });
}
