import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/l10n/strings.dart';
import 'core/theme/app_theme.dart';
import 'features/bill/data/tariff_repository.dart';
import 'features/bill/presentation/bloc/calculator_bloc.dart';
import 'features/history/data/history_repository.dart';
import 'features/history/presentation/cubit/history_cubit.dart';
import 'features/startup/presentation/startup_screen.dart';

class App extends StatelessWidget {
  const App({
    required this.tariffRepository,
    required this.historyRepository,
    super.key,
  });

  final TariffRepository tariffRepository;
  final HistoryRepository historyRepository;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => CalculatorBloc(tariffRepository: tariffRepository)
            ..add(const CalculatorStarted()),
        ),
        BlocProvider(
          create: (_) => HistoryCubit(historyRepository)..load(),
        ),
      ],
      child: MaterialApp(
        title: S.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const StartupScreen(),
      ),
    );
  }
}
