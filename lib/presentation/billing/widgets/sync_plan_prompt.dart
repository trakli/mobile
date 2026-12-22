import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trakli/core/error/crash_reporting/crash_reporting_service.dart';
import 'package:trakli/core/sync/sync_database.dart';
import 'package:trakli/core/sync/sync_plan_gate.dart';
import 'package:trakli/di/injection.dart';
import 'package:trakli/gen/translations/codegen_loader.g.dart';
import 'package:trakli/presentation/app_widget.dart';
import 'package:trakli/presentation/auth/cubits/auth/auth_cubit.dart';
import 'package:trakli/presentation/billing/cubit/billing_cubit.dart';
import 'package:trakli/presentation/billing/sync_entitlement.dart';
import 'package:trakli/presentation/plans/cubit/plans_cubit.dart';
import 'package:trakli/presentation/billing/widgets/upgrade_sheet.dart';
import 'package:trakli/presentation/utils/design_tokens.dart';
import 'package:trakli/presentation/utils/globals.dart';
import 'package:trakli/presentation/utils/ledger/ledger_type.dart';

Future<void> syncOrOfferUpgrade(BuildContext context) async {
  final gate = getIt<SyncPlanGate>();
  if (gate.blocked) {
    final paid = context.read<BillingCubit>().state.status?.paidAccess;
    if (paid != true) return showSyncUpgradeSheet(context);
    gate.allow();
  }
  await getIt<SynchAppDatabase>().sync();
}

/// Offers Premium to free accounts, or says sync is paused to paid ones.
class SyncPlanPrompt extends StatefulWidget {
  const SyncPlanPrompt({super.key});

  @override
  State<SyncPlanPrompt> createState() => _SyncPlanPromptState();
}

class _SyncPlanPromptState extends State<SyncPlanPrompt> {
  final _gate = getIt<SyncPlanGate>();
  bool _offered = false;
  bool _reportedPaidRefusal = false;
  bool _showPaused = false;
  bool _pausedDismissed = false;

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
    if (!_gate.refused.value || !mounted) return;
    _respondToRefusal();
  }

  void _respondToRefusal() {
    final paid = context.read<BillingCubit>().state.status?.paidAccess;
    switch (syncRefusalResponse(paidAccess: paid)) {
      case SyncRefusalResponse.wait:
        return;
      case SyncRefusalResponse.paused:
        _pauseForPaidAccount();
      case SyncRefusalResponse.offerUpgrade:
        _offerUpgrade();
    }
  }

  void _offerUpgrade() {
    if (_offered || isInOnboardingMode) return;
    _offered = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = navigatorKey.currentState?.overlay?.context;
      if (context != null) showSyncUpgradeSheet(context);
    });
  }

  /// Reopening the gate sends nothing, so it can't loop; triggers retry.
  void _pauseForPaidAccount() {
    _gate.allow();
    if (!_reportedPaidRefusal) {
      _reportedPaidRefusal = true;
      final status = context.read<BillingCubit>().state.status;
      unawaited(getIt<CrashReportingService>().recordError(
        StateError('The server refused to sync an account it reports as paid'),
        stackTrace: StackTrace.current,
        reason: 'Sync refused for a paid account',
        information: {
          'status': status?.status,
          'source': status?.source,
          'plan': status?.plan,
        },
      ));
    }
    // Don't latch during onboarding: leaving it doesn't rebuild this widget.
    if (_pausedDismissed || isInOnboardingMode) return;
    if (!_showPaused) setState(() => _showPaused = true);
  }

  /// A different account signed in: forget what the last one was shown.
  void _resetForNewAccount() {
    _offered = false;
    _reportedPaidRefusal = false;
    _pausedDismissed = false;
    if (_showPaused) setState(() => _showPaused = false);
  }

  void _retry() {
    setState(() => _showPaused = false);
    unawaited(getIt<SynchAppDatabase>().sync());
  }

  void _dismissPaused() {
    setState(() {
      _showPaused = false;
      _pausedDismissed = true;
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
    final allowsSync = planCatalogueAllowsSync(
      subscription: context.read<PlansCubit>().state.subscription,
      paidAccess: context.read<BillingCubit>().state.status?.paidAccess,
    );
    if (allowsSync == null) return;
    _gate.excludeByPlan(excluded: !allowsSync);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthCubit, AuthState>(
          listenWhen: (previous, current) =>
              previous.user?.id != current.user?.id,
          listener: (_, __) => _resetForNewAccount(),
        ),
        BlocListener<BillingCubit, BillingState>(
          listenWhen: (previous, current) =>
              previous.status?.paidAccess != current.status?.paidAccess,
          listener: (context, state) {
            if (state.status?.paidAccess == true) {
              // Paying lifts the gate and flushes everything the refusal
              // left queued in LocalChanges.
              if (!_gate.blocked) return;
              _gate.allow();
              unawaited(getIt<SynchAppDatabase>().sync());
              return;
            }
            if (_showPaused) setState(() => _showPaused = false);
            _closeGateIfPlanExcludesSync(context);
            // A refusal before billing loaded was waiting for this.
            if (_gate.refused.value) _respondToRefusal();
          },
        ),
        BlocListener<PlansCubit, PlansState>(
          listenWhen: (previous, current) =>
              previous.subscription != current.subscription,
          listener: (context, _) => _closeGateIfPlanExcludesSync(context),
        ),
      ],
      child: _showPaused && !isInOnboardingMode
          ? _SyncPausedBanner(onRetry: _retry, onDismiss: _dismissPaused)
          : const SizedBox.shrink(),
    );
  }
}

/// Tells a paying user sync isn't getting through, without selling anything.
class _SyncPausedBanner extends StatelessWidget {
  const _SyncPausedBanner({required this.onRetry, required this.onDismiss});

  final VoidCallback onRetry;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final t = context.tones;
    return Material(
      color: t.accentWarmSoft,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(14.lx, 8.lx, 4.lx, 8.lx),
          child: Row(
            children: [
              Icon(LucideIcons.refreshCwOff, color: t.warmText, size: 17.lx),
              SizedBox(width: 10.lx),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      LocaleKeys.syncPausedTitle.tr(),
                      style: TextStyle(
                        fontSize: 13.5.lx,
                        fontWeight: FontWeight.w600,
                        color: t.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.lx),
                    Text(
                      LocaleKeys.syncPausedBody.tr(),
                      style: TextStyle(
                        fontSize: 12.5.lx,
                        height: 1.35,
                        color: t.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: t.warmText),
                onPressed: onRetry,
                child: Text(LocaleKeys.retry.tr()),
              ),
              // No tooltip: no Overlay above the navigator, so it would throw.
              IconButton(
                onPressed: onDismiss,
                icon: Icon(
                  LucideIcons.x,
                  size: 18.lx,
                  color: t.textMuted,
                  semanticLabel: LocaleKeys.dismiss.tr(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
