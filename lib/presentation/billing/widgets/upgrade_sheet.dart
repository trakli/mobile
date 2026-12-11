import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trakli/gen/translations/codegen_loader.g.dart';
import 'package:trakli/presentation/billing/plan_gate.dart';
import 'package:trakli/presentation/plans/plans_screen.dart';
import 'package:trakli/presentation/utils/app_navigator.dart';
import 'package:trakli/presentation/utils/design_tokens.dart';
import 'package:trakli/presentation/utils/ledger/ledger_type.dart';
import 'package:trakli/presentation/utils/ledger/ledger_widgets.dart';

/// Icon standing for [feature] across the upsell surfaces.
IconData premiumFeatureIcon(PremiumFeature feature) => switch (feature) {
      PremiumFeature.wallets => LucideIcons.wallet,
      PremiumFeature.categories => LucideIcons.tags,
      PremiumFeature.bankConnections => LucideIcons.landmark,
    };

/// "You have used all N wallets" — names the exact ceiling that was hit.
String premiumLimitHeadline(PremiumFeature feature, int limit) {
  final count = limit.toString();
  return switch (feature) {
    PremiumFeature.wallets => LocaleKeys.gateWalletsTitle.tr(args: [count]),
    PremiumFeature.categories =>
      LocaleKeys.gateCategoriesTitle.tr(args: [count]),
    PremiumFeature.bankConnections =>
      LocaleKeys.gateBankConnectionsTitle.tr(args: [count]),
  };
}

/// What premium lifts, with the feature the user just hit listed first.
List<String> _premiumPromises(PremiumFeature feature) {
  final ordered = <PremiumFeature>[
    feature,
    ...PremiumFeature.values.where((f) => f != feature),
  ];
  return [
    for (final f in ordered)
      if (_promiseFor(f) case final promise?) promise,
    LocaleKeys.gateFeatureSync.tr(),
    LocaleKeys.gateFeatureAi.tr(),
    LocaleKeys.gateFeatureSupport.tr(),
  ];
}

/// What a plan promises for one limit, or null where the app has no feature
/// behind it yet. The plan still carries the limit and the server still
/// reports it; advertising it would sell something the user cannot use.
String? _promiseFor(PremiumFeature feature) => switch (feature) {
      PremiumFeature.wallets => LocaleKeys.gateFeatureWallets.tr(),
      PremiumFeature.categories => LocaleKeys.gateFeatureCategories.tr(),
      PremiumFeature.bankConnections => null,
    };

/// Bottom sheet shown when a free account has run out of [feature].
///
/// It names the limit, lists what premium lifts and offers the plans page.
/// Dismissing it is a first-class option — nothing the user typed is lost,
/// because this opens *before* the add form rather than on save.
Future<void> showUpgradeSheet(
  BuildContext context, {
  required PremiumFeature feature,
  required int used,
  required int limit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.tones.bgSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
    ),
    builder: (sheet) => _UpgradeSheet(
      feature: feature,
      used: used,
      limit: limit,
    ),
  );
}

/// Upsell when a free account has used its monthly AI allowance.
/// Bottom sheet shown when the server refuses to sync this device on the
/// account's plan. Nothing is lost: the phone keeps everything locally.
Future<void> showSyncUpgradeSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.tones.bgSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
    ),
    builder: (_) => _UpsellBody(
      chipIcon: LucideIcons.refreshCwOff,
      chip: LocaleKeys.gateNotSyncing.tr(),
      headline: LocaleKeys.gateSyncTitle.tr(),
      body: LocaleKeys.gateSyncBody.tr(),
      promises: [
        LocaleKeys.gateFeatureSync.tr(),
        LocaleKeys.gateFeatureWallets.tr(),
        LocaleKeys.gateFeatureCategories.tr(),
        LocaleKeys.gateFeatureAi.tr(),
        LocaleKeys.gateFeatureSupport.tr(),
      ],
    ),
  );
}

Future<void> showAiUpgradeSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.tones.bgSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
    ),
    builder: (_) => const _AiUpgradeSheet(),
  );
}

class _UpgradeSheet extends StatelessWidget {
  final PremiumFeature feature;
  final int used;
  final int limit;

  const _UpgradeSheet({
    required this.feature,
    required this.used,
    required this.limit,
  });

  @override
  Widget build(BuildContext context) {
    return _UpsellBody(
      chipIcon: premiumFeatureIcon(feature),
      headline: premiumLimitHeadline(feature, limit),
      promises: _premiumPromises(feature),
    );
  }
}

class _AiUpgradeSheet extends StatelessWidget {
  const _AiUpgradeSheet();

  @override
  Widget build(BuildContext context) {
    return _UpsellBody(
      chipIcon: LucideIcons.sparkles,
      headline: LocaleKeys.gateAiTitle.tr(),
      promises: [
        LocaleKeys.gateFeatureAi.tr(),
        LocaleKeys.gateFeatureSync.tr(),
        LocaleKeys.gateFeatureWallets.tr(),
        LocaleKeys.gateFeatureCategories.tr(),
        LocaleKeys.gateFeatureSupport.tr(),
      ],
    );
  }
}

class _UpsellBody extends StatelessWidget {
  final IconData chipIcon;
  final String? chip;
  final String headline;
  final String? body;
  final List<String> promises;

  const _UpsellBody({
    required this.chipIcon,
    required this.headline,
    required this.promises,
    this.chip,
    this.body,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tones;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.lx, 8.lx, 16.lx, 16.lx),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const LedgerSheetHandle(),
            SizedBox(height: 16.lx),
            Row(
              children: [
                LedgerCoin(
                  icon: LucideIcons.lock,
                  size: 40,
                  background: t.accentWarmSoft,
                  foreground: t.warmText,
                ),
                SizedBox(width: 12.lx),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LedgerChip(
                        chip ?? LocaleKeys.gateLimitReached.tr(),
                        icon: chipIcon,
                        tone: LedgerChipTone.warm,
                      ),
                      SizedBox(height: 6.lx),
                      Text(
                        headline,
                        style: TextStyle(
                          fontSize: 16.lx,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                          color: t.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.lx),
            Text(
              body ?? LocaleKeys.gateBody.tr(),
              style: TextStyle(
                fontSize: 13.lx,
                height: 1.45,
                color: t.textSecondary,
              ),
            ),
            SizedBox(height: 14.lx),
            LedgerCard(
              color: t.surface2,
              borderColor: t.surface2,
              padding: EdgeInsets.symmetric(horizontal: 12.lx, vertical: 4.lx),
              child: Column(
                children: [
                  for (final promise in promises)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 7.lx),
                      child: Row(
                        children: [
                          const LedgerCheck(value: true),
                          SizedBox(width: 10.lx),
                          Expanded(
                            child: Text(
                              promise,
                              style: TextStyle(
                                fontSize: 13.lx,
                                color: t.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 16.lx),
            SizedBox(
              width: double.infinity,
              child: LedgerButton(
                label: LocaleKeys.planSeePlans.tr(),
                icon: LucideIcons.sparkles,
                large: true,
                onPressed: () {
                  Navigator.of(context).pop();
                  AppNavigator.push(context, const PlansScreen());
                },
              ),
            ),
            SizedBox(height: 4.lx),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                style: TextButton.styleFrom(
                  foregroundColor: t.textSecondary,
                ),
                child: Text(
                  LocaleKeys.gateNotNow.tr(),
                  style: TextStyle(
                    fontSize: 13.lx,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
