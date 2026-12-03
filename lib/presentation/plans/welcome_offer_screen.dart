import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/di/injection.dart';
import 'package:trakli/domain/entities/subscription_entity.dart';
import 'package:trakli/domain/usecases/auth/is_welcome_offer_seen.dart';
import 'package:trakli/domain/usecases/auth/mark_welcome_offer_seen.dart';
import 'package:trakli/gen/translations/codegen_loader.g.dart';
import 'package:trakli/presentation/billing/cubit/billing_cubit.dart';
import 'package:trakli/presentation/plans/cubit/plans_cubit.dart';
import 'package:trakli/presentation/plans/plans_screen.dart';
import 'package:trakli/presentation/utils/app_navigator.dart';
import 'package:trakli/presentation/utils/design_tokens.dart';
import 'package:trakli/presentation/utils/ledger/ledger_type.dart';
import 'package:trakli/presentation/utils/ledger/ledger_widgets.dart';

/// Whether the one-time welcome offer still has to be shown.
///
/// Fail open (show) when the flag cannot be read, so a prefs error never
/// silently skips the offer forever.
Future<bool> shouldShowWelcomeOffer() async {
  final result = await getIt<IsWelcomeOfferSeen>()(NoParams());
  return result.fold((_) => true, (seen) => !seen);
}

/// Marks the offer as seen. Called as soon as the screen opens so a crash
/// or force-quit cannot turn it into a recurring prompt.
Future<void> markWelcomeOfferSeen() async {
  await getIt<MarkWelcomeOfferSeen>()(NoParams());
}

/// The one-time offer shown right after onboarding.
///
/// When the store ships a free trial it lays the trial out on a timeline —
/// unlocked today, reminded before it ends, charged on the last day — because
/// saying plainly what will happen converts better than hiding it. Skipping is
/// always one tap away, and [onDone] continues into the app either way.
class WelcomeOfferScreen extends StatefulWidget {
  /// Runs after the user subscribes, skips or dismisses, with this screen's
  /// own context so the caller can replace the stack from here.
  final ValueChanged<BuildContext> onDone;

  const WelcomeOfferScreen({super.key, required this.onDone});

  @override
  State<WelcomeOfferScreen> createState() => _WelcomeOfferScreenState();
}

class _WelcomeOfferScreenState extends State<WelcomeOfferScreen> {
  String _plan = 'yearly';

  @override
  void initState() {
    super.initState();
    unawaited(markWelcomeOfferSeen());
    context.read<BillingCubit>().loadOfferingPrices();
  }

  PlanEntity? _planById(SubscriptionEntity subscription, String id) {
    for (final plan in subscription.plans) {
      if (plan.id == id) return plan;
    }
    return null;
  }

  String? _priceFor(String id, BillingState state) =>
      id == 'yearly' ? state.yearlyPrice : state.monthlyPrice;

  void _finish() {
    if (!mounted) return;
    widget.onDone(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tones;
    final subscription = context.watch<PlansCubit>().state.subscription ??
        SubscriptionEntity.fallback();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _finish();
      },
      child: Scaffold(
        backgroundColor: t.bgPage,
        body: BlocConsumer<BillingCubit, BillingState>(
          listenWhen: (p, c) =>
              (!p.purchaseCompleted && c.purchaseCompleted) ||
              (!(p.status?.paidAccess ?? false) &&
                  (c.status?.paidAccess ?? false)),
          listener: (context, state) {
            // Entering the app is enough feedback; skip a success snackbar.
            _finish();
          },
          builder: (context, state) {
            final other = _plan == 'yearly' ? 'monthly' : 'yearly';
            final price = _priceFor(_plan, state);
            final otherPrice = _priceFor(other, state);
            final otherPlan = _planById(subscription, other);
            final hasPrice = price != null && price.isNotEmpty;
            final trialDays = subscription.trialDays;
            final showTrial = trialDays > 0;

            return SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(14.lx, 8.lx, 14.lx, 0),
                    child: Row(
                      children: [
                        const Spacer(),
                        TextButton(
                          onPressed: state.isPurchasing ? null : _finish,
                          style: TextButton.styleFrom(
                            foregroundColor: t.textSecondary,
                          ),
                          child: Text(
                            LocaleKeys.skip.tr(),
                            style: TextStyle(
                              fontSize: 13.lx,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(22.lx, 8.lx, 22.lx, 16.lx),
                      children: [
                        // Aligned, not bare: a ListView hands its children
                        // tight width constraints, which would stretch the
                        // coin across the page.
                        Align(
                          alignment: Alignment.centerLeft,
                          child: LedgerCoin(
                            icon: LucideIcons.sparkles,
                            size: 46,
                            background: t.brand.background,
                            foreground: t.brandText,
                          ),
                        ),
                        SizedBox(height: 16.lx),
                        Text(
                          showTrial
                              ? LocaleKeys.welcomeOfferTrialTitle
                                  .tr(args: [trialDays.toString()])
                              : LocaleKeys.welcomeOfferTitle.tr(),
                          style: LedgerText.display(
                            size: 28.lx,
                            color: t.textPrimary,
                          ),
                        ),
                        SizedBox(height: 10.lx),
                        Text(
                          LocaleKeys.welcomeOfferBody.tr(),
                          style: TextStyle(
                            fontSize: 13.5.lx,
                            height: 1.5,
                            color: t.textSecondary,
                          ),
                        ),
                        SizedBox(height: 20.lx),
                        if (showTrial)
                          LedgerCard(
                            padding: EdgeInsets.fromLTRB(
                              14.lx,
                              10.lx,
                              14.lx,
                              10.lx,
                            ),
                            child: LedgerTimeline(
                              entries: _trialTimeline(trialDays),
                            ),
                          )
                        else
                          _PromiseList(
                            features: _planById(subscription, _plan)?.features,
                          ),
                      ],
                    ),
                  ),
                  _OfferBar(
                    busy: state.isPurchasing,
                    showTrial: showTrial,
                    price: price,
                    hasPrice: hasPrice,
                    interval: _planById(subscription, _plan)?.interval,
                    otherLabel: otherPlan?.name,
                    otherPrice: otherPrice,
                    onSwitch: () => setState(() => _plan = other),
                    onSubscribe: () =>
                        context.read<BillingCubit>().purchasePlan(plan: _plan),
                    onSeeAllPlans: () =>
                        AppNavigator.push(context, const PlansScreen()),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Today → reminder → first charge. The reminder lands two days before the
  /// trial ends; on a short trial that would fall almost on day one, so it
  /// moves to the day before the charge instead.
  List<LedgerTimelineEntry> _trialTimeline(int trialDays) {
    final reminderDay = trialDays >= 5 ? trialDays - 2 : trialDays - 1;
    return [
      LedgerTimelineEntry(
        LocaleKeys.welcomeOfferTodayBody.tr(),
        LocaleKeys.welcomeOfferToday.tr(),
        LedgerTimelineTone.good,
      ),
      if (reminderDay >= 1)
        LedgerTimelineEntry(
          LocaleKeys.welcomeOfferReminderBody.tr(),
          LocaleKeys.welcomeOfferDay.tr(args: [reminderDay.toString()]),
          LedgerTimelineTone.muted,
        ),
      LedgerTimelineEntry(
        LocaleKeys.welcomeOfferBillingBody.tr(),
        LocaleKeys.welcomeOfferDay.tr(args: [trialDays.toString()]),
        LedgerTimelineTone.warm,
      ),
    ];
  }
}

/// Fallback for stores without a trial: what the subscription includes.
class _PromiseList extends StatelessWidget {
  final List<String>? features;

  const _PromiseList({required this.features});

  @override
  Widget build(BuildContext context) {
    final t = context.tones;
    final lines = (features == null || features!.isEmpty)
        ? [
            LocaleKeys.gateFeatureWallets.tr(),
            LocaleKeys.gateFeatureCategories.tr(),
            LocaleKeys.gateFeatureAi.tr(),
          ]
        : features!;

    return LedgerCard(
      padding: EdgeInsets.symmetric(horizontal: 14.lx, vertical: 4.lx),
      child: Column(
        children: [
          for (final line in lines)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.lx),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const LedgerCheck(value: true),
                  SizedBox(width: 10.lx),
                  Expanded(
                    child: Text(
                      line,
                      style: TextStyle(
                        fontSize: 13.lx,
                        height: 1.4,
                        color: t.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _OfferBar extends StatelessWidget {
  final bool busy;
  final bool showTrial;
  final String? price;
  final bool hasPrice;
  final String? interval;
  final String? otherLabel;
  final String? otherPrice;
  final VoidCallback onSwitch;
  final VoidCallback onSubscribe;
  final VoidCallback onSeeAllPlans;

  const _OfferBar({
    required this.busy,
    required this.showTrial,
    required this.price,
    required this.hasPrice,
    required this.interval,
    required this.otherLabel,
    required this.otherPrice,
    required this.onSwitch,
    required this.onSubscribe,
    required this.onSeeAllPlans,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tones;
    final canSwitch = otherLabel != null &&
        otherPrice != null &&
        otherPrice!.isNotEmpty &&
        !busy;

    return Container(
      padding: EdgeInsets.fromLTRB(22.lx, 12.lx, 22.lx, 10.lx),
      decoration: BoxDecoration(
        color: t.bgSurface,
        border: Border(top: BorderSide(color: t.borderLight)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            child: LedgerButton(
              label: showTrial
                  ? LocaleKeys.welcomeOfferStartTrial.tr()
                  : LocaleKeys.plansStartPremium.tr(),
              icon: LucideIcons.sparkles,
              large: true,
              busy: busy,
              onPressed: hasPrice ? onSubscribe : onSeeAllPlans,
            ),
          ),
          SizedBox(height: 8.lx),
          Text(
            !hasPrice
                ? LocaleKeys.plansPriceUnavailable.tr()
                : showTrial
                    ? LocaleKeys.welcomeOfferNoCharge.tr()
                    : LocaleKeys.welcomeOfferRenews
                        .tr(args: ['$price / ${interval ?? ''}'.trim()]),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5.lx, color: t.textMuted),
          ),
          if (canSwitch)
            TextButton(
              onPressed: onSwitch,
              style: TextButton.styleFrom(foregroundColor: t.brandText),
              child: Text(
                '${otherLabel!} · $otherPrice',
                style: TextStyle(
                  fontSize: 12.5.lx,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
