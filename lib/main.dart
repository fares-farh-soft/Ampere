import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'features/bill/data/tariff_repository.dart';
import 'features/history/data/history_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    App(
      tariffRepository: AssetTariffRepository(),
      historyRepository: SharedPrefsHistoryRepository(prefs),
    ),
  );
}
