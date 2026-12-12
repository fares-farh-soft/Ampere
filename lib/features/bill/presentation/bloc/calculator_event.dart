part of 'calculator_bloc.dart';

sealed class CalculatorEvent extends Equatable {
  const CalculatorEvent();

  @override
  List<Object?> get props => [];
}

/// Loads the tariff. Also used to retry after a failure.
final class CalculatorStarted extends CalculatorEvent {
  const CalculatorStarted();
}

final class InputModeChanged extends CalculatorEvent {
  const InputModeChanged(this.mode);

  final InputMode mode;

  @override
  List<Object?> get props => [mode];
}

final class ConsumptionChanged extends CalculatorEvent {
  const ConsumptionChanged(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

final class PreviousReadingChanged extends CalculatorEvent {
  const PreviousReadingChanged(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

final class CurrentReadingChanged extends CalculatorEvent {
  const CurrentReadingChanged(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}
