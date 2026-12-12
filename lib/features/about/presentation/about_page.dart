import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive.dart';
import '../../bill/domain/tariff.dart';
import '../../bill/presentation/bloc/calculator_bloc.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tariff = context.select((CalculatorBloc bloc) => bloc.state.tariff);

    return Scaffold(
      appBar: AppBar(title: const Text(S.aboutTitle)),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final padding = Responsive.pagePadding(width);
          final isTwoPane = width >= Responsive.mediumMax;

          if (isTwoPane) {
            return ResponsiveCenter(
              child: Padding(
                padding: padding,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (tariff != null) ...[
                      Expanded(
                        flex: 6,
                        child: SingleChildScrollView(
                          child: _TariffCard(tariff: tariff),
                        ),
                      ),
                      const SizedBox(width: 24),
                    ],
                    Expanded(
                      flex: 5,
                      child: const SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _DisclaimerCard(),
                            SizedBox(height: 12),
                            _PrivacyNote(),
                          ],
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
                if (tariff != null) ...[
                  _TariffCard(tariff: tariff),
                  const SizedBox(height: 12),
                ],
                const _DisclaimerCard(),
                const SizedBox(height: 12),
                const _PrivacyNote(),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TariffCard extends StatelessWidget {
  const _TariffCard({required this.tariff});

  final Tariff tariff;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              S.tariffTitle,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              '${S.tariffEffective} '
              '${S.monthYear(tariff.effectiveFrom.month, tariff.effectiveFrom.year)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < tariff.tiers.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppTheme.tierColor(
                          i + 1,
                          tariff.tiers.length,
                        ),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        S.tierRange(
                          tariff.startOf(i) + 1,
                          tariff.tiers[i].upToKwh,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${formatPrice(tariff.tiers[i].pricePiasters)}'
                      ' ${S.priceUnit}',
                      style: theme.textTheme.titleSmall,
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

class _DisclaimerCard extends StatelessWidget {
  const _DisclaimerCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.tertiaryContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              S.disclaimerTitle,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onTertiaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              S.disclaimer,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onTertiaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      S.privacyNote,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
