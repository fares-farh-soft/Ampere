/// Parses user typed whole numbers, accepting both Western (0-9) and
/// Arabic-Indic (٠-٩) digits plus common thousands separators.
///
/// Returns `null` for empty or invalid input, or for numbers longer than
/// seven digits.
int? parseWholeNumber(String input) {
  const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    final char = String.fromCharCode(rune);
    final arabicIndex = arabicIndic.indexOf(char);
    if (arabicIndex >= 0) {
      buffer.write(arabicIndex);
    } else if (rune >= 0x30 && rune <= 0x39) {
      buffer.write(char);
    } else if (char == ',' || char == '٬' || char == ' ') {
      continue;
    } else {
      return null;
    }
  }
  final digits = buffer.toString();
  if (digits.isEmpty || digits.length > 7) return null;
  return int.parse(digits);
}
