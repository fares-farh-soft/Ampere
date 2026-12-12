import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:Ampere/core/l10n/strings.dart';
import 'package:Ampere/core/utils/responsive.dart';
import 'package:Ampere/features/bill/presentation/bloc/calculator_bloc.dart';
import 'package:Ampere/features/history/data/history_repository.dart';
import 'package:Ampere/features/history/domain/history_entry.dart';
import 'package:Ampere/features/history/presentation/cubit/history_cubit.dart';
import 'package:Ampere/features/home/home_page.dart';
import 'package:Ampere/features/startup/presentation/startup_screen.dart';

import 'support/test_tariff.dart';

class _FakeHistoryRepository implements HistoryRepository {
  final List<HistoryEntry> _entries = const [
    HistoryEntry(year: 2026, month: 1, kwh: 150, totalPiasters: 12000),
    HistoryEntry(year: 2026, month: 2, kwh: 260, totalPiasters: 28000),
  ];

  @override
  Future<List<HistoryEntry>> load() async => _entries;

  @override
  Future<List<HistoryEntry>> save(HistoryEntry entry) async => _entries;

  @override
  Future<List<HistoryEntry>> delete(String id) async => _entries;
}

Widget _wrapWithProviders(Widget child, Size size) {
  return MediaQuery(
    data: MediaQueryData(size: size),
    child: MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              CalculatorBloc(tariffRepository: FakeTariffRepository())
                ..add(const CalculatorStarted()),
        ),
        BlocProvider(
          create: (_) => HistoryCubit(_FakeHistoryRepository())..load(),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: child,
      ),
    ),
  );
}

void main() {
  group('Responsive breakpoints', () {
    test('classifies compact, medium, and expanded widths', () {
      expect(Responsive.sizeClassForWidth(320), ScreenSizeClass.compact);
      expect(Responsive.sizeClassForWidth(599), ScreenSizeClass.compact);
      expect(Responsive.sizeClassForWidth(600), ScreenSizeClass.medium);
      expect(Responsive.sizeClassForWidth(839), ScreenSizeClass.medium);
      expect(Responsive.sizeClassForWidth(840), ScreenSizeClass.expanded);
      expect(Responsive.sizeClassForWidth(1280), ScreenSizeClass.expanded);
    });
  });

  group('StartupScreen', () {
    testWidgets('shows branding and transitions to home after duration',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: StartupScreen(
            duration: const Duration(milliseconds: 500),
            homeBuilder: (_) => const Scaffold(body: Text('HOME_READY')),
          ),
        ),
      );

      expect(find.text(S.appName), findsOneWidget);
      expect(find.text(S.appTagline), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 550));
      await tester.pumpAndSettle();

      expect(find.text('HOME_READY'), findsOneWidget);
    });

    testWidgets('allows tapping to skip immediately', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: StartupScreen(
            duration: const Duration(seconds: 5),
            homeBuilder: (_) => const Scaffold(body: Text('HOME_SKIPPED')),
          ),
        ),
      );

      await tester.tap(find.byType(StartupScreen));
      await tester.pumpAndSettle();

      expect(find.text('HOME_SKIPPED'), findsOneWidget);
    });
  });

  group('Adaptive HomePage layouts', () {
    testWidgets('uses NavigationBar on compact phone sizes', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _wrapWithProviders(const HomePage(), const Size(360, 780)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      await tester.tap(find.text(S.navHistory));
      await tester.pumpAndSettle();
      expect(find.text(S.historyTitle), findsOneWidget);

      await tester.tap(find.text(S.navAbout));
      await tester.pumpAndSettle();
      expect(find.text(S.aboutTitle), findsOneWidget);
    });

    testWidgets('uses NavigationRail on tablet sizes', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1024, 768));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _wrapWithProviders(const HomePage(), const Size(1024, 768)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      await tester.tap(find.text(S.navHistory));
      await tester.pumpAndSettle();
      expect(find.text(S.historyTitle), findsOneWidget);

      await tester.tap(find.text(S.navAbout));
      await tester.pumpAndSettle();
      expect(find.text(S.aboutTitle), findsOneWidget);
    });
  });
}
