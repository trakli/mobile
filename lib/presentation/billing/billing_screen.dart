import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trakli/core/constants/plan_constants.dart';
import 'package:trakli/domain/entities/billing_status_entity.dart';
import 'package:trakli/gen/translations/locale_keys.g.dart';
import 'package:trakli/presentation/billing/cubit/billing_cubit.dart';
import 'package:trakli/presentation/category/cubit/category_cubit.dart';
import 'package:trakli/presentation/plans/plans_screen.dart';
import 'package:trakli/presentation/utils/app_navigator.dart';
import 'package:trakli/presentation/utils/design_tokens.dart';
import 'package:trakli/presentation/utils/ledger/ledger_settings.dart';
import 'package:trakli/presentation/utils/ledger/ledger_type.dart';
import 'package:trakli/presentation/utils/ledger/ledger_widgets.dart';
import 'package:trakli/presentation/utils/page_app_bar.dart';
import 'package:trakli/presentation/wallets/cubit/wallet_cubit.dart';

/// Plan management for an account that already has one: what it is, how much
/// of it is used, and the actions the store allows on it.
class BillingScreen extends StatefulWidget {
  const BillingScreen({super.key});

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  @override
  void initState() {
    super.initState();
    context.read<BillingCubit>().load();
  }

  void _openPlans() => AppNavigator.push(context, const PlansScreen());

  @override
  Widget build(BuildContext context) {
    final t = context.tones;

    return Scaffold(
      backgroundColor: t.bgPage,
      appBar: PageAppBar(
        title: LocaleKeys.yourPlan.tr(),
        actions: [
          PageAppBarAction(
            icon: LucideIcons.refreshCw,
            tooltip: LocaleKeys.refreshStatus.tr(),
            onTap: context.read<BillingCubit>().load,
          ),
        ],
      ),
      body: BlocBuilder<BillingCubit, BillingState>(
        builder: (context, state) {
          final status = state.status;
          if (status == null) {
            return Center(
              child: state.isLoading
                  ? const CircularProgressIndicator()
                  : LedgerButton(
                      label: LocaleKeys.refreshStatus.tr(),
                      icon: LucideIcons.refreshCw,
                      onPressed: context.read<BillingCubit>().load,
                    ),
            );
          }

          final manageUrl = status.manageUrl;
          final hasStoreManage = manageUrl != null && manageUrl.isNotEmpty;
          final canManage = hasStoreManage || status.hasBillingAccount;
          final pending = (state.isSyncingStatus || state.awaitingReturn) &&
                  !status.paidAccess
              ? (state.isSyncingStatus
                  ? LocaleKeys.paymentSyncing.tr()
                  : LocaleKeys.paymentPending.tr())
              : null;

          return RefreshIndicator(
            onRefresh: context.read<BillingCubit>().load,
            child: LedgerSettingsList(
              children: [
                _StatusHero(
                  status: status,
                  pendingMessage: pending,
                  onSeePlans: _openPlans,
                ),
                _UsagePanel(status: status),
                LedgerSettingsGroup(
                  title: LocaleKeys.planManageSection.tr(),
                  children: [
                    LedgerSettingsRow(
                      icon: LucideIcons.arrowLeftRight,
                      title: LocaleKeys.changePlan.tr(),
                      subtitle: state.isManagedOnWeb
                          ? LocaleKeys.changePlanHintWeb.tr()
                          : LocaleKeys.changePlanHint.tr(),
                      onTap: state.isPurchasing || state.isSyncingStatus
                          ? null
                          : _openPlans,
                    ),
                    if (canManage)
                      LedgerSettingsRow(
                        icon: hasStoreManage
                            ? LucideIcons.store
                            : LucideIcons.creditCard,
                        title: hasStoreManage
                            ? LocaleKeys.manageInAppStore.tr()
                            : LocaleKeys.manageBilling.tr(),
                        onTap: state.isRedirecting || state.isSyncingStatus
                            ? null
                            : context.read<BillingCubit>().openManage,
                      )
                    else
                      LedgerSettingsRow(
                        icon: LucideIcons.creditCard,
                        title: LocaleKeys.manageBilling.tr(),
                        subtitle: LocaleKeys.manageUnavailable.tr(),
                      ),
                    if (hasStoreManage && status.hasBillingAccount)
                      LedgerSettingsRow(
                        icon: LucideIcons.creditCard,
                        title: LocaleKeys.manageBilling.tr(),
                        onTap: state.isRedirecting
                            ? null
                            : context.read<BillingCubit>().openPortal,
                      ),
                  ],
                ),
                LedgerSettingsGroup(
                  title: LocaleKeys.planPurchasesSection.tr(),
                  children: [
                    LedgerSettingsRow(
                      icon: LucideIcons.rotateCcw,
                      title: LocaleKeys.restorePurchases.tr(),
                      subtitle: LocaleKeys.restorePurchasesHint.tr(),
                      onTap: state.isPurchasing || state.isSyncingStatus
                          ? null
                          : context.read<BillingCubit>().restorePurchases,
                    ),
                    LedgerSettingsRow(
                      icon: LucideIcons.refreshCw,
                      title: LocaleKeys.refreshStatus.tr(),
                      subtitle: LocaleKeys.refreshStatusHint.tr(),
                      onTap: state.isLoading || state.isSyncingStatus
                          ? null
                          : context.read<BillingCubit>().load,
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Plan name, state and renewal date — and, on the free plan, the way out.
class _StatusHero extends StatelessWidget {
  final BillingStatusEntity status;
  final String? pendingMessage;
  final VoidCallback onSeePlans;

  const _StatusHero({
    required this.status,
    required this.pendingMessage,
    required this.onSeePlans,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tones;
    final paid = status.paidAccess;
    final paidThrough = status.paidThrough;
    // paid_access can still be true for a cancelled subscription inside its
    // paid period, so "Active" alone would mislead the user into thinking
    // they will be billed again. The server marks this with status=canceled.
    final cancelledInPeriod = paid && status.status == BillingStatuses.canceled;

    return LedgerCard(
      padding: EdgeInsets.all(14.lx),
      color: paid ? t.brand.background : t.bgSurface,
      borderColor: paid ? t.brand.background : t.borderLight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LedgerChip(
            cancelledInPeriod
                ? LocaleKeys.paidAccessCancelled.tr()
                : paid
                    ? LocaleKeys.paidAccessActive.tr()
                    : LocaleKeys.freePlan.tr(),
            icon: cancelledInPeriod
                ? LucideIcons.calendarX
                : paid
                    ? LucideIcons.sparkles
                    : LucideIcons.user,
            tone: cancelledInPeriod
                ? LedgerChipTone.warm
                : paid
                    ? LedgerChipTone.good
                    : LedgerChipTone.neutral,
          ),
          SizedBox(height: 10.lx),
          Text(
            paid ? LocaleKeys.plansTitle.tr() : LocaleKeys.plansFreeName.tr(),
            style: TextStyle(
              fontSize: 22.lx,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.02 * 22.lx,
              color: t.textPrimary,
            ),
          ),
          SizedBox(height: 4.lx),
          Text(
            paid
                ? LocaleKeys.planPremiumHeroBody.tr()
                : LocaleKeys.planFreeHeroBody.tr(),
            style: TextStyle(
              fontSize: 12.5.lx,
              height: 1.45,
              color: t.textSecondary,
            ),
          ),
          if (paidThrough != null) ...[
            SizedBox(height: 10.lx),
            Row(
              children: [
                Icon(
                  LucideIcons.calendarClock,
                  size: 14.lx,
                  color: t.textMuted,
                ),
                SizedBox(width: 6.lx),
                Expanded(
                  child: Text(
                    (cancelledInPeriod
                            ? LocaleKeys.planEndsOn
                            : status.status == BillingStatuses.trialing
                                ? LocaleKeys.planTrialUntil
                                : LocaleKeys.planRenews)
                        .tr(
                      args: [
                        DateFormat.yMMMd(
                                Localizations.localeOf(context).toString())
                            .format(paidThrough.toLocal()),
                      ],
                    ),
                    style: TextStyle(fontSize: 12.5.lx, color: t.textMuted),
                  ),
                ),
              ],
            ),
          ],
          if (pendingMessage != null) ...[
            SizedBox(height: 12.lx),
            LedgerInsight(
              icon: LucideIcons.refreshCw,
              child: Text(pendingMessage!),
            ),
          ],
          if (!paid) ...[
            SizedBox(height: 14.lx),
            SizedBox(
              width: double.infinity,
              child: LedgerButton(
                label: LocaleKeys.planSeePlans.tr(),
                icon: LucideIcons.sparkles,
                large: true,
                onPressed: onSeePlans,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// What the plan allows against what the account actually uses. Wallet and
/// category counts come from the local database, so they stay honest offline.
class _UsagePanel extends StatelessWidget {
  final BillingStatusEntity status;

  const _UsagePanel({required this.status});

  @override
  Widget build(BuildContext context) {
    final walletCount = context.watch<WalletCubit>().state.wallets.length;
    final categoryCount =
        context.watch<CategoryCubit>().state.categories.length;
    final ai = status.aiUsage;

    return LedgerSettingsGroup(
      title: LocaleKeys.planUsage.tr(),
      children: [
        _UsageRow(
          icon: LucideIcons.wallet,
          label: LocaleKeys.wallets.tr(),
          used: walletCount,
          limit: status.limits.wallets,
        ),
        _UsageRow(
          icon: LucideIcons.tags,
          label: LocaleKeys.categories.tr(),
          used: categoryCount,
          limit: status.limits.categories,
        ),
        if (ai.allowance > 0)
          _UsageRow(
            icon: LucideIcons.sparkles,
            label: LocaleKeys.aiUsage.tr(),
            used: ai.used,
            limit: ai.allowance,
          ),
      ],
    );
  }
}

/// One metered line: label, "used of limit", and a bar when both are known.
class _UsageRow extends StatelessWidget {
  final IconData icon;
  final String label;

  /// Null when the app cannot count this locally — the limit is still shown.
  final int? used;

  /// Null means unlimited.
  final int? limit;

  const _UsageRow({
    required this.icon,
    required this.label,
    required this.used,
    required this.limit,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tones;
    final unlimited = limit == null;
    final metered = used != null && limit != null && limit! > 0;
    final ratio = metered ? (used! / limit!).clamp(0.0, 1.0) : 0.0;
    final full = metered && used! >= limit!;

    final String value;
    if (unlimited) {
      value = used == null
          ? LocaleKeys.unlimited.tr()
          : '$used · ${LocaleKeys.unlimited.tr()}';
    } else if (used == null) {
      value = limit.toString();
    } else {
      value = LocaleKeys.planUsedOf.tr(
        namedArgs: {'used': used.toString(), 'limit': limit.toString()},
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 11.lx),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 17.lx, color: t.textSecondary),
              SizedBox(width: 12.lx),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.lx,
                    fontWeight: FontWeight.w500,
                    color: t.textPrimary,
                  ),
                ),
              ),
              SizedBox(width: 8.lx),
              if (unlimited && used == null)
                Icon(LucideIcons.infinity, size: 16.lx, color: t.brandText)
              else
                LedgerAmount(
                  value,
                  size: 12.5,
                  color: full ? t.warmText : t.textMuted,
                ),
            ],
          ),
          if (metered) ...[
            SizedBox(height: 8.lx),
            LedgerBar(
              value: ratio.toDouble(),
              color: full ? t.accentWarm : t.brandFill,
            ),
          ],
        ],
      ),
    );
  }
}
