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
import 'package:trakli/domain/usecases/billing/get_active_plan_usecase.dart';
import 'package:trakli/domain/usecases/billing/invalidate_purchases_cache_usecase.dart';
import 'package:trakli/domain/usecases/billing/get_billing_status_usecase.dart';
import 'package:trakli/domain/usecases/billing/get_offering_prices_usecase.dart';
import 'package:trakli/domain/usecases/billing/get_store_management_url_usecase.dart';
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

class _MockGetStoreManagementUrl extends Mock
    implements GetStoreManagementUrlUseCase {}

class _MockGetActivePlan extends Mock implements GetActivePlanUseCase {}

class _MockInvalidatePurchasesCache extends Mock
    implements InvalidatePurchasesCacheUseCase {}

BillingStatusEntity _status({
  bool paidAccess = false,
  String status = 'free',
  bool hasBillingAccount = false,
  String? manageUrl,
  String? plan,
  String? source,
}) {
  return BillingStatusEntity(
    paidAccess: paidAccess,
    hasBillingAccount: hasBillingAccount,
    status: status,
    manageUrl: manageUrl,
    plan: plan,
    source: source,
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
  late _MockGetStoreManagementUrl getStoreManagementUrl;
  late _MockGetActivePlan getActivePlan;
  late _MockInvalidatePurchasesCache invalidatePurchasesCache;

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
    getStoreManagementUrl = _MockGetStoreManagementUrl();
    getActivePlan = _MockGetActivePlan();
    invalidatePurchasesCache = _MockInvalidatePurchasesCache();

    when(() => getStatus(any())).thenAnswer((_) async => Right(_status()));
    when(() => hasPremium(any())).thenAnswer((_) async => const Right(false));
    when(() => getStoreManagementUrl(any()))
        .thenAnswer((_) async => const Right(null));
    when(() => getActivePlan(any())).thenAnswer((_) async => const Right(null));
    when(() => invalidatePurchasesCache(any()))
        .thenAnswer((_) async => const Right(unit));
  });

  BillingCubit buildCubit() => BillingCubit(
        getStatus,
        createCheckout,
        createPortal,
        purchasePlan,
        restorePurchases,
        hasPremium,
        getOfferingPrices,
        getStoreManagementUrl,
        getActivePlan,
        invalidatePurchasesCache,
      );

  group('load', () {
    test('surfaces the server status when the store reports no entitlement',
        () async {
      when(() => getStatus(any())).thenAnswer(
          (_) async => Right(_status(paidAccess: true, status: 'active')));

      final cubit = buildCubit();
      await cubit.load();

      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.status!.paidAccess, isTrue);
      expect(cubit.state.status!.status, 'active');
      expect(cubit.state.failure.hasError, isFalse);
    });

    test('records which plan the store says is held', () async {
      when(() => getActivePlan(any()))
          .thenAnswer((_) async => const Right('yearly'));

      final cubit = buildCubit();
      await cubit.load();

      expect(cubit.state.activePlanId, 'yearly');
    });

    test('claims no plan when the store cannot say which one is held',
        () async {
      // A promo or lifetime grant resolves to no package, and a failure here
      // must not be read as "on the plan in view".
      when(() => getActivePlan(any()))
          .thenAnswer((_) async => const Left(Failure.networkError()));

      final cubit = buildCubit();
      await cubit.load();

      expect(cubit.state.activePlanId, isNull);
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

    test('lifts the free caps along with a promoted store entitlement',
        () async {
      // The free limits arrive with the free status. Promoting paidAccess
      // without them left the usage panel counting a premium account against
      // two wallets and five categories.
      when(() => hasPremium(any())).thenAnswer((_) async => const Right(true));

      final cubit = buildCubit();
      await cubit.load();

      expect(cubit.state.status!.limits.wallets, isNull);
      expect(cubit.state.status!.limits.categories, isNull);
    });

    test('leaves the server\'s own caps alone when it already says paid',
        () async {
      // Only the optimistic bridge lifts limits; a paid server status is
      // authoritative about what the account may use.
      when(() => getStatus(any())).thenAnswer(
        (_) async => Right(_status(paidAccess: true, status: 'active')),
      );
      when(() => hasPremium(any())).thenAnswer((_) async => const Right(true));

      final cubit = buildCubit();
      await cubit.load();

      expect(cubit.state.status!.limits.wallets, 2);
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

    test('keeps store premium when billing status is unavailable', () async {
      when(() => getStatus(any()))
          .thenAnswer((_) async => const Left(Failure.notFound()));
      when(() => hasPremium(any())).thenAnswer((_) async => const Right(true));

      final cubit = buildCubit();
      await cubit.load();

      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.failure.hasError, isFalse);
      expect(cubit.state.status!.paidAccess, isTrue);
    });
  });

  group('server plan and source', () {
    test('are dropped when a store entitlement is promoted over them',
        () async {
      // The server still describes an old, lapsed web subscription while the
      // store already reports the new purchase.
      when(() => getStatus(any())).thenAnswer(
        (_) async => Right(_status(
          status: 'canceled',
          plan: 'monthly',
          source: 'web',
        )),
      );
      when(() => hasPremium(any())).thenAnswer((_) async => const Right(true));
      when(() => getActivePlan(any()))
          .thenAnswer((_) async => const Right('yearly'));

      final cubit = buildCubit();
      await cubit.load();

      expect(cubit.state.status!.paidAccess, isTrue);
      expect(cubit.state.status!.plan, isNull);
      expect(cubit.state.status!.source, isNull);
      expect(cubit.state.currentPlanId, 'yearly');
      expect(cubit.state.isManagedElsewhere, isFalse);
    });

    test('are kept when the server itself reports paid access', () async {
      when(() => getStatus(any())).thenAnswer(
        (_) async => Right(_status(
          paidAccess: true,
          status: 'active',
          plan: 'monthly',
          source: 'web',
        )),
      );

      final cubit = buildCubit();
      await cubit.load();

      expect(cubit.state.status!.plan, 'monthly');
      expect(cubit.state.status!.source, 'web');
    });
  });

  group('purchasePlan', () {
    test('marks the purchase complete and polls until server paid access',
        () async {
      when(() => purchasePlan(any()))
          .thenAnswer((_) async => const Right(true));
      when(() => getStatus(any())).thenAnswer(
        (_) async => Right(_status(paidAccess: true, status: 'active')),
      );

      final cubit = buildCubit();
      await cubit.purchasePlan(plan: 'yearly');

      expect(cubit.state.isPurchasing, isFalse);
      expect(cubit.state.purchaseCompleted, isTrue);
      expect(cubit.state.isSyncingStatus, isFalse);
      expect(cubit.state.status!.paidAccess, isTrue);
      verify(() => getStatus(any())).called(greaterThanOrEqualTo(1));
      final params = verify(() => purchasePlan(captureAny())).captured.single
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
      // Non-premium purchase falls back to a single load(), not the poll loop.
      verify(() => getStatus(any())).called(1);
    });

    test('treats a cancelled purchase as a quiet dismiss, not a failure',
        () async {
      when(() => purchasePlan(any()))
          .thenAnswer((_) async => const Left(Failure.cancel()));

      final cubit = buildCubit();
      await cubit.purchasePlan(plan: 'monthly');

      expect(cubit.state.isPurchasing, isFalse);
      expect(cubit.state.purchaseCompleted, isFalse);
      expect(cubit.state.failure.hasError, isFalse);
      verifyNever(() => getStatus(any()));
    });

    test('clears a previous failure when a new purchase starts', () async {
      when(() => purchasePlan(any()))
          .thenAnswer((_) async => const Left(Failure.networkError()));
      final cubit = buildCubit();
      await cubit.purchasePlan(plan: 'monthly');
      expect(cubit.state.failure.hasError, isTrue);

      when(() => purchasePlan(any()))
          .thenAnswer((_) async => const Right(true));
      when(() => getStatus(any())).thenAnswer(
        (_) async => Right(_status(paidAccess: true, status: 'active')),
      );
      await cubit.purchasePlan(plan: 'monthly');

      expect(cubit.state.failure.hasError, isFalse);
      expect(cubit.state.purchaseCompleted, isTrue);
    });
  });

  group('cache invalidation', () {
    test(
        'drops RevenueCat\'s cache before each status read, so a cancellation lands in the same session',
        () async {
      // Order matters: reading status first would miss a change that
      // happened since the last refresh, because RevenueCat caches
      // CustomerInfo and the server reads lean on it indirectly.
      final calls = <String>[];
      when(() => invalidatePurchasesCache(any())).thenAnswer((_) async {
        calls.add('invalidate');
        return const Right(unit);
      });
      when(() => getStatus(any())).thenAnswer((_) async {
        calls.add('getStatus');
        return Right(_status(paidAccess: false, status: 'free'));
      });

      final cubit = buildCubit();
      await cubit.load();

      expect(calls.first, 'invalidate');
      expect(calls, contains('getStatus'));
      expect(calls.indexOf('invalidate'), lessThan(calls.indexOf('getStatus')));
    });

    test('invalidates on every refreshUntilPaid attempt, not only the first',
        () async {
      when(() => invalidatePurchasesCache(any()))
          .thenAnswer((_) async => const Right(unit));
      when(() => getStatus(any())).thenAnswer(
        (_) async => Right(_status(paidAccess: false, status: 'free')),
      );

      final cubit = buildCubit();
      await cubit.refreshUntilPaid(
        maxAttempts: 3,
        delay: Duration.zero,
      );

      // Three attempts, each preceded by its own invalidation, plus the one
      // from the load() the test's setUp does not run — so at least three.
      verify(() => invalidatePurchasesCache(any()))
          .called(greaterThanOrEqualTo(3));
    });
  });

  group('restorePurchases', () {
    test('polls status after a successful restore', () async {
      when(() => restorePurchases(any()))
          .thenAnswer((_) async => const Right(true));
      when(() => getStatus(any())).thenAnswer(
        (_) async => Right(_status(paidAccess: true, status: 'active')),
      );

      final cubit = buildCubit();
      await cubit.restorePurchases();

      expect(cubit.state.isPurchasing, isFalse);
      expect(cubit.state.isSyncingStatus, isFalse);
      verify(() => getStatus(any())).called(greaterThanOrEqualTo(1));
    });

    test('reports that a restore found a purchase', () async {
      when(() => restorePurchases(any()))
          .thenAnswer((_) async => const Right(true));
      when(() => getStatus(any())).thenAnswer(
        (_) async => Right(_status(paidAccess: true, status: 'active')),
      );

      final cubit = buildCubit();
      await cubit.restorePurchases();

      expect(cubit.state.restoreOutcome, RestoreOutcome.restored);
    });

    test('reports that a restore found nothing, rather than saying nothing',
        () async {
      when(() => restorePurchases(any()))
          .thenAnswer((_) async => const Right(false));

      final cubit = buildCubit();
      await cubit.restorePurchases();

      expect(cubit.state.restoreOutcome, RestoreOutcome.nothingFound);
      // Nothing was restored, so there is no server state worth polling for.
      verifyNever(() => getStatus(any()));
    });

    test('clears the outcome once the UI has reported it', () async {
      when(() => restorePurchases(any()))
          .thenAnswer((_) async => const Right(false));

      final cubit = buildCubit();
      await cubit.restorePurchases();
      cubit.clearRestoreOutcome();

      expect(cubit.state.restoreOutcome, isNull);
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

    test('redirectHandled clears the url so it is not launched twice',
        () async {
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
    test('polls status after returning from a redirect', () async {
      when(() => createPortal(any()))
          .thenAnswer((_) async => const Right('https://portal.test/p/1'));
      when(() => getStatus(any())).thenAnswer(
        (_) async => Right(_status(paidAccess: true, status: 'active')),
      );

      final cubit = buildCubit();
      await cubit.openPortal();
      await cubit.onAppResumed();

      // The webhook is the source of truth, so coming back must re-read status.
      verify(() => getStatus(any())).called(greaterThanOrEqualTo(1));
      expect(cubit.state.awaitingReturn, isFalse);
      expect(cubit.state.isSyncingStatus, isFalse);
    });

    test('does nothing before any status has been read', () async {
      final cubit = buildCubit();
      await cubit.onAppResumed();

      verifyNever(() => getStatus(any()));
    });

    test('only refreshes once per redirect', () async {
      when(() => createPortal(any()))
          .thenAnswer((_) async => const Right('https://portal.test/p/1'));
      when(() => getStatus(any())).thenAnswer(
        (_) async => Right(_status(paidAccess: true, status: 'active')),
      );

      final cubit = buildCubit();
      await cubit.openPortal();
      await cubit.onAppResumed();
      clearInteractions(getStatus);
      await cubit.onAppResumed();

      verifyNever(() => getStatus(any()));
    });
  });

  group('onAppResumed without a redirect', () {
    // A store-side change (cancel, renew, expire) happens while Trakli is in
    // the background. Seed state directly: load() would start the throttle.
    BillingCubit seeded(BillingStatusEntity status) {
      final cubit = buildCubit();
      // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
      cubit.emit(cubit.state.copyWith(status: status));
      return cubit;
    }

    test('re-reads status so an expiry drops the account to free', () async {
      when(() => getStatus(any())).thenAnswer((_) async => Right(_status()));
      final cubit = seeded(_status(paidAccess: true, status: 'active'));
      final seen = <BillingState>[];
      final sub = cubit.stream.listen(seen.add);

      await cubit.onAppResumed();
      await sub.cancel();

      expect(cubit.state.status?.paidAccess, isFalse);
      expect(seen.any((s) => s.isLoading), isFalse);
      verifyInOrder([
        () => invalidatePurchasesCache(any()),
        () => getStatus(any()),
      ]);
    });

    test('keeps the last status and raises no failure when the read fails',
        () async {
      when(() => getStatus(any()))
          .thenAnswer((_) async => const Left(Failure.networkError()));
      final paid = _status(paidAccess: true, status: 'active');
      final cubit = seeded(paid);

      await cubit.onAppResumed();

      expect(cubit.state.status, paid);
      expect(cubit.state.failure, const Failure.none());
    });

    test('stays out of the way of a purchase in flight', () async {
      final cubit = seeded(_status(paidAccess: true, status: 'active'));
      // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
      cubit.emit(cubit.state.copyWith(isPurchasing: true));

      await cubit.onAppResumed();

      verifyNever(() => getStatus(any()));
    });

    test('reads at most once a minute across app switches', () async {
      final cubit = seeded(_status(paidAccess: true, status: 'active'));

      await cubit.onAppResumed();
      await cubit.onAppResumed();

      verify(() => getStatus(any())).called(1);
    });

    test('a read just made by load counts toward that minute', () async {
      final cubit = buildCubit();
      await cubit.load();
      clearInteractions(getStatus);

      await cubit.onAppResumed();

      verifyNever(() => getStatus(any()));
    });
  });

  group('refreshUntilPaid', () {
    test('stops polling once the server reports paid access', () async {
      var calls = 0;
      when(() => getStatus(any())).thenAnswer((_) async {
        calls++;
        if (calls < 3) return Right(_status());
        return Right(_status(paidAccess: true, status: 'active'));
      });
      when(() => hasPremium(any())).thenAnswer((_) async => const Right(true));

      final cubit = buildCubit();
      await cubit.refreshUntilPaid(delay: Duration.zero);

      expect(calls, 3);
      expect(cubit.state.isSyncingStatus, isFalse);
      expect(cubit.state.status!.paidAccess, isTrue);
      // Server truth wins — no optimistic merge once paidAccess is true.
      expect(cubit.state.status!.status, 'active');
    });

    test('clears the syncing flag after exhausting attempts', () async {
      when(() => getStatus(any())).thenAnswer((_) async => Right(_status()));
      when(() => hasPremium(any())).thenAnswer((_) async => const Right(true));

      final cubit = buildCubit();
      await cubit.refreshUntilPaid(maxAttempts: 2, delay: Duration.zero);

      expect(cubit.state.isSyncingStatus, isFalse);
      // Optimistic bridge while the webhook lags.
      expect(cubit.state.status!.paidAccess, isTrue);
      verify(() => getStatus(any())).called(2);
    });

    test(
        'does not raise a failure when status polling fails but store is premium',
        () async {
      when(() => getStatus(any()))
          .thenAnswer((_) async => const Left(Failure.notFound()));
      when(() => hasPremium(any())).thenAnswer((_) async => const Right(true));

      final cubit = buildCubit();
      await cubit.refreshUntilPaid(maxAttempts: 2, delay: Duration.zero);

      expect(cubit.state.isSyncingStatus, isFalse);
      expect(cubit.state.failure.hasError, isFalse);
      expect(cubit.state.status!.paidAccess, isTrue);
    });
  });

  group('openManage', () {
    test('prefers the SDK management URL over the Stripe portal', () async {
      when(() => getStatus(any())).thenAnswer(
        (_) async => Right(_status(
          paidAccess: true,
          status: 'active',
          hasBillingAccount: true,
        )),
      );
      when(() => getStoreManagementUrl(any())).thenAnswer(
        (_) async =>
            const Right('https://play.google.com/store/account/subscriptions'),
      );

      final cubit = buildCubit();
      await cubit.load();
      await cubit.openManage();

      expect(
        cubit.state.redirectUrl,
        'https://play.google.com/store/account/subscriptions',
      );
      expect(
        cubit.state.status!.manageUrl,
        'https://play.google.com/store/account/subscriptions',
      );
      verifyNever(() => createPortal(any()));
    });

    test('falls back to server manage_url when the SDK has none', () async {
      when(() => getStatus(any())).thenAnswer(
        (_) async => Right(_status(
          paidAccess: true,
          status: 'active',
          hasBillingAccount: true,
          manageUrl: 'https://apps.apple.com/account/subscriptions',
        )),
      );

      final cubit = buildCubit();
      await cubit.load();
      await cubit.openManage();

      expect(
        cubit.state.redirectUrl,
        'https://apps.apple.com/account/subscriptions',
      );
      verifyNever(() => createPortal(any()));
    });

    test('falls back to the Stripe portal when manage_url is absent', () async {
      when(() => getStatus(any())).thenAnswer(
        (_) async => Right(_status(
          paidAccess: true,
          status: 'active',
          hasBillingAccount: true,
        )),
      );
      when(() => createPortal(any()))
          .thenAnswer((_) async => const Right('https://portal.test/p/1'));

      final cubit = buildCubit();
      await cubit.load();
      await cubit.openManage();

      expect(cubit.state.redirectUrl, 'https://portal.test/p/1');
      // The portal can take a payment, so its return still polls.
      expect(cubit.state.awaitingReturn, isTrue);
      verify(() => createPortal(any())).called(1);
    });

    group('coming back from the store page', () {
      const storeUrl = 'https://play.google.com/store/account/subscriptions';

      Future<BillingCubit> openedStorePage() async {
        when(() => getStatus(any())).thenAnswer(
          (_) async => Right(_status(paidAccess: true, status: 'active')),
        );
        when(() => getStoreManagementUrl(any()))
            .thenAnswer((_) async => const Right(storeUrl));
        final cubit = buildCubit();
        await cubit.load();
        await cubit.openManage();
        clearInteractions(getStatus);
        return cubit;
      }

      test('is not treated as a purchase', () async {
        final cubit = await openedStorePage();

        // awaitingReturn drives the "Confirming your purchase" banner.
        expect(cubit.state.awaitingReturn, isFalse);
      });

      test('re-reads once, quietly, even right after load', () async {
        final cubit = await openedStorePage();
        // The user cancelled and the period has already run out.
        when(() => getStatus(any())).thenAnswer((_) async => Right(_status()));
        final seen = <BillingState>[];
        final sub = cubit.stream.listen(seen.add);

        await cubit.onAppResumed();
        await sub.cancel();

        verify(() => getStatus(any())).called(1);
        expect(cubit.state.status?.paidAccess, isFalse);
        expect(
          seen.any((s) => s.isSyncingStatus || s.awaitingReturn || s.isLoading),
          isFalse,
        );
      });

      test('the next app switch is back on the once-a-minute limit', () async {
        final cubit = await openedStorePage();

        await cubit.onAppResumed();
        await cubit.onAppResumed();

        verify(() => getStatus(any())).called(1);
      });
    });

    test('reports manageUnavailable when neither path is available', () async {
      when(() => getStatus(any())).thenAnswer((_) async => Right(_status()));

      final cubit = buildCubit();
      await cubit.load();
      await cubit.openManage();

      expect(cubit.state.redirectUrl, isNull);
      expect(cubit.state.failure.hasError, isTrue);
      verifyNever(() => createPortal(any()));
    });
  });
}
