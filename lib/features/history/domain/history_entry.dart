import 'package:equatable/equatable.dart';

/// A saved monthly bill. One entry per calendar month.
class HistoryEntry extends Equatable {
  const HistoryEntry({
    required this.year,
    required this.month,
    required this.kwh,
    required this.totalPiasters,
  });

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    final month = json['month'] as int;
    if (month < 1 || month > 12) {
      throw FormatException('Invalid month: $month');
    }
    return HistoryEntry(
      year: json['year'] as int,
      month: month,
      kwh: json['kwh'] as int,
      totalPiasters: json['total_piasters'] as int,
    );
  }

  final int year;
  final int month;
  final int kwh;
  final int totalPiasters;

  String get id => '$year-${month.toString().padLeft(2, '0')}';

  /// Monotonic key used for chronological ordering.
  int get sortKey => year * 12 + month;

  Map<String, dynamic> toJson() => {
        'year': year,
        'month': month,
        'kwh': kwh,
        'total_piasters': totalPiasters,
      };

  @override
  List<Object?> get props => [year, month, kwh, totalPiasters];
}
