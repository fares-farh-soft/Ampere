import 'package:flutter_test/flutter_test.dart';
import 'package:Ampere/features/bill/domain/bill_calculator.dart';
import 'package:Ampere/features/bill/domain/bill_result.dart';

import '../support/test_tariff.dart';

void main() {
  final calculator = BillCalculator(buildTestTariff());

  group('BillCalculator totals', () {
    // kWh -> expected bill in piasters (flat billing above 1000 kWh).
    const expected = <int, int>{
      0: 0,
      1: 68,
      50: 3400,
      51: 3487,
      100: 7750,
      101: 7856,
      200: 18350,
      201: 18524,
      350: 44450,
      351: 44668,
      650: 109850,
      651: 110085,
      1000: 192100,
      1001: 289289,
      1500: 433500,
    };

    expected.forEach((kwh, total) {
      test('$kwh kWh costs $total piasters', () {
        expect(calculator.calculate(kwh).totalPiasters, total);
      });
    });

    test('bill strictly increases with every extra kWh', () {
      var previous = calculator.calculate(0).totalPiasters;
      for (var kwh = 1; kwh <= 2000; kwh++) {
        final total = calculator.calculate(kwh).totalPiasters;
        expect(total, greaterThan(previous), reason: 'at $kwh kWh');
        previous = total;
      }
    });
  });

  group('BillCalculator breakdown', () {
    test('zero consumption has no charges and sits in the first tier', () {
      final result = calculator.calculate(0);
      expect(result.charges, isEmpty);
      expect(result.tierNumber, 1);
    });

    test('splits consumption across tiers', () {
      final result = calculator.calculate(101);
      expect(result.charges, const [
        TierCharge(tierNumber: 1, kwh: 50, pricePiasters: 68),
        TierCharge(tierNumber: 2, kwh: 50, pricePiasters: 87),
        TierCharge(tierNumber: 3, kwh: 1, pricePiasters: 106),
      ]);
      expect(result.tierNumber, 3);
    });

    test('the limit itself still belongs to the lower tier', () {
      expect(calculator.calculate(50).tierNumber, 1);
      expect(calculator.calculate(51).tierNumber, 2);
      expect(calculator.calculate(1000).tierNumber, 6);
      expect(calculator.calculate(1001).tierNumber, 7);
    });

    test('flat top tier bills the whole consumption in one line', () {
      final result = calculator.calculate(1200);
      expect(result.charges, const [
        TierCharge(tierNumber: 7, kwh: 1200, pricePiasters: 289),
      ]);
    });

    test('charges always add up to the total', () {
      for (final kwh in [0, 7, 99, 340, 777, 1000, 1234]) {
        final result = calculator.calculate(kwh);
        final sum = result.charges.fold<int>(0, (s, c) => s + c.costPiasters);
        expect(sum, result.totalPiasters);
        expect(
          result.charges.fold<int>(0, (s, c) => s + c.kwh),
          kwh,
        );
      }
    });
  });

  group('BillCalculator tier hints', () {
    test('remaining kWh and progress inside a tier', () {
      final result = calculator.calculate(75); // tier 2: 51..100
      expect(result.tierStartKwh, 50);
      expect(result.tierLimitKwh, 100);
      expect(result.remainingInTierKwh, 25);
      expect(result.tierProgress, 0.5);
      expect(result.currentPricePiasters, 87);
      expect(result.nextTierPricePiasters, 106);
    });

    test('last tier has no remaining kWh or progress', () {
      final result = calculator.calculate(1500);
      expect(result.tierLimitKwh, isNull);
      expect(result.remainingInTierKwh, isNull);
      expect(result.tierProgress, isNull);
      expect(result.nextTierPricePiasters, isNull);
      expect(result.crossingCostPiasters, isNull);
    });

    test('crossing cost is the marginal price for normal tiers', () {
      final result = calculator.calculate(100);
      expect(result.remainingInTierKwh, 0);
      expect(result.crossingCostPiasters, 106);
      expect(result.nextTierFlatOnTotal, isFalse);
    });

    test('crossing into the flat tier re-prices the whole consumption', () {
      final result = calculator.calculate(1000);
      // 1001 kWh * 289 - 192100 = 97189 piasters (971.89 EGP).
      expect(result.crossingCostPiasters, 97189);
      expect(result.nextTierFlatOnTotal, isTrue);
    });

    test('average price is total divided by consumption', () {
      final result = calculator.calculate(100);
      expect(result.averagePiastersPerKwh, 77.5);
      expect(calculator.calculate(0).averagePiastersPerKwh, 0);
    });
  });

  group('BillCalculator progressive top tier', () {
    final progressive = BillCalculator(buildTestTariff(flatTopTier: false));

    test('only the part above 1000 kWh is billed at the top price', () {
      expect(progressive.calculate(1001).totalPiasters, 192389);
      expect(progressive.calculate(1500).totalPiasters, 336600);
    });

    test('crossing cost equals the top marginal price', () {
      expect(progressive.calculate(1000).crossingCostPiasters, 289);
    });
  });

  group('BillCalculator input validation', () {
    test('rejects negative consumption', () {
      expect(() => calculator.calculate(-1), throwsRangeError);
    });

    test('rejects absurdly large consumption', () {
      expect(
        () => calculator.calculate(BillCalculator.maxKwh + 1),
        throwsRangeError,
      );
    });
  });
}
