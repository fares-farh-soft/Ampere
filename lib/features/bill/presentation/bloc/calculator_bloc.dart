import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/number_parser.dart';
import '../../data/tariff_repository.dart';
import '../../domain/bill_calculator.dart';
import '../../domain/bill_result.dart';
import '../../domain/tariff.dart';

part 'calculator_event.dart';
part 'calculator_state.dart';

class CalculatorBloc extends Bloc<CalculatorEvent, CalculatorState> {
  CalculatorBloc({required TariffRepository tariffRepository})
      : _tariffRepository = tariffRepository,
        super(const CalculatorState()) {
    on<CalculatorStarted>(_onStarted);
    on<InputModeChanged>(
      (event, emit) => emit(_recompute(state.copyWith(mode: event.mode))),
    );
    on<ConsumptionChanged>(
      (event, emit) =>
          emit(_recompute(state.copyWith(consumptionText: event.text))),
    );
    on<PreviousReadingChanged>(
      (event, emit) =>
          emit(_recompute(state.copyWith(previousText: event.text))),
    );
    on<CurrentReadingChanged>(
      (event, emit) =>
          emit(_recompute(state.copyWith(currentText: event.text))),
    );
  }

  final TariffRepository _tariffRepository;

  Future<void> _onStarted(
    CalculatorStarted event,
    Emitter<CalculatorState> emit,
  ) async {
    emit(state.copyWith(status: CalculatorStatus.loading));
    try {
      final tariff = await _tariffRepository.load();
      emit(
        _recompute(
          state.copyWith(status: CalculatorStatus.ready, tariff: tariff),
        ),
      );
    } on Object {
      emit(state.copyWith(status: CalculatorStatus.failure));
    }
  }

  /// Derives [CalculatorState.result] and [CalculatorState.error] from the
  /// raw input in [s].
  CalculatorState _recompute(CalculatorState s) {
    final tariff = s.tariff;
    if (tariff == null) return s;

    int? kwh;
    InputError? error;
    switch (s.mode) {
      case InputMode.direct:
        kwh = parseWholeNumber(s.consumptionText);
      case InputMode.readings:
        final previous = parseWholeNumber(s.previousText);
        final current = parseWholeNumber(s.currentText);
        if (previous != null && current != null) {
          if (current < previous) {
            error = InputError.readingOrder;
          } else {
            kwh = current - previous;
          }
        }
    }

    final result = kwh == null ? null : BillCalculator(tariff).calculate(kwh);
    return s.copyWith(result: result, error: error);
  }
}
