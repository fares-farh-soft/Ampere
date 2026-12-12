import 'package:Ampere/features/bill/data/tariff_repository.dart';
import 'package:Ampere/features/bill/domain/tariff.dart';

/// The August 2026 household tariff, built in code so calculator tests do not
/// depend on the JSON asset (the asset has its own test).
Tariff buildTestTariff({bool flatTopTier = true}) {
  return Tariff(
    id: 'test',
    effectiveFrom: DateTime(2026, 8),
    sourceNote: 'test',
    tiers: [
      const TariffTier(upToKwh: 50, pricePiasters: 68),
      const TariffTier(upToKwh: 100, pricePiasters: 87),
      const TariffTier(upToKwh: 200, pricePiasters: 106),
      const TariffTier(upToKwh: 350, pricePiasters: 174),
      const TariffTier(upToKwh: 650, pricePiasters: 218),
      const TariffTier(upToKwh: 1000, pricePiasters: 235),
      TariffTier(pricePiasters: 289, flatOnTotal: flatTopTier),
    ],
  );
}

class FakeTariffRepository implements TariffRepository {
  FakeTariffRepository({this.fail = false});

  final bool fail;

  @override
  Future<Tariff> load() async {
    if (fail) throw StateError('boom');
    return buildTestTariff();
  }
}
