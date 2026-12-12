import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:Ampere/features/bill/domain/tariff.dart';

import '../support/test_tariff.dart';

void main() {
  group('Tariff validation', () {
    Tariff build(List<TariffTier> tiers) => Tariff(
          id: 't',
          effectiveFrom: DateTime(2026),
          sourceNote: '',
          tiers: tiers,
        );

    test('accepts a well formed tariff', () {
      expect(buildTestTariff().tiers, hasLength(7));
    });

    test('rejects an empty tariff', () {
      expect(() => build(const []), throwsArgumentError);
    });

    test('rejects limits that are not strictly increasing', () {
      expect(
        () => build(const [
          TariffTier(upToKwh: 100, pricePiasters: 50),
          TariffTier(upToKwh: 100, pricePiasters: 60),
          TariffTier(pricePiasters: 70),
        ]),
        throwsArgumentError,
      );
    });

    test('rejects a closed last tier', () {
      expect(
        () => build(const [
          TariffTier(upToKwh: 100, pricePiasters: 50),
          TariffTier(upToKwh: 200, pricePiasters: 60),
        ]),
        throwsArgumentError,
      );
    });

    test('rejects an open tier before the last one', () {
      expect(
        () => build(const [
          TariffTier(pricePiasters: 50),
          TariffTier(pricePiasters: 60),
        ]),
        throwsArgumentError,
      );
    });

    test('rejects non positive prices', () {
      expect(
        () => build(const [TariffTier(pricePiasters: 0)]),
        throwsArgumentError,
      );
    });

    test('rejects flat billing on a tier that is not the last', () {
      expect(
        () => build(const [
          TariffTier(upToKwh: 100, pricePiasters: 50, flatOnTotal: true),
          TariffTier(pricePiasters: 60),
        ]),
        throwsArgumentError,
      );
    });

    test('startOf returns the previous limit', () {
      final tariff = buildTestTariff();
      expect(tariff.startOf(0), 0);
      expect(tariff.startOf(1), 50);
      expect(tariff.startOf(6), 1000);
    });
  });

  group('bundled tariff asset', () {
    late Tariff tariff;

    setUpAll(() {
      final file = File('assets/tariff/egypt_residential_2026_08.json');
      tariff = Tariff.fromJson(
        jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
      );
    });

    test('is valid and matches the August 2026 household prices', () {
      expect(tariff.tiers, buildTestTariff().tiers);
      expect(tariff.effectiveFrom, DateTime(2026, 8));
    });
  });
}
