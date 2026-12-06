import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trakli/gen/translations/codegen_loader.g.dart';
import 'package:trakli/presentation/billing/billing_screen.dart';
import 'package:trakli/presentation/billing/cubit/billing_cubit.dart';
import 'package:trakli/presentation/plans/plans_screen.dart';
import 'package:trakli/presentation/utils/app_navigator.dart';
import 'package:trakli/presentation/utils/design_tokens.dart';
import 'package:trakli/presentation/utils/ledger/ledger_type.dart';
import 'package:trakli/presentation/utils/ledger/ledger_widgets.dart';

/// Entry point to the paywall, or to plan management once the account is
/// paid. Lives in the drawer and the profile screen.
class PremiumTile extends StatelessWidget {
  const PremiumTile({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tones;

    return BlocBuilder<BillingCubit, BillingState>(
      buildWhen: (p, c) => p.status?.paidAccess != c.status?.paidAccess,
      builder: (context, state) {
        final paid = state.status?.paidAccess ?? false;
        final tone = paid ? t.brand : t.tone(AppTone.warm);

        return LedgerCard(
          color: tone.background,
          borderColor: tone.background,
          padding: EdgeInsets.all(12.lx),
          onTap: () => AppNavigator.push(
            context,
            paid ? const BillingScreen() : const PlansScreen(),
          ),
          child: Row(
            children: [
              LedgerCoin(
                icon: paid ? LucideIcons.shieldCheck : LucideIcons.sparkles,
                size: 34,
                background: tone.accent.withValues(alpha: 0.18),
                foreground: tone.deep,
              ),
              SizedBox(width: 11.lx),
              Expanded(
                child: Text(
                  paid
                      ? LocaleKeys.managePlan.tr()
                      : LocaleKeys.upgradeToPremium.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.lx,
                    fontWeight: FontWeight.w700,
                    color: t.textPrimary,
                  ),
                ),
              ),
              SizedBox(width: 8.lx),
              Icon(
                LucideIcons.chevronRight,
                size: 16.lx,
                color: tone.deep,
              ),
            ],
          ),
        );
      },
    );
  }
}
