import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:trakli/domain/entities/subscription_entity.dart';
import 'package:trakli/gen/assets.gen.dart';
import 'package:trakli/gen/translations/codegen_loader.g.dart';
import 'package:trakli/presentation/billing/billing_screen.dart';
import 'package:trakli/presentation/billing/cubit/billing_cubit.dart';
import 'package:trakli/presentation/plans/cubit/plans_cubit.dart';
import 'package:trakli/presentation/utils/app_navigator.dart';
import 'package:trakli/presentation/utils/colors.dart';
import 'package:trakli/presentation/utils/dialogs/premium_dialog.dart';
import 'package:trakli/presentation/utils/helpers.dart' show showCustomDialog;

class PremiumTile extends StatefulWidget {
  const PremiumTile({super.key});

  @override
  State<PremiumTile> createState() => _PremiumTileState();
}

class _PremiumTileState extends State<PremiumTile> {
  @override
  void initState() {
    super.initState();
    context.read<BillingCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlansCubit, PlansState>(
      builder: (context, state) {
        if (state.isLoading) {
          return Center(
            child: CircularProgressIndicator.adaptive(
              valueColor: AlwaysStoppedAnimation(appPrimaryColor),
            ),
          );
        }

        final subscription =
            state.subscription ?? SubscriptionEntity.fallback();

        return InkWell(
          onTap: () {
            final paid =
                context.read<BillingCubit>().state.status?.paidAccess ?? false;
            if (paid) {
              AppNavigator.push(context, const BillingScreen());
              return;
            }
            showCustomDialog(
              widget: PremiumDialog(
                subscription: subscription,
              ),
            );
          },
          child: Container(
            padding: EdgeInsets.all(2.sp),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFFFD17E),
                  Color(0xFFFF9441),
                ],
              ),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Container(
              padding: EdgeInsets.symmetric(
                vertical: 16.h,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEDCC),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                spacing: 8.w,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(Assets.images.premiumPng.path),
                  Text(
                    (context.watch<BillingCubit>().state.status?.paidAccess ??
                            false)
                        ? LocaleKeys.managePlan.tr()
                        : LocaleKeys.upgradeToPremium.tr(),
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
