import 'dart:math' as math;

import 'bill_result.dart';
import 'tariff.dart';

/// Computes household electricity bills from a [Tariff].
///
/// Pure Dart: no Flutter imports, so it is trivially unit-testable.
class BillCalculator {
  const BillCalculator(this.tariff);

  final Tariff tariff;

  /// Largest consumption accepted, a guard against typing mistakes.
  static const int maxKwh = 9999999;

  BillResult calculate(int kwh) {
    if (kwh < 0 || kwh > maxKwh) {
      throw RangeError.range(kwh, 0, maxKwh, 'kwh');
    }

    final charges = _chargesFor(kwh);
    final tierIndex = _tierIndexFor(kwh);
    final tier = tariff.tiers[tierIndex];
    final limit = tier.upToKwh;

    int? nextPrice;
    var nextFlat = false;
    int? crossingCost;
    if (limit != null) {
      final next = tariff.tiers[tierIndex + 1];
      nextPrice = next.pricePiasters;
      nextFlat = next.flatOnTotal;
      crossingCost = _totalFor(limit + 1) - _totalFor(limit);
    }

    return BillResult(
      kwh: kwh,
      charges: charges,
      tierNumber: tierIndex + 1,
      tierStartKwh: tariff.startOf(tierIndex),
      tierLimitKwh: limit,
      currentPricePiasters: tier.pricePiasters,
      nextTierPricePiasters: nextPrice,
      nextTierFlatOnTotal: nextFlat,
      crossingCostPiasters: crossingCost,
    );
  }

  int _totalFor(int kwh) => _chargesFor(kwh)
      .fold<int>(0, (sum, charge) => sum + charge.costPiasters);

  int _tierIndexFor(int kwh) {
    for (var i = 0; i < tariff.tiers.length; i++) {
      final limit = tariff.tiers[i].upToKwh;
      if (limit == null || kwh <= limit) return i;
    }
    return tariff.tiers.length - 1;
  }

  List<TierCharge> _chargesFor(int kwh) {
    final charges = <TierCharge>[];
    var lower = 0;
    for (var i = 0; i < tariff.tiers.length; i++) {
      if (kwh <= lower) break;

      final tier = tariff.tiers[i];
      final upper = tier.upToKwh;

      if (tier.flatOnTotal) {
        // The whole consumption is billed at this tier's price.
        return [
          TierCharge(
            tierNumber: i + 1,
            kwh: kwh,
            pricePiasters: tier.pricePiasters,
          ),
        ];
      }

      final end = upper == null ? kwh : math.min(kwh, upper);
      charges.add(
        TierCharge(
          tierNumber: i + 1,
          kwh: end - lower,
          pricePiasters: tier.pricePiasters,
        ),
      );
      if (upper == null) break;
      lower = upper;
    }
    return charges;
  }
}
