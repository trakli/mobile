import 'package:equatable/equatable.dart';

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

  /// Stable identifiers for what the plan includes, e.g. `sync`.
  ///
  /// [features] is localized prose for the paywall and changes with the
  /// request's language, so it can never be tested against. These can.
  final List<String> featureKeys;
  final CtaEntity cta;
  final double price;
  final String priceFormatted;

  const PlanEntity({
    required this.id,
    required this.name,
    required this.interval,
    required this.features,
    this.featureKeys = const [],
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
        featureKeys,
        cta,
        price,
        priceFormatted,
      ];
}

class SubscriptionEntity extends Equatable {
  final OverviewEntity overview;
  final String region;
  final String currency;
  final bool freePlanEnabled;
  final List<PlanEntity> plans;

  const SubscriptionEntity({
    required this.overview,
    required this.region,
    required this.currency,
    required this.freePlanEnabled,
    required this.plans,
  });

  @override
  List<Object?> get props => [
        region,
        currency,
        freePlanEnabled,
        plans,
      ];
}
