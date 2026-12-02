import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:trakli/domain/entities/subscription_entity.dart';
import 'package:trakli/gen/translations/locale_keys.g.dart';
import 'package:trakli/presentation/billing/cubit/billing_cubit.dart';
import 'package:trakli/presentation/plans/cubit/plans_cubit.dart';
import 'package:trakli/presentation/utils/design_tokens.dart';
import 'package:trakli/presentation/utils/dialogs/premium_dialog.dart';
import 'package:trakli/presentation/utils/helpers.dart' show showCustomDialog;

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

  String _limit(int? value) =>
      value == null ? LocaleKeys.unlimited.tr() : value.toString();

  void _openChangePlan() {
    final subscription = context.read<PlansCubit>().state.subscription ??
        SubscriptionEntity.fallback();
    showCustomDialog(
      widget: PremiumDialog(
        subscription: subscription,
        isPlanChange: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(LocaleKeys.yourPlan.tr())),
      body: BlocBuilder<BillingCubit, BillingState>(
        builder: (context, state) {
          final status = state.status;
          if (status == null) {
            return Center(
              child: state.isLoading
                  ? const CircularProgressIndicator.adaptive()
                  : TextButton(
                      onPressed: context.read<BillingCubit>().load,
                      child: Text(LocaleKeys.refreshStatus.tr()),
                    ),
            );
          }

          final tones = context.tones;
          final manageUrl = status.manageUrl;
          final hasStoreManage = manageUrl != null && manageUrl.isNotEmpty;
          final showPending = (state.isSyncingStatus || state.awaitingReturn) &&
              !status.paidAccess;
          final canManage = hasStoreManage || status.hasBillingAccount;

          return RefreshIndicator(
            onRefresh: context.read<BillingCubit>().load,
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 32.h),
              children: [
                _PlanHeader(
                  paidAccess: status.paidAccess,
                  paidThrough: status.paidThrough,
                  pendingMessage: showPending
                      ? (state.isSyncingStatus
                          ? LocaleKeys.paymentSyncing.tr()
                          : LocaleKeys.paymentPending.tr())
                      : null,
                ),
                SizedBox(height: 20.h),
                _SectionLabel(LocaleKeys.planLimits.tr()),
                SizedBox(height: 8.h),
                _LimitsPanel(
                  rows: [
                    (
                      LocaleKeys.walletLimit.tr(),
                      _limit(status.limits.wallets),
                      Icons.account_balance_wallet_outlined,
                    ),
                    (
                      LocaleKeys.categoryLimit.tr(),
                      _limit(status.limits.categories),
                      Icons.category_outlined,
                    ),
                    (
                      LocaleKeys.bankConnectionsLimit.tr(),
                      _limit(status.limits.bankConnections),
                      Icons.account_balance_outlined,
                    ),
                  ],
                ),
                if (status.paidAccess && status.aiUsage.allowance > 0) ...[
                  SizedBox(height: 20.h),
                  _SectionLabel(LocaleKeys.aiUsage.tr()),
                  SizedBox(height: 8.h),
                  _AiUsageCard(
                    used: status.aiUsage.used,
                    allowance: status.aiUsage.allowance,
                  ),
                ],
                SizedBox(height: 24.h),
                _SectionLabel(LocaleKeys.planActions.tr()),
                SizedBox(height: 8.h),
                if (status.paidAccess) ...[
                  _ActionTile(
                    icon: Icons.swap_horiz_outlined,
                    title: LocaleKeys.changePlan.tr(),
                    subtitle: LocaleKeys.changePlanHint.tr(),
                    enabled: !state.isPurchasing && !state.isSyncingStatus,
                    onTap: _openChangePlan,
                  ),
                  SizedBox(height: 8.h),
                ],
                if (canManage)
                  FilledButton.icon(
                    onPressed: state.isRedirecting || state.isSyncingStatus
                        ? null
                        : context.read<BillingCubit>().openManage,
                    icon: Icon(
                      hasStoreManage
                          ? Icons.storefront_outlined
                          : Icons.credit_card_outlined,
                      size: 18.sp,
                    ),
                    label: Text(
                      hasStoreManage
                          ? LocaleKeys.manageInAppStore.tr()
                          : LocaleKeys.manageBilling.tr(),
                    ),
                  ),
                if (hasStoreManage && status.hasBillingAccount) ...[
                  SizedBox(height: 8.h),
                  OutlinedButton.icon(
                    onPressed: state.isRedirecting
                        ? null
                        : context.read<BillingCubit>().openPortal,
                    icon: Icon(Icons.credit_card_outlined, size: 18.sp),
                    label: Text(LocaleKeys.manageBilling.tr()),
                  ),
                ],
                if (!canManage)
                  Padding(
                    padding: EdgeInsets.only(bottom: 8.h),
                    child: Text(
                      LocaleKeys.manageUnavailable.tr(),
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: tones.textMuted,
                        height: 1.35,
                      ),
                    ),
                  ),
                SizedBox(height: 8.h),
                _ActionTile(
                  icon: Icons.restore_outlined,
                  title: LocaleKeys.restorePurchases.tr(),
                  subtitle: LocaleKeys.restorePurchasesHint.tr(),
                  enabled: !state.isPurchasing && !state.isSyncingStatus,
                  onTap: context.read<BillingCubit>().restorePurchases,
                ),
                SizedBox(height: 8.h),
                _ActionTile(
                  icon: Icons.refresh_outlined,
                  title: LocaleKeys.refreshStatus.tr(),
                  subtitle: LocaleKeys.refreshStatusHint.tr(),
                  enabled: !state.isLoading && !state.isSyncingStatus,
                  onTap: context.read<BillingCubit>().load,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13.sp,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: context.tones.textSecondary,
      ),
    );
  }
}

class _PlanHeader extends StatelessWidget {
  const _PlanHeader({
    required this.paidAccess,
    required this.paidThrough,
    required this.pendingMessage,
  });

  final bool paidAccess;
  final DateTime? paidThrough;
  final String? pendingMessage;

  @override
  Widget build(BuildContext context) {
    final tones = context.tones;
    final tone = paidAccess ? tones.brand : tones.neutral;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: tones.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: tone.accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Text(
              paidAccess
                  ? LocaleKeys.paidAccessActive.tr()
                  : LocaleKeys.freePlan.tr(),
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: tone.deep,
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            LocaleKeys.yourPlan.tr(),
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.w700,
              color: tones.textPrimary,
            ),
          ),
          if (paidThrough != null) ...[
            SizedBox(height: 6.h),
            Text(
              '${LocaleKeys.paidThrough.tr()}: '
              '${DateFormat.yMMMd().format(paidThrough!.toLocal())}',
              style: TextStyle(fontSize: 14.sp, color: tones.textMuted),
            ),
          ],
          if (pendingMessage != null) ...[
            SizedBox(height: 10.h),
            Text(
              pendingMessage!,
              style: TextStyle(
                fontSize: 13.sp,
                color: tones.textSecondary,
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LimitsPanel extends StatelessWidget {
  const _LimitsPanel({required this.rows});

  final List<(String, String, IconData)> rows;

  @override
  Widget build(BuildContext context) {
    final tones = context.tones;

    return Container(
      decoration: BoxDecoration(
        color: tones.bgCard,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: tones.borderLight),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Divider(height: 1, thickness: 1, color: tones.borderLight),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              child: Row(
                children: [
                  Icon(rows[i].$3, size: 20.sp, color: tones.brand.deep),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      rows[i].$1,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: tones.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    rows[i].$2,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: tones.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AiUsageCard extends StatelessWidget {
  const _AiUsageCard({
    required this.used,
    required this.allowance,
  });

  final int used;
  final int allowance;

  @override
  Widget build(BuildContext context) {
    final tones = context.tones;
    final progress = (used / allowance).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: tones.bgCard,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: tones.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  LocaleKeys.aiUsage.tr(),
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: tones.textPrimary,
                  ),
                ),
              ),
              Text(
                '$used / $allowance',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: tones.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(99.r),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8.h,
              backgroundColor: tones.borderLight,
              color: tones.brand.accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tones = context.tones;

    return Material(
      color: tones.bgCard,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: tones.borderLight),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: 20.sp,
                color: enabled ? tones.brand.deep : tones.textMuted,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: enabled ? tones.textPrimary : tones.textMuted,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: tones.textMuted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
