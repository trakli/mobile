import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trakli/core/sync/sync_database.dart';
import 'package:trakli/core/sync/sync_plan_gate.dart';
import 'package:trakli/di/injection.dart';
import 'package:trakli/presentation/app_widget.dart';
import 'package:trakli/presentation/billing/cubit/billing_cubit.dart';
import 'package:trakli/presentation/billing/sync_entitlement.dart';
import 'package:trakli/presentation/plans/cubit/plans_cubit.dart';
import 'package:trakli/presentation/billing/widgets/upgrade_sheet.dart';
import 'package:trakli/presentation/utils/globals.dart';

Future<void> syncOrOfferUpgrade(BuildContext context) async {
  if (getIt<SyncPlanGate>().refused.value) {
    return showSyncUpgradeSheet(context);
  }
  await getIt<SynchAppDatabase>().sync();
}

/// Offers Premium once when the server first refuses to sync this device,
/// and resumes syncing as soon as the account pays.
class SyncPlanPrompt extends StatefulWidget {
  const SyncPlanPrompt({super.key});

  @override
  State<SyncPlanPrompt> createState() => _SyncPlanPromptState();
}

class _SyncPlanPromptState extends State<SyncPlanPrompt> {
  final _gate = getIt<SyncPlanGate>();
  bool _offered = false;

  @override
  void initState() {
    super.initState();
    _gate.refused.addListener(_onRefusal);
    // The catalogue may already be loaded on a hot restart, in which case
    // neither listener below will fire with it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _closeGateIfPlanExcludesSync(context);
    });
  }

  @override
  void dispose() {
    _gate.refused.removeListener(_onRefusal);
    super.dispose();
  }

  void _onRefusal() {
    if (!_gate.refused.value || _offered || isInOnboardingMode) return;
    _offered = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = navigatorKey.currentState?.overlay?.context;
      if (context != null) showSyncUpgradeSheet(context);
    });
  }

  /// Closes the gate when the plans catalogue already says this account has
  /// no sync, so the doomed requests are never sent.
  ///
  /// This only anticipates the server's own refusal: it acts on an account
  /// the catalogue reports as unpaid, which is exactly the account the
  /// server answers with 402. Anything the catalogue cannot settle is left
  /// to that refusal, as before.
  void _closeGateIfPlanExcludesSync(BuildContext context) {
    if (_gate.refused.value) return;
    final allowsSync = planCatalogueAllowsSync(
      subscription: context.read<PlansCubit>().state.subscription,
      paidAccess: context.read<BillingCubit>().state.status?.paidAccess,
    );
    if (allowsSync == false) _gate.refuse();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<BillingCubit, BillingState>(
          listenWhen: (previous, current) =>
              previous.status?.paidAccess != current.status?.paidAccess,
          listener: (context, state) {
            if (state.status?.paidAccess == true) {
              // Paying lifts the gate and flushes everything the refusal
              // left queued in LocalChanges.
              if (!_gate.refused.value) return;
              _gate.allow();
              unawaited(getIt<SynchAppDatabase>().sync());
              return;
            }
            _closeGateIfPlanExcludesSync(context);
          },
        ),
        BlocListener<PlansCubit, PlansState>(
          listenWhen: (previous, current) =>
              previous.subscription != current.subscription,
          listener: (context, _) => _closeGateIfPlanExcludesSync(context),
        ),
      ],
      child: const SizedBox.shrink(),
    );
  }
}
