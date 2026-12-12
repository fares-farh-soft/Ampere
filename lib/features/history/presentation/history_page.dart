import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive.dart';
import '../domain/history_entry.dart';
import 'cubit/history_cubit.dart';
import 'widgets/consumption_chart.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  /// Number of most recent months shown in the chart.
  static const int _chartMonths = 12;

  Future<void> _confirmDelete(BuildContext context, HistoryEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(S.deleteTitle),
        content: const Text(S.deleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(S.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(S.delete),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<HistoryCubit>().delete(entry.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(S.historyTitle)),
      body: BlocBuilder<HistoryCubit, HistoryState>(
        builder: (context, state) {
          if (state.status == HistoryStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.entries.isEmpty) return const _EmptyHistory();

          final entries = state.entries;
          final chartEntries = entries.length > _chartMonths
              ? entries.sublist(entries.length - _chartMonths)
              : entries;
          final average =
              entries.fold<int>(0, (sum, e) => sum + e.kwh) ~/ entries.length;
          final highest =
              entries.map((e) => e.kwh).reduce((a, b) => a > b ? a : b);
          final newestFirst = entries.reversed.toList();

          return LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final padding = Responsive.pagePadding(width);
              final isTwoPane = width >= Responsive.mediumMax;

              final statsRow = Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      label: S.average,
                      value: '${formatKwh(average)} ${S.kwh}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatTile(
                      label: S.highest,
                      value: '${formatKwh(highest)} ${S.kwh}',
                    ),
                  ),
                ],
              );

              if (isTwoPane) {
                return ResponsiveCenter(
                  child: Padding(
                    padding: padding,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 6,
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                statsRow,
                                const SizedBox(height: 16),
                                Card(
                                  elevation: 0,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerLow,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          S.chartTitle,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                        const SizedBox(height: 16),
                                        ConsumptionChart(entries: chartEntries),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 5,
                          child: ListView.builder(
                            itemCount: newestFirst.length,
                            itemBuilder: (context, index) => _EntryTile(
                              entry: newestFirst[index],
                              onDelete: () =>
                                  _confirmDelete(context, newestFirst[index]),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ResponsiveCenter(
                child: ListView(
                  padding: padding,
                  children: [
                    statsRow,
                    const SizedBox(height: 16),
                    Text(
                      S.chartTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    ConsumptionChart(entries: chartEntries),
                    const SizedBox(height: 16),
                    for (final entry in newestFirst)
                      _EntryTile(
                        entry: entry,
                        onDelete: () => _confirmDelete(context, entry),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    required this.entry,
    required this.onDelete,
  });

  final HistoryEntry entry;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: ListTile(
        title: Text(S.monthYear(entry.month, entry.year)),
        subtitle: Text('${formatKwh(entry.kwh)} ${S.kwh}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${formatEgp(entry.totalPiasters)} ${S.currency}',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            IconButton(
              tooltip: S.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.secondaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                value,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSecondaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bar_chart_rounded,
              size: 64,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 12),
            Text(
              S.historyEmptyTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              S.historyEmptyBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
