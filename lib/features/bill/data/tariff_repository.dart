import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/tariff.dart';

abstract interface class TariffRepository {
  Future<Tariff> load();
}

/// Loads the tariff bundled with the app as a JSON asset.
///
/// Keeping prices in an asset (and not in code) means a tariff change only
/// requires editing one file.
class AssetTariffRepository implements TariffRepository {
  AssetTariffRepository({
    AssetBundle? bundle,
    this.assetPath = defaultAssetPath,
  }) : _bundle = bundle ?? rootBundle;

  static const String defaultAssetPath =
      'assets/tariff/egypt_residential_2026_08.json';

  final AssetBundle _bundle;
  final String assetPath;

  @override
  Future<Tariff> load() async {
    final raw = await _bundle.loadString(assetPath);
    return Tariff.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}
