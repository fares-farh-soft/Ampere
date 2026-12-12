import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const Color _seed = Color(0xFF1565C0);

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      appBarTheme: const AppBarTheme(centerTitle: true),
    );
  }

  static const List<Color> _tierPalette = [
    Color(0xFF2E7D32),
    Color(0xFF66BB6A),
    Color(0xFFAFB42B),
    Color(0xFFFBC02D),
    Color(0xFFF57C00),
    Color(0xFFE64A19),
    Color(0xFFC62828),
  ];

  /// Green (cheap) to red (expensive) colour for a 1-based tier number.
  static Color tierColor(int tierNumber, int tierCount) {
    if (tierCount <= 1) return _tierPalette.first;
    final position = (tierNumber - 1) / (tierCount - 1);
    final index = (position * (_tierPalette.length - 1)).round();
    return _tierPalette[index.clamp(0, _tierPalette.length - 1)];
  }
}
