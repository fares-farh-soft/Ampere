import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:Ampere/features/bill/presentation/bloc/calculator_bloc.dart';

import '../support/test_tariff.dart';

void main() {
  final readyState = CalculatorState(
    status: CalculatorStatus.ready,
    tariff: buildTestTariff(),
  );

  group('CalculatorBloc loading', () {
    blocTest<CalculatorBloc, CalculatorState>(
      'loads the tariff and becomes ready',
      build: () => CalculatorBloc(tariffRepository: FakeTariffRepository()),
      act: (bloc) => bloc.add(const CalculatorStarted()),
      expect: () => [
        isA<CalculatorState>()
            .having((s) => s.status, 'status', CalculatorStatus.ready)
            .having((s) => s.tariff, 'tariff', isNotNull),
      ],
    );

    blocTest<CalculatorBloc, CalculatorState>(
      'reports failure when the tariff cannot be loaded',
      build: () =>
          CalculatorBloc(tariffRepository: FakeTariffRepository(fail: true)),
      act: (bloc) => bloc.add(const CalculatorStarted()),
      expect: () => [
        isA<CalculatorState>()
            .having((s) => s.status, 'status', CalculatorStatus.failure),
      ],
    );
  });

  group('CalculatorBloc direct input', () {
    blocTest<CalculatorBloc, CalculatorState>(
      'computes the bill for a typed consumption',
      build: () => CalculatorBloc(tariffRepository: FakeTariffRepository()),
      seed: () => readyState,
      act: (bloc) => bloc.add(const ConsumptionChanged('100')),
      expect: () => [
        isA<CalculatorState>()
            .having((s) => s.result?.totalPiasters, 'total', 7750)
            .having((s) => s.error, 'error', isNull),
      ],
    );

    blocTest<CalculatorBloc, CalculatorState>(
      'accepts Arabic-Indic digits',
      build: () => CalculatorBloc(tariffRepository: FakeTariffRepository()),
      seed: () => readyState,
      act: (bloc) => bloc.add(const ConsumptionChanged('١٠٠')),
      expect: () => [
        isA<CalculatorState>()
            .having((s) => s.result?.totalPiasters, 'total', 7750),
      ],
    );

    blocTest<CalculatorBloc, CalculatorState>(
      'clears the result when the field is emptied',
      build: () => CalculatorBloc(tariffRepository: FakeTariffRepository()),
      seed: () => readyState,
      act: (bloc) => bloc
        ..add(const ConsumptionChanged('100'))
        ..add(const ConsumptionChanged('')),
      expect: () => [
        isA<CalculatorState>().having((s) => s.result, 'result', isNotNull),
        isA<CalculatorState>().having((s) => s.result, 'result', isNull),
      ],
    );
  });

  group('CalculatorBloc meter readings', () {
    blocTest<CalculatorBloc, CalculatorState>(
      'bills the difference between the two readings',
      build: () => CalculatorBloc(tariffRepository: FakeTariffRepository()),
      seed: () => readyState,
      act: (bloc) => bloc
        ..add(const InputModeChanged(InputMode.readings))
        ..add(const PreviousReadingChanged('1000'))
        ..add(const CurrentReadingChanged('1100')),
      verify: (bloc) {
        expect(bloc.state.result?.kwh, 100);
        expect(bloc.state.result?.totalPiasters, 7750);
        expect(bloc.state.error, isNull);
      },
    );

    blocTest<CalculatorBloc, CalculatorState>(
      'flags a current reading lower than the previous one',
      build: () => CalculatorBloc(tariffRepository: FakeTariffRepository()),
      seed: () => readyState,
      act: (bloc) => bloc
        ..add(const InputModeChanged(InputMode.readings))
        ..add(const PreviousReadingChanged('500'))
        ..add(const CurrentReadingChanged('400')),
      verify: (bloc) {
        expect(bloc.state.result, isNull);
        expect(bloc.state.error, InputError.readingOrder);
      },
    );

    blocTest<CalculatorBloc, CalculatorState>(
      'switching modes recomputes from the matching inputs',
      build: () => CalculatorBloc(tariffRepository: FakeTariffRepository()),
      seed: () => readyState,
      act: (bloc) => bloc
        ..add(const ConsumptionChanged('50'))
        ..add(const InputModeChanged(InputMode.readings))
        ..add(const InputModeChanged(InputMode.direct)),
      expect: () => [
        // Direct mode with 50 kWh typed.
        isA<CalculatorState>().having((s) => s.result?.kwh, 'kwh', 50),
        // Readings mode: the reading fields are still empty.
        isA<CalculatorState>().having((s) => s.result, 'result', isNull),
        // Back to direct mode: the typed consumption is used again.
        isA<CalculatorState>().having((s) => s.result?.kwh, 'kwh', 50),
      ],
    );
  });
}
