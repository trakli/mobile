// Prefixed: easy_localization re-exports intl, whose TextDirection would
// otherwise shadow the one Directionality speaks in.
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trakli/core/constants/plan_constants.dart';
import 'package:trakli/core/usecases/usecase.dart';
import 'package:trakli/di/injection.dart';
import 'package:trakli/domain/usecases/sync/check_pending_changes_usecase.dart';
import 'package:trakli/core/utils/currency_formater.dart';
import 'package:trakli/core/utils/pending_paywall.dart';
import 'package:trakli/domain/entities/subscription_entity.dart';
import 'package:trakli/gen/translations/codegen_loader.g.dart';
import 'package:trakli/presentation/auth/cubits/auth/auth_cubit.dart';
import 'package:trakli/presentation/auth/pages/login_screen.dart';
import 'package:trakli/presentation/billing/cubit/billing_cubit.dart';
import 'package:trakli/presentation/plans/cubit/plans_cubit.dart';
import 'package:trakli/presentation/utils/app_navigator.dart';
import 'package:trakli/presentation/utils/dialogs.dart';
import 'package:trakli/presentation/utils/design_tokens.dart';
import 'package:trakli/presentation/utils/ledger/ledger_type.dart';
import 'package:trakli/presentation/utils/ledger/ledger_widgets.dart';
import 'package:trakli/presentation/utils/helpers.dart' show openUrl;

/// The paywall: a value hero, a billing-period switch and one card per plan,
/// over a sticky purchase bar.
///
/// It doubles as the change-plan screen — when the account already has paid
/// access the call to action switches billing period instead of starting a
/// subscription, and the store handles proration.
///
/// It is also the first-run offer shown once straight after onboarding. That
/// is the same decision with the same facts, so it is the same screen rather
/// than a cut-down copy of it; only the way out differs, via [onDone].
class PlansScreen extends StatefulWidget {
  /// Set only when this is the first-run offer. It replaces the whole stack
  /// there, so there is nothing to pop back to: closing, a system back and a
  /// completed purchase all call this instead, with this screen's own context
  /// so the caller can replace the stack from here. The header then offers
  /// Skip in place of the close button.
  final ValueChanged<BuildContext>? onDone;

  /// The plan to open on, when the paywall is being reopened after a sign-in
  /// it sent the visitor away for. Null everywhere else, which starts on
  /// yearly as a first visit should.
  final String? initialPlanId;

  const PlansScreen({super.key, this.onDone, this.initialPlanId});

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

String? planIntervalKey(String interval) => switch (interval) {
      PlanIntervals.month => LocaleKeys.intervalMonth,
      PlanIntervals.year => LocaleKeys.intervalYear,
      _ => null,
    };

String planIntervalLabel(String interval) =>
    planIntervalKey(interval)?.tr() ?? interval;

/// Tracking for the small caps-style plan name. Arabic is cursive, so spacing
/// the letters severs the joins and the word visibly comes apart — RTL gets
/// none, and Latin and Cyrillic keep the eyebrow styling.
double? planNameTracking(BuildContext context) =>
    Directionality.of(context) == ui.TextDirection.rtl ? null : 0.09 * 11.lx;

class _PlansScreenState extends State<PlansScreen> {
  late String _selected = widget.initialPlanId ?? PlanIds.yearly;

  @override
  void initState() {
    super.initState();
    context.read<BillingCubit>().loadOfferingPrices();
  }

  /// Paid plans in a stable order; the store only ships these two packages.
  List<PlanEntity> _paidPlans(SubscriptionEntity subscription) {
    final byId = {
      for (final plan in subscription.plans)
        if (plan.id == PlanIds.monthly || plan.id == PlanIds.yearly)
          plan.id: plan,
    };
    return [
      if (byId[PlanIds.yearly] != null) byId[PlanIds.yearly]!,
      if (byId[PlanIds.monthly] != null) byId[PlanIds.monthly]!,
    ];
  }

  String? _storePrice(String planId, BillingState state) =>
      planId == PlanIds.yearly ? state.yearlyPrice : state.monthlyPrice;

  /// "≈ $4.17 / month, billed yearly" under the yearly price. Derived here
  /// rather than quoted by the store, so it is formatted from the currency the
  /// store used and omitted entirely when that is unknown.
  String? _perMonthLabel(String planId, BillingState state) {
    if (planId != PlanIds.yearly) return null;
    final perMonth = state.yearlyPerMonthPrice;
    final code = state.currencyCode;
    if (perMonth == null || code == null || code.isEmpty) return null;
    return LocaleKeys.plansPerMonth.tr(
      args: [
        spaceAlphabeticCurrencySymbol(
          NumberFormat.simpleCurrency(name: code).format(perMonth),
        ),
      ],
    );
  }

  bool get _isFirstRun => widget.onDone != null;

  void _leave() {
    if (!mounted) return;
    final onDone = widget.onDone;
    if (onDone == null) {
      Navigator.of(context).maybePop();
    } else {
      onDone(context);
    }
  }

  void _retryPlans(BuildContext context) {
    context.read<PlansCubit>().fetchSubscriptionPlans();
    context.read<BillingCubit>().loadOfferingPrices();
  }

  /// Sends a signed-out visitor to log in before they can buy.
  ///
  /// The store attaches a purchase to whichever RevenueCat user is current,
  /// and that is an anonymous id until sign-in calls `Purchases.logIn`. Buying
  /// first would strand the subscription on an id no account owns, so the
  /// offer is shown in full and only the transaction waits.
  /// Signing in wipes this device's database, and while the plan excludes
  /// sync nothing is pulled back down to replace it, so anything entered
  /// without an account simply disappears. The gate is what sends people
  /// down this path, so it is the gate that has to say so first.
  Future<bool> _confirmLocalDataLoss() async {
    final result = await getIt<CheckPendingChangesUsecase>()(NoParams());
    // If the check itself fails, do not block the purchase on it.
    final hasLocalData = result.fold((_) => false, (pending) => pending);
    if (!hasLocalData || !mounted) return true;
    return showConfirmationDialog(
      context,
      title: LocaleKeys.signInClearsDeviceTitle.tr(),
      message: LocaleKeys.signInClearsDeviceMessage.tr(),
      confirmText: LocaleKeys.signInAnyway.tr(),
    );
  }

  Future<void> _signInToSubscribe(String planId) async {
    if (!await _confirmLocalDataLoss()) return;
    if (!mounted) return;
    PendingPaywall.remember(planId);
    AppNavigator.push(context, const LoginScreen()).then((_) {
      // Backing out of the login screen abandons the purchase, so the intent
      // goes with it — otherwise an unrelated sign-in weeks later would
      // reopen the paywall. A successful login leaves it alone: it wipes the
      // stack, and the post-login navigation is what consumes it.
      if (!mounted) return;
      if (!context.read<AuthCubit>().state.isAuthenticated) {
        PendingPaywall.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tones;
    final plansState = context.watch<PlansCubit>().state;
    // Prices and plan copy need no account, so the offer is shown in full
    // either way; this only decides what the purchase bar does.
    final signedIn = context.watch<AuthCubit>().state.isAuthenticated;
    final subscription = plansState.subscription;
    final plans =
        subscription == null ? <PlanEntity>[] : _paidPlans(subscription);

    // First run replaces the whole stack, so a system back would otherwise
    // strand the user on a screen with nothing behind it.
    return PopScope(
      canPop: !_isFirstRun,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        backgroundColor: t.bgPage,
        body: BlocConsumer<BillingCubit, BillingState>(
          // Failures are surfaced globally by BillingResumeObserver; this
          // listener only has to close the paywall once access is granted —
          // by a purchase, or by a restore, which sets no purchase flag.
          listenWhen: (p, c) =>
              (!p.purchaseCompleted && c.purchaseCompleted) ||
              (!(p.status?.paidAccess ?? false) &&
                  (c.status?.paidAccess ?? false)),
          listener: (context, state) {
            _leave();
          },
          builder: (context, state) {
            final paid = state.status?.paidAccess ?? false;
            // Fall back to the first plan the store actually ships, so the
            // card, the price and the purchase button never disagree.
            final focused = plans.isEmpty
                ? null
                : plans.firstWhere(
                    (p) => p.id == _selected,
                    orElse: () => plans.first,
                  );
            final loading = plansState.isLoading || state.isLoadingOfferings;
            final unavailable = subscription == null ||
                state.offeringsUnavailable ||
                focused == null;
            return SafeArea(
              child: Column(
                children: [
                  _Header(
                    busy: state.isPurchasing,
                    firstRun: _isFirstRun,
                    onLeave: _leave,
                  ),
                  Expanded(
                    child: loading
                        ? const Center(child: CircularProgressIndicator())
                        : unavailable
                            ? _Unavailable(onRetry: () => _retryPlans(context))
                            : _Body(
                                subscription: subscription,
                                plans: plans,
                                focused: focused,
                                paidAccess: paid,
                                price: _storePrice(focused.id, state),
                                savingsPercent: state.yearlySavingsPercent,
                                perMonth: _perMonthLabel(focused.id, state),
                                activePlanId: state.currentPlanId,
                                managedElsewhere: state.isManagedElsewhere,
                                managedOnWeb: state.isManagedOnWeb,
                                onSelect: (id) =>
                                    setState(() => _selected = id),
                              ),
                  ),
                  if (!loading && !unavailable)
                    _PurchaseBar(
                      plan: focused,
                      price: _storePrice(focused.id, state),
                      paidAccess: paid,
                      busy: state.isPurchasing,
                      isActivePlan: state.currentPlanId != null &&
                          focused.id == state.currentPlanId,
                      // Paid but not through this store — refuse to sell a
                      // second subscription on top of it.
                      managedElsewhere: state.isManagedElsewhere,
                      managedOnWeb: state.isManagedOnWeb,
                      signedIn: signedIn,
                      onSignIn: () => _signInToSubscribe(focused.id),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final bool busy;

  /// First run has no screen behind it, so the close button would be a lie;
  /// it says Skip instead, in the same slot and with the same meaning.
  final bool firstRun;
  final VoidCallback onLeave;

  const _Header({
    required this.busy,
    required this.firstRun,
    required this.onLeave,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tones;
    return Padding(
      padding: EdgeInsets.fromLTRB(14.lx, 10.lx, 14.lx, 4.lx),
      child: Row(
        children: [
          if (firstRun)
            TextButton(
              onPressed: busy ? null : onLeave,
              style: TextButton.styleFrom(foregroundColor: t.textSecondary),
              child: Text(
                LocaleKeys.skip.tr(),
                style: TextStyle(fontSize: 13.lx, fontWeight: FontWeight.w600),
              ),
            )
          else
            LedgerIconButton(
              icon: LucideIcons.x,
              onTap: onLeave,
            ),
          const Spacer(),
          TextButton(
            onPressed:
                busy ? null : context.read<BillingCubit>().restorePurchases,
            style: TextButton.styleFrom(foregroundColor: t.textSecondary),
            child: Text(
              LocaleKeys.restorePurchases.tr(),
              style: TextStyle(fontSize: 12.5.lx, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final SubscriptionEntity subscription;
  final List<PlanEntity> plans;

  final PlanEntity focused;
  final bool paidAccess;

  final String? price;

  /// Real saving of yearly over monthly, or null when it cannot be proven.
  final int? savingsPercent;

  final String? perMonth;

  /// The plan held, from the store or else the server; null when none is.
  final String? activePlanId;

  /// Paid through the web or the other app store; see
  /// [BillingStatePlan.isManagedElsewhere].
  final bool managedElsewhere;

  /// [managedElsewhere], and known to be the web.
  final bool managedOnWeb;
  final ValueChanged<String> onSelect;

  const _Body({
    required this.subscription,
    required this.plans,
    required this.focused,
    required this.paidAccess,
    required this.price,
    required this.savingsPercent,
    required this.perMonth,
    required this.activePlanId,
    required this.managedElsewhere,
    required this.managedOnWeb,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tones;

    return ListView(
      padding: EdgeInsets.fromLTRB(16.lx, 6.lx, 16.lx, 24.lx),
      children: [
        // Aligned, not bare: a ListView hands its children tight width
        // constraints, which would stretch the chip across the page.
        Align(
          alignment: Alignment.centerLeft,
          child: LedgerChip(
            LocaleKeys.plansTitle.tr(),
            icon: LucideIcons.sparkles,
            tone: LedgerChipTone.good,
          ),
        ),
        SizedBox(height: 12.lx),
        Text(
          LocaleKeys.plansHeroSubtitle.tr(),
          style: TextStyle(
            fontSize: 15.lx,
            height: 1.45,
            fontWeight: FontWeight.w600,
            color: t.textPrimary,
          ),
        ),
        if (paidAccess) ...[
          SizedBox(height: 14.lx),
          LedgerInsight(
            icon: LucideIcons.shieldCheck,
            child: Text(
              // Not bought on this store, so say where it is managed, or the
              // user may try to subscribe again from here and double-pay.
              managedOnWeb
                  ? LocaleKeys.plansManagedOnWebNote.tr()
                  : managedElsewhere
                      ? LocaleKeys.plansManagedElsewhereNote.tr()
                      : LocaleKeys.plansAlreadyPremium.tr(),
            ),
          ),
        ],
        SizedBox(height: 18.lx),
        // Wrap, not Row: the badge drops to its own line rather than
        // overflowing when a translation runs long.
        Wrap(
          spacing: 8.lx,
          runSpacing: 8.lx,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            LedgerSeg<String>(
              options: [
                for (final plan in plans) LedgerSegOption(plan.id, plan.name),
              ],
              selected: focused.id,
              onChanged: onSelect,
            ),
            // A real number when the store's prices prove one, and a neutral
            // badge otherwise — never an unbacked discount claim.
            if (focused.id == PlanIds.yearly)
              LedgerChip(
                savingsPercent != null
                    ? LocaleKeys.plansSavePercent
                        .tr(args: [savingsPercent.toString()])
                    : LocaleKeys.plansBestValue.tr(),
                icon: LucideIcons.zap,
                tone: LedgerChipTone.warm,
              ),
          ],
        ),
        SizedBox(height: 12.lx),
        _PremiumPlanCard(
          plan: focused,
          price: price,
          perMonth: perMonth,
          paidAccess: paidAccess,
          isActivePlan: activePlanId != null && focused.id == activePlanId,
        ),
        if (subscription.freePlanEnabled) ...[
          SizedBox(height: 10.lx),
          _FreePlanCard(
            isCurrent: !paidAccess,
            plan: () {
              for (final plan in subscription.plans) {
                if (plan.id == PlanIds.free) return plan;
              }
              return null;
            }(),
          ),
        ],
        SizedBox(height: 14.lx),
        LedgerNote(
          icon: LucideIcons.shieldCheck,
          text: LocaleKeys.plansFinePrint.tr(),
        ),
        SizedBox(height: 12.lx),
        // Both stores expect the subscription terms to be reachable from the
        // screen that sells the subscription, not only from an About sheet.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _PolicyLink(
              label: LocaleKeys.termsAndConditions.tr(),
              url: 'https://trakli.app/terms',
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.lx),
              child: Text(
                '\u00b7',
                style: TextStyle(fontSize: 12.lx, color: t.textMuted),
              ),
            ),
            _PolicyLink(
              label: LocaleKeys.privacyPolicy.tr(),
              url: 'https://trakli.app/privacy',
            ),
          ],
        ),
      ],
    );
  }
}

/// An underlined external link in the paywall's fine print.
class _PolicyLink extends StatelessWidget {
  final String label;
  final String url;

  const _PolicyLink({required this.label, required this.url});

  @override
  Widget build(BuildContext context) {
    final t = context.tones;
    return GestureDetector(
      onTap: () => openUrl(url: url),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.lx,
          fontWeight: FontWeight.w600,
          color: t.textMuted,
          decoration: TextDecoration.underline,
          decorationColor: t.textMuted,
        ),
      ),
    );
  }
}

class _PremiumPlanCard extends StatelessWidget {
  final PlanEntity plan;
  final String? price;

  final String? perMonth;
  final bool paidAccess;

  /// True only for the plan the store says is held, so "Premium active" marks
  /// the subscription the user actually has rather than whichever card is in
  /// view.
  final bool isActivePlan;

  const _PremiumPlanCard({
    required this.plan,
    required this.price,
    required this.perMonth,
    required this.paidAccess,
    required this.isActivePlan,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tones;
    final hasPrice = price != null && price!.isNotEmpty;
    return LedgerCard(
      padding: EdgeInsets.all(14.lx),
      borderColor: t.brandFill,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  plan.name.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11.lx,
                    letterSpacing: planNameTracking(context),
                    fontWeight: FontWeight.w600,
                    color: t.brandText,
                  ),
                ),
              ),
              // Only the held plan is marked active, and the popularity claim
              // is pinned to yearly — both cards carrying it made it say
              // whatever was on screen rather than anything about the plans.
              if (isActivePlan)
                LedgerChip(
                  LocaleKeys.paidAccessActive.tr(),
                  icon: LucideIcons.check,
                  tone: LedgerChipTone.good,
                )
              else if (!paidAccess && plan.id == PlanIds.yearly)
                LedgerChip(
                  LocaleKeys.plansMostPopular.tr(),
                  tone: LedgerChipTone.good,
                ),
            ],
          ),
          SizedBox(height: 10.lx),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: LedgerBigNumber(
                  hasPrice ? price! : LocaleKeys.plansPriceUnavailable.tr(),
                  size: hasPrice ? 30 : 17,
                  mono: false,
                ),
              ),
              if (hasPrice) ...[
                SizedBox(width: 6.lx),
                Padding(
                  padding: EdgeInsets.only(bottom: 3.lx),
                  child: Text(
                    '/ ${planIntervalLabel(plan.interval)}',
                    style: TextStyle(fontSize: 13.lx, color: t.textMuted),
                  ),
                ),
              ],
            ],
          ),
          if (hasPrice && perMonth != null) ...[
            SizedBox(height: 4.lx),
            Text(
              perMonth!,
              style: TextStyle(fontSize: 12.lx, color: t.textMuted),
            ),
          ],
          SizedBox(height: 12.lx),
          Divider(height: 1, color: t.borderLight),
          SizedBox(height: 4.lx),
          for (final feature in plan.features)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 7.lx),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const LedgerCheck(value: true),
                  SizedBox(width: 10.lx),
                  Expanded(
                    child: Text(
                      feature,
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

class _FreePlanCard extends StatelessWidget {
  final bool isCurrent;
  final PlanEntity? plan;

  const _FreePlanCard({required this.isCurrent, this.plan});

  @override
  Widget build(BuildContext context) {
    final t = context.tones;
    final limits = context.watch<BillingCubit>().state.status?.limits;
    final serverLines = plan?.features ?? const <String>[];
    final lines = serverLines.isNotEmpty
        ? serverLines
        : <String>[
            if (limits?.wallets != null)
              LocaleKeys.plansFreeFeatureWallets
                  .tr(args: [limits!.wallets.toString()]),
            if (limits?.categories != null)
              LocaleKeys.plansFreeFeatureCategories
                  .tr(args: [limits!.categories.toString()]),
            LocaleKeys.plansFreeFeatureCore.tr(),
          ];
    final name = plan?.name.trim().isNotEmpty == true
        ? plan!.name
        : LocaleKeys.plansFreeName.tr();

    return LedgerCard(
      color: t.surface2,
      padding: EdgeInsets.all(14.lx),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11.lx,
                    letterSpacing: planNameTracking(context),
                    fontWeight: FontWeight.w600,
                    color: t.textMuted,
                  ),
                ),
              ),
              if (isCurrent) LedgerChip(LocaleKeys.plansCurrent.tr()),
            ],
          ),
          SizedBox(height: 8.lx),
          Text(
            lines.join(' · '),
            style: TextStyle(
              fontSize: 12.5.lx,
              height: 1.45,
              color: t.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PurchaseBar extends StatelessWidget {
  final PlanEntity plan;
  final String? price;
  final bool paidAccess;
  final bool busy;

  /// True when this is the plan already held — buying it again would be a
  /// no-op, so the bar states it instead of offering the switch.
  final bool isActivePlan;

  /// True when the account is paid but the store cannot identify the plan,
  /// which means the subscription was not bought on this store (web /
  /// Stripe, typically). Selling an IAP here would double-charge.
  final bool managedElsewhere;

  /// [managedElsewhere], and known to be the web, so the label can say so.
  final bool managedOnWeb;

  /// False for a visitor with no account. The store would hang the purchase
  /// on an anonymous id the server never sees, so the bar offers sign-in
  /// instead of the sale.
  final bool signedIn;

  /// Sends them to log in and brings them back here afterwards.
  final VoidCallback onSignIn;

  const _PurchaseBar({
    required this.plan,
    required this.price,
    required this.paidAccess,
    required this.busy,
    required this.isActivePlan,
    required this.managedElsewhere,
    required this.managedOnWeb,
    required this.signedIn,
    required this.onSignIn,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tones;
    final hasPrice = price != null && price!.isNotEmpty;
    final label = !signedIn
        ? LocaleKeys.plansSignInToSubscribe.tr()
        : managedOnWeb
            ? LocaleKeys.plansManagedOnWeb.tr()
            : managedElsewhere
                ? LocaleKeys.plansManagedElsewhere.tr()
                : isActivePlan
                    ? LocaleKeys.plansCurrentPlan.tr()
                    : paidAccess
                        ? LocaleKeys.plansSwitchTo.tr(args: [plan.name])
                        : LocaleKeys.plansStartPremium.tr();

    return Container(
      padding: EdgeInsets.fromLTRB(16.lx, 10.lx, 16.lx, 12.lx),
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
              label: label,
              icon: !signedIn
                  ? LucideIcons.lock
                  : managedElsewhere
                      ? LucideIcons.shieldCheck
                      : isActivePlan
                          ? LucideIcons.shieldCheck
                          : paidAccess
                              ? LucideIcons.arrowLeftRight
                              : LucideIcons.sparkles,
              large: true,
              busy: busy,
              // Signing in needs no price, so that route stays open even when
              // the store failed to hand one back.
              onPressed: !signedIn
                  ? onSignIn
                  : managedElsewhere
                      ? null
                      : hasPrice && !isActivePlan
                          ? () => context
                              .read<BillingCubit>()
                              .purchasePlan(plan: plan.id)
                          : null,
            ),
          ),
          SizedBox(height: 8.lx),
          Text(
            hasPrice
                ? '$price / ${planIntervalLabel(plan.interval)}'
                : LocaleKeys.plansPriceUnavailable.tr(),
            style: TextStyle(fontSize: 11.5.lx, color: t.textMuted),
          ),
          if (!signedIn) ...[
            SizedBox(height: 4.lx),
            Text(
              LocaleKeys.plansSignInReturnHint.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.lx, color: t.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}

class _Unavailable extends StatelessWidget {
  final VoidCallback onRetry;

  const _Unavailable({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final t = context.tones;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.lx),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LedgerCoin(icon: LucideIcons.store, size: 48),
            SizedBox(height: 14.lx),
            Text(
              LocaleKeys.plansUnavailableTitle.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17.lx,
                fontWeight: FontWeight.w700,
                color: t.textPrimary,
              ),
            ),
            SizedBox(height: 6.lx),
            Text(
              LocaleKeys.plansUnavailableBody.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.lx,
                height: 1.45,
                color: t.textSecondary,
              ),
            ),
            SizedBox(height: 18.lx),
            LedgerButton(
              label: LocaleKeys.plansRetry.tr(),
              icon: LucideIcons.refreshCw,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
