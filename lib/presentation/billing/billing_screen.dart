import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:trakli/gen/translations/codegen_loader.g.dart';
import 'package:trakli/presentation/billing/cubit/billing_cubit.dart';
import 'package:trakli/presentation/utils/design_tokens.dart';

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
          final muted = TextStyle(fontSize: 14.sp, color: tones.textMuted);
          return RefreshIndicator(
            onRefresh: context.read<BillingCubit>().load,
            child: ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                Text(
                  status.paidAccess
                      ? LocaleKeys.paidAccessActive.tr()
                      : LocaleKeys.freePlan.tr(),
                  style:
                      TextStyle(fontSize: 22.sp, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 8.h),
                if (status.paidThrough != null)
                  Text(
                    '${LocaleKeys.paidThrough.tr()}: '
                    '${DateFormat.yMMMd().format(status.paidThrough!.toLocal())}',
                    style: muted,
                  ),
                if (state.awaitingReturn && !status.paidAccess)
                  Padding(
                    padding: EdgeInsets.only(top: 8.h),
                    child: Text(LocaleKeys.paymentPending.tr(), style: muted),
                  ),
                SizedBox(height: 16.h),
                Text(
                    '${LocaleKeys.walletLimit.tr()}: ${_limit(status.limits.wallets)}',
                    style: muted),
                Text(
                    '${LocaleKeys.categoryLimit.tr()}: ${_limit(status.limits.categories)}',
                    style: muted),
                if (status.paidAccess && status.aiUsage.allowance > 0) ...[
                  SizedBox(height: 16.h),
                  Text(LocaleKeys.aiUsage.tr(),
                      style: TextStyle(
                          fontSize: 16.sp, fontWeight: FontWeight.w600)),
                  SizedBox(height: 8.h),
                  LinearProgressIndicator(
                    value: (status.aiUsage.used / status.aiUsage.allowance)
                        .clamp(0.0, 1.0),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '${status.aiUsage.used} / ${status.aiUsage.allowance}',
                    style: muted,
                  ),
                ],
                SizedBox(height: 24.h),
                if (status.hasBillingAccount)
                  FilledButton(
                    onPressed: state.isRedirecting
                        ? null
                        : context.read<BillingCubit>().openPortal,
                    child: Text(LocaleKeys.manageBilling.tr()),
                  ),
                TextButton(
                  onPressed: state.isPurchasing
                      ? null
                      : context.read<BillingCubit>().restorePurchases,
                  child: Text(LocaleKeys.restorePurchases.tr()),
                ),
                TextButton(
                  onPressed: state.isLoading
                      ? null
                      : context.read<BillingCubit>().load,
                  child: Text(LocaleKeys.refreshStatus.tr()),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
