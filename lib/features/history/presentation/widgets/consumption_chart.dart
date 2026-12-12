import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/strings.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/history_entry.dart';

/// Bar chart of monthly consumption. Entries must be in chronological order.
class ConsumptionChart extends StatelessWidget {
  const ConsumptionChart({required this.entries, super.key});

  final List<HistoryEntry> entries;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context).textTheme.labelSmall;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final chartHeight = width >= 560 ? 260.0 : 210.0;
        final plotWidth = (width - 44).clamp(120.0, 1200.0);
        final barWidth = entries.isEmpty
            ? 16.0
            : (plotWidth / (entries.length * 2.4)).clamp(10.0, 28.0);
        final labelStep = entries.isEmpty
            ? 1
            : (entries.length * 42 / plotWidth).ceil().clamp(1, 4);

        return SizedBox(
          height: chartHeight,
          // Time flows left to right regardless of the app's RTL direction.
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                gridData: const FlGridData(drawVerticalLine: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) =>
                          Text(meta.formattedValue, style: labelStyle),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= entries.length) {
                          return const SizedBox.shrink();
                        }
                        if (index % labelStep != 0 &&
                            index != entries.length - 1) {
                          return const SizedBox.shrink();
                        }
                        final entry = entries[index];
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            '${entry.month}/${entry.year % 100}',
                            style: labelStyle,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final entry = entries[group.x];
                      return BarTooltipItem(
                        '${S.monthYear(entry.month, entry.year)}\n'
                        '${formatKwh(entry.kwh)} ${S.kwh}\n'
                        '${formatEgp(entry.totalPiasters)} ${S.currency}',
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                ),
                barGroups: [
                  for (var i = 0; i < entries.length; i++)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: entries[i].kwh.toDouble(),
                          width: barWidth,
                          color: scheme.primary,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
