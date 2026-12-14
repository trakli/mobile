import 'package:trakli/domain/entities/subscription_entity.dart';

const _yearlySavingsLine = 'save with yearly billing';
const _yearlySavingsKey = 'yearly-savings';
final _yearlySavingsPercent = RegExp(r'^save \d+% with yearly billing$');

/// The yearly savings claim is already shown from the store prices. A fixed
/// marketing line from the plans API can disagree with that figure.
bool isYearlySavingsMarketingLine(String feature) {
  final value = feature.trim().toLowerCase();
  return value == _yearlySavingsLine ||
      value == _yearlySavingsKey ||
      _yearlySavingsPercent.hasMatch(value);
}

List<String> planFeatureLines(PlanEntity plan) {
  return [
    for (final feature in plan.features)
      if (!isYearlySavingsMarketingLine(feature)) feature,
  ];
}
