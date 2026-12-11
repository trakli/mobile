import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trakli/core/sync/sync_database.dart';
import 'package:trakli/core/sync/sync_plan_gate.dart';
import 'package:trakli/di/injection.dart';
import 'package:trakli/presentation/app_widget.dart';
import 'package:trakli/presentation/billing/cubit/billing_cubit.dart';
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

  @override
  Widget build(BuildContext context) {
    return BlocListener<BillingCubit, BillingState>(
      listenWhen: (previous, current) =>
          previous.status?.paidAccess != current.status?.paidAccess,
      listener: (context, state) {
        if (state.status?.paidAccess != true || !_gate.refused.value) return;
        _gate.allow();
        unawaited(getIt<SynchAppDatabase>().sync());
      },
      child: const SizedBox.shrink(),
    );
  }
}
