import 'package:trakli/core/constants/plan_constants.dart';

List<String> planFeaturesFromJson(dynamic features) {
  if (features is! List) return const [];
  return [
    for (final item in features)
      if (item is String)
        item
      else if (item is Map && item[PlanFeatureFields.label] is String)
        item[PlanFeatureFields.label] as String,
  ];
}
