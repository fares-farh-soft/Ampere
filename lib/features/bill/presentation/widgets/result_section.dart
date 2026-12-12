import 'package:flutter/material.dart';

import '../../../../core/l10n/strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/bill_result.dart';

/// Big headline card with the total, tier and usage progress.
class ResultCard extends StatelessWidget {
  const ResultCard({
    required this.result,
    required this.tierCount,
    super.key,
  });

  final BillResult result;
  final int tierCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final progress = result.tierProgress;
    final color = AppTheme.tierColor(result.tierNumber, tierCount);

    return Card(
      elevation: 0,
      color: scheme.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              S.estimatedBill,
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                '${formatEgp(result.totalPiasters)} ${S.currency}',
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                Chip(
                  avatar: const Icon(Icons.bolt, size: 18),
                  label: Text('${formatKwh(result.kwh)} ${S.kwh}'),
                  visualDensity: VisualDensity.compact,
                ),
                Chip(
                  avatar: Icon(Icons.layers, size: 18, color: color),
                  label: Text(S.tierNumber(result.tierNumber)),
                  visualDensity: VisualDensity.compact,
                ),
                if (result.kwh > 0)
                  Chip(
                    label: Text(S.averagePrice(result.averagePiastersPerKwh)),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            if (progress != null) ...[
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                borderRadius: BorderRadius.circular(8),
                color: color,
                backgroundColor: scheme.surface.withValues(alpha: 0.6),
              ),
              const SizedBox(height: 6),
              Text(
                S.tierProgress(
                  result.tierNumber,
                  result.tierStartKwh + 1,
                  result.tierLimitKwh!,
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Tells the user how far they are from the next, more expensive tier.
class TierHint extends StatelessWidget {
  const TierHint({required this.result, super.key});

  final BillResult result;

  /// Within this many kWh of the limit the hint is highlighted.
  static const int _warnWithinKwh = 25;

  @override
  Widget build(BuildContext context) {
    final remaining = result.remainingInTierKwh;
    final nextPrice = result.nextTierPricePiasters;
    final crossing = result.crossingCostPiasters;
    if (result.kwh == 0 ||
        remaining == null ||
        nextPrice == null ||
        crossing == null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final urgent = remaining <= _warnWithinKwh;
    final background =
        urgent ? scheme.errorContainer : scheme.surfaceContainerHighest;
    final foreground =
        urgent ? scheme.onErrorContainer : scheme.onSurfaceVariant;

    return Card(
      elevation: 0,
      color: background,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              urgent ? Icons.warning_amber_rounded : Icons.info_outline,
              color: foreground,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.remainingInTier(remaining, result.tierNumber),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    result.nextTierFlatOnTotal
                        ? S.nextTierFlat(nextPrice, crossing)
                        : S.nextTierMarginal(nextPrice),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: foreground,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Per tier cost table.
class TierBreakdown extends StatelessWidget {
  const TierBreakdown({
    required this.result,
    required this.tierCount,
    super.key,
  });

  final BillResult result;
  final int tierCount;

  @override
  Widget build(BuildContext context) {
    if (result.charges.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(S.breakdown, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            for (final charge in result.charges)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppTheme.tierColor(charge.tierNumber, tierCount),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(S.tierNumber(charge.tierNumber)),
                          Text(
                            '${formatKwh(charge.kwh)} ${S.kwh} × '
                            '${formatPrice(charge.pricePiasters)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${formatEgp(charge.costPiasters)} ${S.currency}',
                      style: theme.textTheme.titleSmall,
                    ),
                  ],
                ),
              ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(S.total, style: theme.textTheme.titleMedium),
                ),
                Text(
                  '${formatEgp(result.totalPiasters)} ${S.currency}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
