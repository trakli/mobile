import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/domain/entities/subscription_entity.dart';
import 'package:trakli/gen/translations/codegen_loader.g.dart';
import 'package:trakli/presentation/billing/cubit/billing_cubit.dart';
import 'package:trakli/presentation/utils/app_navigator.dart';
import 'package:trakli/presentation/utils/colors.dart';
import 'package:trakli/presentation/utils/enums.dart';
import 'package:trakli/presentation/utils/helpers.dart';
import 'package:trakli/presentation/utils/subscription_tile.dart';

class PremiumDialog extends StatefulWidget {
  final SubscriptionEntity subscription;

  /// When true, copy is for switching monthly ↔ yearly while already premium.
  final bool isPlanChange;

  const PremiumDialog({
    super.key,
    required this.subscription,
    this.isPlanChange = false,
  });

  @override
  State<PremiumDialog> createState() => _PremiumDialogState();
}

class _PremiumDialogState extends State<PremiumDialog> {
  PlanType type = PlanType.monthly;

  List<PlanEntity> get _paidPlans => widget.subscription.plans
      .where((plan) => plan.id == 'monthly' || plan.id == 'yearly')
      .toList();

  String? _storePriceFor(PlanEntity plan, BillingState state) {
    if (plan.id == 'yearly') return state.yearlyPrice;
    return state.monthlyPrice;
  }

  @override
  void initState() {
    super.initState();
    context.read<BillingCubit>().loadOfferingPrices();
  }

  @override
  Widget build(BuildContext context) {
    final plans = _paidPlans;
    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: 16.w,
      ),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: 48.h,
          horizontal: 16.w,
        ),
        child: BlocConsumer<BillingCubit, BillingState>(
          listenWhen: (p, c) =>
              (p.isPurchasing && !c.isPurchasing && c.purchaseCompleted) ||
              (p.failure != c.failure && c.failure.hasError),
          listener: (context, state) {
            if (state.purchaseCompleted) {
              AppNavigator.pop(context);
              showSnackBar(
                message: LocaleKeys.purchaseSuccess.tr(),
                isSuccess: true,
                borderRadius: 8.r,
              );
              return;
            }
            if (state.failure.hasError &&
                state.failure != const Failure.cancel()) {
              showSnackBar(
                message: state.failure,
                borderRadius: 8.r,
              );
            }
          },
          builder: (context, state) {
            if (state.isLoadingOfferings) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.isPlanChange
                        ? LocaleKeys.changePlan.tr()
                        : widget.subscription.overview.title,
                    style: TextStyle(
                      fontSize: 24.sp,
                      color: neutralN700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 24.h),
                  const CircularProgressIndicator.adaptive(),
                ],
              );
            }

            if (state.offeringsUnavailable) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    LocaleKeys.subscriptionsUnavailable.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18.sp,
                      color: neutralN700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 24.h),
                  SizedBox(
                    height: 52.h,
                    child: ElevatedButton(
                      onPressed: () => AppNavigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: neutralN40,
                        foregroundColor: neutralN900,
                      ),
                      child: Text(LocaleKeys.cancel.tr()),
                    ),
                  ),
                ],
              );
            }

            final title = widget.isPlanChange
                ? LocaleKeys.changePlan.tr()
                : widget.subscription.overview.title;
            final description = widget.isPlanChange
                ? LocaleKeys.changePlanDescription.tr()
                : widget.subscription.overview.description;
            final confirmLabel = widget.isPlanChange
                ? LocaleKeys.changePlan.tr()
                : LocaleKeys.confirm.tr();

            return Column(
              spacing: 16.h,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 24.sp,
                    color: neutralN700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: neutralN900,
                  ),
                  textAlign: TextAlign.center,
                ),
                ...plans.map<Widget>((plan) {
                  final storePrice = _storePriceFor(plan, state);
                  if (storePrice == null || storePrice.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return SubscriptionTile(
                    plan: plan,
                    storePriceString: storePrice,
                    isSelected: type == getPlanType(plan.id),
                    onTap: () {
                      setState(() {
                        type = getPlanType(plan.id);
                      });
                    },
                  );
                }),
                Row(
                  spacing: 16.w,
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 52.h,
                        child: ElevatedButton(
                          onPressed: () {
                            AppNavigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: neutralN40,
                            foregroundColor: neutralN900,
                          ),
                          child: Text(LocaleKeys.cancel.tr()),
                        ),
                      ),
                    ),
                    Expanded(
                      child: SizedBox(
                        height: 52.h,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: appPrimaryColor,
                          ),
                          onPressed: state.isPurchasing ||
                                  plans.isEmpty ||
                                  _storePriceFor(
                                        plans.firstWhere(
                                          (p) =>
                                              getPlanType(p.id) == type,
                                          orElse: () => plans.first,
                                        ),
                                        state,
                                      ) ==
                                      null
                              ? null
                              : () {
                                  context.read<BillingCubit>().purchasePlan(
                                        plan: type.name,
                                      );
                                },
                          child: state.isPurchasing
                              ? SizedBox(
                                  width: 20.sp,
                                  height: 20.sp,
                                  child:
                                      const CircularProgressIndicator.adaptive(),
                                )
                              : Text(confirmLabel),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
