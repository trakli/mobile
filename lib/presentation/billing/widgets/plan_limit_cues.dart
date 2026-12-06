import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trakli/gen/translations/codegen_loader.g.dart';
import 'package:trakli/presentation/billing/plan_gate.dart';
import 'package:trakli/presentation/billing/widgets/upgrade_sheet.dart';
import 'package:trakli/presentation/utils/ledger/ledger_widgets.dart';
import 'package:trakli/presentation/utils/page_app_bar.dart';

/// Runs [onAllowed] when the plan still has room for one more [feature],
/// and otherwise opens the upsell sheet.
///
/// Called from the entry point (an Add button), never from a form's save, so
/// the user is told before typing anything rather than after.
void guardPremiumAction(
  BuildContext context, {
  required PremiumFeature feature,
  required int used,
  required VoidCallback onAllowed,
}) {
  final gate = context.planGateOnce;
  final limit = gate.limitFor(feature);
  if (limit == null || used < limit) {
    onAllowed();
    return;
  }
  showUpgradeSheet(context, feature: feature, used: used, limit: limit);
}

/// Runs [onAllowed] when free AI allowance remains; otherwise opens the AI
/// upsell. Fail-open when billing status is missing (same as [PlanGate]).
void guardAiAction(
  BuildContext context, {
  required VoidCallback onAllowed,
}) {
  if (context.planGateOnce.canUseAi) {
    onAllowed();
    return;
  }
  showAiUpgradeSheet(context);
}

/// Same guard for an "Add new" button that lives inside a picker sheet.
///
/// When the plan is full it closes [sheetContext] first, so the upsell is
/// never stacked on top of another sheet. [context] must belong to the
/// screen behind it, which outlives the sheet.
void guardPremiumActionInSheet(
  BuildContext context, {
  required BuildContext sheetContext,
  required PremiumFeature feature,
  required int used,
  required VoidCallback onAllowed,
}) {
  final limit = context.planGateOnce.limitFor(feature);
  if (limit == null || used < limit) {
    onAllowed();
    return;
  }
  Navigator.of(sheetContext).pop();
  showUpgradeSheet(context, feature: feature, used: used, limit: limit);
}

/// "3 of 3 used" counter for a list screen, turning warm on the last slot
/// and when the ceiling is reached. Renders nothing on an unlimited plan.
class PlanLimitPill extends StatelessWidget {
  final PremiumFeature feature;
  final int used;

  const PlanLimitPill({
    super.key,
    required this.feature,
    required this.used,
  });

  @override
  Widget build(BuildContext context) {
    final gate = context.planGate;
    final limit = gate.limitFor(feature);
    if (limit == null) return const SizedBox.shrink();

    final spent = gate.isAtLimit(feature, used);
    final nearly = gate.isNearLimit(feature, used);
    return LedgerChip(
      LocaleKeys.gateUsedOfLimit.tr(
        namedArgs: {'used': used.toString(), 'limit': limit.toString()},
      ),
      icon: spent ? LucideIcons.lock : premiumFeatureIcon(feature),
      tone: spent || nearly ? LedgerChipTone.warm : LedgerChipTone.neutral,
      onTap: () => showUpgradeSheet(
        context,
        feature: feature,
        used: used,
        limit: limit,
      ),
    );
  }
}

/// The page header's Add action, shown with a lock once the plan's ceiling
/// for [feature] is reached. Tapping it then opens the upsell sheet instead
/// of the add screen.
class PlanGatedAddAction extends StatelessWidget {
  final PremiumFeature feature;
  final int used;
  final VoidCallback onAdd;

  const PlanGatedAddAction({
    super.key,
    required this.feature,
    required this.used,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final locked = context.planGate.isAtLimit(feature, used);
    return PageAppBarAction(
      icon: locked ? LucideIcons.lock : LucideIcons.plus,
      primary: true,
      tooltip: locked ? LocaleKeys.gateLimitReached.tr() : null,
      onTap: () => guardPremiumAction(
        context,
        feature: feature,
        used: used,
        onAllowed: onAdd,
      ),
    );
  }
}
