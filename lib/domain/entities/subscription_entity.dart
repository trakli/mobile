import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:trakli/gen/translations/codegen_loader.g.dart';

class OverviewEntity extends Equatable {
  final String title;
  final String description;

  const OverviewEntity({
    required this.title,
    required this.description,
  });

  @override
  List<Object?> get props => [title, description];
}


class CtaEntity extends Equatable {
  final String text;
  final String buttonText;

  const CtaEntity({
    required this.text,
    required this.buttonText,
  });

  @override
  List<Object?> get props => [text, buttonText];
}

class PlanEntity extends Equatable {
  final String id;
  final String name;
  final String interval;
  final List<String> features;
  final CtaEntity cta;
  final double price;
  final String priceFormatted;


  const PlanEntity({
    required this.id,
    required this.name,
    required this.interval,
    required this.features,
    required this.cta,
    required this.price,
    required this.priceFormatted,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    interval,
    features,
    cta,
    price,
    priceFormatted,
  ];
}

class SubscriptionEntity extends Equatable {
  final OverviewEntity overview;
  final String region;
  final String currency;
  final int trialDays;
  final bool freePlanEnabled;
  final List<PlanEntity> plans;

  const SubscriptionEntity({
    required this.overview,
    required this.region,
    required this.currency,
    required this.trialDays,
    required this.freePlanEnabled,
    required this.plans,
  });

  /// Local copy for the purchase UI when `cloud/plans` is unavailable
  /// (e.g. production API). Display prices still come from RevenueCat offerings.
  factory SubscriptionEntity.fallback({String region = 'us'}) {
    final cta = CtaEntity(
      text: LocaleKeys.upgrade.tr(),
      buttonText: LocaleKeys.getStarted.tr(),
    );
    return SubscriptionEntity(
      overview: OverviewEntity(
        title: LocaleKeys.upgradeToPremium.tr(),
        description: LocaleKeys.premiumOverviewDescription.tr(),
      ),
      region: region,
      currency: 'USD',
      trialDays: 3,
      freePlanEnabled: true,
      plans: [
        PlanEntity(
          id: 'monthly',
          name: LocaleKeys.monthly.tr(),
          interval: LocaleKeys.intervalMonth.tr(),
          features: [
            LocaleKeys.premiumFeatureUnlimitedWalletsCategories.tr(),
            LocaleKeys.premiumFeatureUnlimitedBankConnections.tr(),
            LocaleKeys.premiumFeatureAiTokens.tr(),
          ],
          cta: cta,
          price: 0,
          priceFormatted: '',
        ),
        PlanEntity(
          id: 'yearly',
          name: LocaleKeys.yearly.tr(),
          interval: LocaleKeys.intervalYear.tr(),
          features: [
            LocaleKeys.premiumFeatureEverythingInMonthly.tr(),
            LocaleKeys.premiumFeatureYearlySavings.tr(),
            LocaleKeys.premiumFeaturePremiumSupport.tr(),
          ],
          cta: cta,
          price: 0,
          priceFormatted: '',
        ),
      ],
    );
  }

  @override
  List<Object?> get props => [
    region,
    currency,
    trialDays,
    freePlanEnabled,
    plans,
  ];
}
