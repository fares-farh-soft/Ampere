import 'package:equatable/equatable.dart';

/// The part of the consumption that fell inside one tier.
class TierCharge extends Equatable {
  const TierCharge({
    required this.tierNumber,
    required this.kwh,
    required this.pricePiasters,
  });

  /// 1-based tier number.
  final int tierNumber;
  final int kwh;
  final int pricePiasters;

  int get costPiasters => kwh * pricePiasters;

  @override
  List<Object?> get props => [tierNumber, kwh, pricePiasters];
}

/// Outcome of a bill calculation.
class BillResult extends Equatable {
  const BillResult({
    required this.kwh,
    required this.charges,
    required this.tierNumber,
    required this.tierStartKwh,
    required this.tierLimitKwh,
    required this.currentPricePiasters,
    required this.nextTierPricePiasters,
    required this.nextTierFlatOnTotal,
    required this.crossingCostPiasters,
  });

  final int kwh;
  final List<TierCharge> charges;

  /// 1-based number of the tier the consumption falls in.
  final int tierNumber;

  /// Upper limit of the previous tier (0 for the first tier).
  final int tierStartKwh;

  /// Inclusive upper limit of the current tier, `null` for the last tier.
  final int? tierLimitKwh;

  final int currentPricePiasters;

  /// Price per kWh of the next tier, `null` when already in the last tier.
  final int? nextTierPricePiasters;

  /// Whether passing the limit makes the whole consumption billed at the
  /// next tier's price.
  final bool nextTierFlatOnTotal;

  /// Extra cost of consuming a single kWh above [tierLimitKwh], `null` when
  /// already in the last tier.
  final int? crossingCostPiasters;

  int get totalPiasters =>
      charges.fold<int>(0, (sum, charge) => sum + charge.costPiasters);

  /// kWh that can still be consumed without leaving the current tier.
  int? get remainingInTierKwh =>
      tierLimitKwh == null ? null : tierLimitKwh! - kwh;

  /// Fraction (0..1) of the current tier already used, `null` for the last
  /// tier which has no upper bound.
  double? get tierProgress {
    final limit = tierLimitKwh;
    if (limit == null) return null;
    final size = limit - tierStartKwh;
    return ((kwh - tierStartKwh) / size).clamp(0.0, 1.0);
  }

  /// Average price actually paid per kWh, in piasters.
  double get averagePiastersPerKwh => kwh == 0 ? 0 : totalPiasters / kwh;

  @override
  List<Object?> get props => [
        kwh,
        charges,
        tierNumber,
        tierStartKwh,
        tierLimitKwh,
        currentPricePiasters,
        nextTierPricePiasters,
        nextTierFlatOnTotal,
        crossingCostPiasters,
      ];
}
