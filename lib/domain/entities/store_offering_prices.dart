import 'package:equatable/equatable.dart';

/// Localized store prices from RevenueCat `offerings.current`.
///
/// Both the formatted strings (shown to the user, already carrying the store's
/// own currency and formatting) and the raw numbers (needed to compare the two
/// plans) come straight from `StoreProduct`, so the saving shown on the paywall
/// is always derived from the prices the store will actually charge.
class StoreOfferingPrices extends Equatable {
  final String? monthlyPriceString;
  final String? yearlyPriceString;

  /// Raw price in the store's currency, used only to compute the saving and
  /// the per-month equivalent.
  final double? monthlyPrice;
  final double? yearlyPrice;

  /// ISO code the store quoted the prices in, needed to format any figure
  /// this app derives rather than displays verbatim.
  final String? currencyCode;

  const StoreOfferingPrices({
    this.monthlyPriceString,
    this.yearlyPriceString,
    this.monthlyPrice,
    this.yearlyPrice,
    this.currencyCode,
  });

  /// What a year of Premium works out to per month once the yearly discount
  /// is taken off — the figure that makes the saving concrete next to a
  /// monthly price. Null when there is no yearly price to divide.
  double? get yearlyPricePerMonth {
    final yearly = yearlyPrice;
    if (yearly == null || yearly <= 0) return null;
    return yearly / 12;
  }

  bool get hasAnyPrice =>
      (monthlyPriceString != null && monthlyPriceString!.isNotEmpty) ||
      (yearlyPriceString != null && yearlyPriceString!.isNotEmpty);

  /// What the yearly plan saves against twelve months of the monthly one, as a
  /// whole percent.
  ///
  /// Null whenever the claim cannot be proven: either price missing, either
  /// price non-positive, or a yearly plan that is not in fact cheaper. The
  /// paywall falls back to a neutral badge in that case rather than advertising
  /// a discount that does not exist.
  int? get yearlySavingsPercent {
    final monthly = monthlyPrice;
    final yearly = yearlyPrice;
    if (monthly == null || yearly == null) return null;
    if (monthly <= 0 || yearly <= 0) return null;

    final twelveMonths = monthly * 12;
    if (yearly >= twelveMonths) return null;

    final percent = ((1 - (yearly / twelveMonths)) * 100).round();
    return percent > 0 ? percent : null;
  }

  @override
  List<Object?> get props => [
        monthlyPriceString,
        yearlyPriceString,
        monthlyPrice,
        yearlyPrice,
        currencyCode,
      ];
}
