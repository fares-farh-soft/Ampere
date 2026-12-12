import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/strings.dart';
import '../../../../core/utils/responsive.dart';
import '../../../history/domain/history_entry.dart';
import '../../../history/presentation/cubit/history_cubit.dart';
import '../../../history/presentation/widgets/month_picker_dialog.dart';
import '../../domain/bill_result.dart';
import '../bloc/calculator_bloc.dart';
import '../widgets/result_section.dart';

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  // Controllers live here so typed text survives switching between modes.
  final _consumption = TextEditingController();
  final _previous = TextEditingController();
  final _current = TextEditingController();

  static final _digitsOnly = <TextInputFormatter>[
    FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩]')),
    LengthLimitingTextInputFormatter(7),
  ];

  @override
  void dispose() {
    _consumption.dispose();
    _previous.dispose();
    _current.dispose();
    super.dispose();
  }

  Future<void> _save(BillResult result) async {
    final picked = await showDialog<DateTime>(
      context: context,
      builder: (_) => const MonthPickerDialog(),
    );
    if (picked == null || !mounted) return;

    await context.read<HistoryCubit>().save(
          HistoryEntry(
            year: picked.year,
            month: picked.month,
            kwh: result.kwh,
            totalPiasters: result.totalPiasters,
          ),
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(S.savedFor(picked.month, picked.year))),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(S.appName)),
      body: BlocBuilder<CalculatorBloc, CalculatorState>(
        builder: (context, state) {
          switch (state.status) {
            case CalculatorStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case CalculatorStatus.failure:
              return _LoadError(
                onRetry: () => context
                    .read<CalculatorBloc>()
                    .add(const CalculatorStarted()),
              );
            case CalculatorStatus.ready:
              return _buildContent(context, state);
          }
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, CalculatorState state) {
    final bloc = context.read<CalculatorBloc>();
    final result = state.result;
    final tierCount = state.tariff!.tiers.length;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: LayoutBuilder(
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
                    Expanded(
                      flex: 5,
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildModeSelector(bloc, state),
                            const SizedBox(height: 16),
                            ..._buildInputs(bloc, state),
                            if (result != null) ...[
                              const SizedBox(height: 16),
                              TierHint(result: result),
                              if (result.kwh > 0) ...[
                                const SizedBox(height: 16),
                                FilledButton.tonalIcon(
                                  onPressed: () => _save(result),
                                  icon: const Icon(Icons.bookmark_add_outlined),
                                  label: const Text(S.saveToHistory),
                                ),
                              ],
                            ],
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 6,
                      child: SingleChildScrollView(
                        child: result == null
                            ? Card(
                                elevation: 0,
                                color: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerLow,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 48,
                                  ),
                                  child: _EmptyHint(),
                                ),
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  ResultCard(
                                    result: result,
                                    tierCount: tierCount,
                                  ),
                                  const SizedBox(height: 12),
                                  TierBreakdown(
                                    result: result,
                                    tierCount: tierCount,
                                  ),
                                  const SizedBox(height: 24),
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
                _buildModeSelector(bloc, state),
                const SizedBox(height: 16),
                ..._buildInputs(bloc, state),
                const SizedBox(height: 20),
                if (result == null)
                  const _EmptyHint()
                else ...[
                  ResultCard(result: result, tierCount: tierCount),
                  const SizedBox(height: 12),
                  TierHint(result: result),
                  const SizedBox(height: 12),
                  TierBreakdown(result: result, tierCount: tierCount),
                  if (result.kwh > 0) ...[
                    const SizedBox(height: 16),
                    FilledButton.tonalIcon(
                      onPressed: () => _save(result),
                      icon: const Icon(Icons.bookmark_add_outlined),
                      label: const Text(S.saveToHistory),
                    ),
                  ],
                ],
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildModeSelector(CalculatorBloc bloc, CalculatorState state) {
    return SegmentedButton<InputMode>(
      segments: const [
        ButtonSegment(
          value: InputMode.direct,
          label: Text(
            S.modeDirect,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          icon: Icon(Icons.bolt),
        ),
        ButtonSegment(
          value: InputMode.readings,
          label: Text(
            S.modeReadings,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          icon: Icon(Icons.speed),
        ),
      ],
      selected: {state.mode},
      onSelectionChanged: (selection) =>
          bloc.add(InputModeChanged(selection.first)),
    );
  }

  List<Widget> _buildInputs(CalculatorBloc bloc, CalculatorState state) {
    if (state.mode == InputMode.direct) {
      return [
        _NumberField(
          controller: _consumption,
          label: S.consumptionLabel,
          suffix: S.kwh,
          formatters: _digitsOnly,
          onChanged: (text) => bloc.add(ConsumptionChanged(text)),
        ),
      ];
    }

    return [
      _NumberField(
        controller: _previous,
        label: S.previousReading,
        formatters: _digitsOnly,
        action: TextInputAction.next,
        onChanged: (text) => bloc.add(PreviousReadingChanged(text)),
      ),
      const SizedBox(height: 12),
      _NumberField(
        controller: _current,
        label: S.currentReading,
        formatters: _digitsOnly,
        errorText:
            state.error == InputError.readingOrder ? S.readingOrderError : null,
        onChanged: (text) => bloc.add(CurrentReadingChanged(text)),
      ),
    ];
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.controller,
    required this.label,
    required this.formatters,
    required this.onChanged,
    this.suffix,
    this.errorText,
    this.action = TextInputAction.done,
  });

  final TextEditingController controller;
  final String label;
  final String? suffix;
  final String? errorText;
  final TextInputAction action;
  final List<TextInputFormatter> formatters;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      textInputAction: action,
      inputFormatters: formatters,
      onChanged: onChanged,
      style: Theme.of(context).textTheme.titleLarge,
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
        errorText: errorText,
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(
            Icons.electric_bolt,
            size: 56,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(
            S.emptyHint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(S.loadFailed),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const Text(S.retry)),
        ],
      ),
    );
  }
}
