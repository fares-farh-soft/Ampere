/// Number formatting helpers (Western digits with thousands separators).
library;

String _group(String digits) => digits.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );

/// Formats an amount in piasters as pounds, e.g. `110085` -> `1,100.85`.
String formatEgp(int piasters) {
  final negative = piasters < 0;
  final abs = piasters.abs();
  final pounds = _group('${abs ~/ 100}');
  final rest = (abs % 100).toString().padLeft(2, '0');
  return '${negative ? '-' : ''}$pounds.$rest';
}

/// Formats a whole kWh amount, e.g. `1250` -> `1,250`.
String formatKwh(int kwh) => _group('$kwh');

/// Formats a price per kWh given in piasters, e.g. `68` -> `0.68`.
String formatPrice(int piasters) => formatEgp(piasters);

/// Formats an average price (piasters, fractional) as pounds with 2 decimals.
String formatAveragePrice(double piasters) =>
    (piasters / 100).toStringAsFixed(2);
