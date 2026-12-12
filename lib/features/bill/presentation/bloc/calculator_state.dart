part of 'calculator_bloc.dart';

enum CalculatorStatus { loading, ready, failure }

enum InputMode { direct, readings }

/// Validation problems the UI knows how to describe.
enum InputError { readingOrder }

const Object _keep = Object();

class CalculatorState extends Equatable {
  const CalculatorState({
    this.status = CalculatorStatus.loading,
    this.mode = InputMode.direct,
    this.consumptionText = '',
    this.previousText = '',
    this.currentText = '',
    this.tariff,
    this.result,
    this.error,
  });

  final CalculatorStatus status;
  final InputMode mode;
  final String consumptionText;
  final String previousText;
  final String currentText;
  final Tariff? tariff;

  /// `null` until the input is complete and valid.
  final BillResult? result;
  final InputError? error;

  /// [result] and [error] are replaced as given (including with `null`) only
  /// when passed explicitly; otherwise they keep their current value.
  CalculatorState copyWith({
    CalculatorStatus? status,
    InputMode? mode,
    String? consumptionText,
    String? previousText,
    String? currentText,
    Tariff? tariff,
    Object? result = _keep,
    Object? error = _keep,
  }) {
    return CalculatorState(
      status: status ?? this.status,
      mode: mode ?? this.mode,
      consumptionText: consumptionText ?? this.consumptionText,
      previousText: previousText ?? this.previousText,
      currentText: currentText ?? this.currentText,
      tariff: tariff ?? this.tariff,
      result: identical(result, _keep) ? this.result : result as BillResult?,
      error: identical(error, _keep) ? this.error : error as InputError?,
    );
  }

  @override
  List<Object?> get props => [
        status,
        mode,
        consumptionText,
        previousText,
        currentText,
        tariff,
        result,
        error,
      ];
}
