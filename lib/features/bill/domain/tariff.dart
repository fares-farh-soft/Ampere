import 'package:equatable/equatable.dart';

/// One consumption bracket of a tariff.
///
/// Prices are stored in piasters (1 EGP = 100 piasters) as integers so that
/// bills never suffer from floating point rounding errors.
class TariffTier extends Equatable {
  const TariffTier({
    required this.pricePiasters,
    this.upToKwh,
    this.flatOnTotal = false,
  });

  factory TariffTier.fromJson(Map<String, dynamic> json) {
    return TariffTier(
      upToKwh: json['up_to_kwh'] as int?,
      pricePiasters: json['price_piasters'] as int,
      flatOnTotal: json['flat_on_total'] as bool? ?? false,
    );
  }

  /// Inclusive upper bound of the bracket in kWh, or `null` for the last,
  /// open-ended bracket.
  final int? upToKwh;

  /// Price of one kWh inside this bracket, in piasters.
  final int pricePiasters;

  /// When `true` and consumption reaches this bracket, the *entire*
  /// consumption (not only the part inside the bracket) is billed at
  /// [pricePiasters]. Only allowed on the last bracket.
  final bool flatOnTotal;

  @override
  List<Object?> get props => [upToKwh, pricePiasters, flatOnTotal];
}

/// A complete, validated residential tariff.
class Tariff extends Equatable {
  Tariff({
    required this.id,
    required this.effectiveFrom,
    required this.sourceNote,
    required List<TariffTier> tiers,
  }) : tiers = List.unmodifiable(tiers) {
    _validate(this.tiers);
  }

  factory Tariff.fromJson(Map<String, dynamic> json) {
    final rawTiers = json['tiers'] as List<dynamic>;
    return Tariff(
      id: json['id'] as String,
      effectiveFrom: DateTime.parse(json['effective_from'] as String),
      sourceNote: json['source_note'] as String? ?? '',
      tiers: rawTiers
          .map((tier) => TariffTier.fromJson(tier as Map<String, dynamic>))
          .toList(),
    );
  }

  final String id;
  final DateTime effectiveFrom;
  final String sourceNote;
  final List<TariffTier> tiers;

  /// The kWh limit of the previous bracket (0 for the first bracket).
  /// A bracket covers `startOf(i) + 1` up to `tiers[i].upToKwh`.
  int startOf(int index) => index == 0 ? 0 : tiers[index - 1].upToKwh!;

  static void _validate(List<TariffTier> tiers) {
    if (tiers.isEmpty) {
      throw ArgumentError('A tariff must contain at least one tier.');
    }
    var previousLimit = 0;
    for (var i = 0; i < tiers.length; i++) {
      final tier = tiers[i];
      final isLast = i == tiers.length - 1;
      if (tier.pricePiasters <= 0) {
        throw ArgumentError('Tier ${i + 1}: price must be positive.');
      }
      if (isLast) {
        if (tier.upToKwh != null) {
          throw ArgumentError('The last tier must be open-ended.');
        }
      } else {
        final limit = tier.upToKwh;
        if (limit == null || limit <= previousLimit) {
          throw ArgumentError(
            'Tier ${i + 1}: limits must be strictly increasing.',
          );
        }
        if (tier.flatOnTotal) {
          throw ArgumentError('Only the last tier may be flat on total.');
        }
        previousLimit = limit;
      }
    }
  }

  @override
  List<Object?> get props => [id, effectiveFrom, sourceNote, tiers];
}
