import 'package:equatable/equatable.dart';

/// Localized store prices from RevenueCat `offerings.current`.
class StoreOfferingPrices extends Equatable {
  final String? monthlyPriceString;
  final String? yearlyPriceString;

  const StoreOfferingPrices({
    this.monthlyPriceString,
    this.yearlyPriceString,
  });

  bool get hasAnyPrice =>
      (monthlyPriceString != null && monthlyPriceString!.isNotEmpty) ||
      (yearlyPriceString != null && yearlyPriceString!.isNotEmpty);

  @override
  List<Object?> get props => [monthlyPriceString, yearlyPriceString];
}
