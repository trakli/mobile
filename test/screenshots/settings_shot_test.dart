import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/di/injection.dart';
import 'package:trakli/domain/entities/financial_position_entity.dart';
import 'package:trakli/presentation/defaults_settings_screen.dart';
import 'package:trakli/presentation/financial_position/cubit/financial_position_cubit.dart';
import 'package:trakli/presentation/financial_position/financial_position_screen.dart';
import 'package:trakli/presentation/utils/enums.dart';
import 'package:trakli/presentation/notification_settings/notification_settings_screen.dart';
import 'package:trakli/presentation/plans/cubit/plans_cubit.dart';
import 'package:trakli/presentation/profile_screen.dart';

import 'ledger_fixtures.dart';
import 'ledger_harness.dart';
import 'ledger_locale.dart';

final _l = ShotLocale.current;

class _MockPlansCubit extends Mock implements PlansCubit {}

class _MockFinancialPositionCubit extends Mock
    implements FinancialPositionCubit {}

void main() {
  setUpAll(() async {
    await loadLedgerFonts();
    await loadShotTranslations();
  });

  BlocProvider<PlansCubit> plans() {
    final cubit = _MockPlansCubit();
    when(() => cubit.state).thenReturn(PlansState.initial());
    when(() => cubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => cubit.isClosed).thenReturn(false);
    when(() => cubit.close()).thenAnswer((_) async {});
    return BlocProvider<PlansCubit>.value(value: cubit);
  }

  testWidgets('profile', (tester) async {
    await captureLedgerShots(
      tester,
      'profile',
      (dark) => withShotProviders(const ProfileScreen(), extra: [plans()]),
    );
  }, skip: !ledgerShotsEnabled);

  testWidgets('defaults', (tester) async {
    await captureLedgerShots(
      tester,
      'defaults',
      (dark) => withShotProviders(const DefaultsSettingsScreen()),
    );
  }, skip: !ledgerShotsEnabled);

  testWidgets('notification settings', (tester) async {
    await captureLedgerShots(
      tester,
      'notifications-settings',
      (dark) => withShotProviders(const NotificationSettingsScreen()),
    );
  }, skip: !ledgerShotsEnabled);

  testWidgets('financial position', (tester) async {
    final cubit = _MockFinancialPositionCubit();
    when(() => cubit.state).thenReturn(
      FinancialPositionState(
        preset: FinancialPositionPreset.currentMonth,
        isLoading: false,
        failure: const Failure.none(),
        position: FinancialPositionEntity(
          earnedIncome: _l.m(3200),
          discretionarySpend: _l.m(1874.6),
          cashBalance: _l.m(8421.15),
          holdingsValue: _l.m(12500),
          totalNetWorth: _l.m(20921.15),
          loanReceived: 0,
          loanRepayment: _l.m(250),
          debtOwed: _l.m(120),
          debtSettled: 0,
          loansDebtNet: _l.m(-130),
          investmentPrincipal: _l.m(400),
          investmentReturns: _l.m(86.4),
          giftsReceived: 0,
          netWorthDelta: _l.m(1411.8),
          currency: _l.currency,
          asOf: DateTime(2026, 11, 24, 18, 5),
        ),
      ),
    );
    when(() => cubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => cubit.isClosed).thenReturn(false);
    when(() => cubit.close()).thenAnswer((_) async {});
    if (getIt.isRegistered<FinancialPositionCubit>()) {
      getIt.unregister<FinancialPositionCubit>();
    }
    getIt.registerFactory<FinancialPositionCubit>(() => cubit);
    await captureLedgerShots(
      tester,
      'financial-position',
      (dark) => withShotProviders(const FinancialPositionScreen()),
    );
  }, skip: !ledgerShotsEnabled);
}
