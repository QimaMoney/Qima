import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qima/blocs/app_blocs.dart';
import 'package:qima/blocs/money_cubit.dart';
import 'package:qima/l10n/app_localizations.dart';
import 'package:qima/models/asset.dart';
import 'package:qima/models/book_account.dart';
import 'package:qima/models/chart_range.dart';
import 'package:qima/models/fx_history.dart';
import 'package:qima/models/inflation.dart';
import 'package:qima/models/minor_units.dart';
import 'package:qima/models/money.dart';
import 'package:qima/models/money_settings.dart';
import 'package:qima/models/quote.dart';
import 'package:qima/screens/money/home_screen.dart';
import 'package:qima/services/local_file_store.dart';
import 'package:qima/services/preferences.dart';
import 'package:qima/services/price_repository.dart';
import 'package:qima/theme/app_theme.dart';
import 'package:qima/theme/price_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/app_blocs.dart';
import '../helpers/inflation_fakes.dart';

class _OfflineRepository extends PriceRepository {
  @override
  Future<Map<String, QuoteSeries>> refreshAll(List<Instrument> instruments, {DateTime? now}) async => {};

  @override
  Future<FXHistory> backfillFXHistory(List<String> currencies, {bool force = false, DateTime? now}) async => FXHistory.empty;

  @override
  Future<Map<String, QuoteSeries>> backfillInstruments(List<Instrument> instruments, FXHistory fxHistory, {bool force = false, DateTime? now}) async => {};
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppBlocs blocs;
  late MoneyCubit money;
  late FakeInflationRepository inflation;
  late AppLocalizations en;

  setUpAll(() async => en = await AppLocalizations.delegate.load(const Locale('en')));

  /// A wallet that held 1000 since January 2024, so the line is flat at 1000
  /// in nominal terms: any slope in it is the deflation.
  Future<void> start(
    WidgetTester tester, {
    String currency = 'EGP',
    String? inflationCountry,
    Map<String, InflationSeries>? answers,
  }) async {
    await tester.runAsync(() async {
      LocalFileStore.overrideDirectoryForTesting(await Directory.systemTemp.createTemp('qima_home_real'));
      SharedPreferences.setMockInitialValues({});
      inflation = FakeInflationRepository(answers ?? {'EGY': monthlySeries()});
      blocs = AppBlocs(repository: _OfflineRepository(), inflationRepository: inflation);
      final preferences = await Preferences.create();
      await blocs.settings.load(preferences);
      await blocs.zakat.load(preferences);
      await blocs.settings.setBaseCurrency(currency);
      if (inflationCountry != null) await blocs.settings.setInflationCountry(inflationCountry);
      money = MoneyCubit(store: blocs.sync.bookStore, baseCurrency: () => blocs.settings.state.baseCurrency, rates: () => blocs.market.state.rates);
      await money.load();
      await money.markWhatsNewSeen();
      // These are about the switch alone: Home's Inflation card, on by
      // default, would ask for the figures before the switch is touched.
      await money.setFeature(MoneyFeature.inflation, false);
      await money.addAccount(
        BookAccount(id: 'wallet', name: 'Wallet', side: AccountSide.own, type: AccountType.cash, currency: currency),
        opening: MinorUnits.fromMajor(1000, currency),
        openedOn: DateTime(2024, 1, 1),
      );
    });
    blocs.seed(
      initialized: true,
      preferredPortfolioRange: ChartRange.all,
      rates: FXRates(base: 'USD', rates: {'USD': 1, currency: 1}, updatedAt: DateTime(2026)),
    );
    tester.view.physicalSize = const Size(390, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MultiBlocProvider(
      providers: [...blocs.providers, BlocProvider<MoneyCubit>.value(value: money)],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildTheme(Brightness.light),
        home: const HomeScreen(),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> finish(WidgetTester tester) => tester.runAsync(() async {
        await money.close();
        await blocs.close();
      });

  List<double> line(WidgetTester tester) =>
      [for (final p in tester.widget<PriceChartView>(find.descendant(of: find.byKey(const ValueKey('netWorthChart')), matching: find.byType(PriceChartView))).points) p.value];

  Future<void> toggle(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('realTermsSwitch')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('real terms is off to begin with, downloads nothing, and the line is the nominal one', (tester) async {
    await start(tester);
    expect(find.byKey(const ValueKey('realTermsSwitch')), findsOneWidget);
    expect(find.byKey(const ValueKey('realTermsNote')), findsNothing);
    expect(inflation.calls, isEmpty);
    expect(line(tester).every((v) => (v - 1000).abs() < 0.01), isTrue);
    await finish(tester);
  });

  testWidgets('switching it on deflates the line to today\'s purchasing power and says how far the data goes', (tester) async {
    await start(tester);
    await toggle(tester);

    expect(inflation.calls, [('EGY', false)]);
    final real = line(tester);
    // Prices rose 2% a month: January 2024 to September 2026 is 32 months.
    expect(real.first, closeTo(1000 * math.pow(1.02, 32), 0.5));
    // From the newest period on, prices are held flat: no change.
    expect(real.last, closeTo(1000, 0.01));
    expect(real.first, greaterThan(real.last));
    expect(find.text(en.realTermsDataThrough('Sep 2026')), findsOneWidget);
    expect(find.textContaining('Real terms from'), findsNothing);

    await toggle(tester);
    expect(line(tester).every((v) => (v - 1000).abs() < 0.01), isTrue);
    expect(find.byKey(const ValueKey('realTermsNote')), findsNothing);
    await finish(tester);
  });

  testWidgets('where the inflation data starts after the line does, only the covered part is deflated, and it says so', (tester) async {
    await start(tester, answers: {'EGY': monthlySeries(fromYear: 2025)});
    final nominalLength = line(tester).length;
    await toggle(tester);

    final real = tester.widget<PriceChartView>(find.descendant(of: find.byKey(const ValueKey('netWorthChart')), matching: find.byType(PriceChartView))).points;
    expect(real.length, lessThan(nominalLength));
    expect(real.first.date, DateTime(2025, 1, 1));
    expect(find.textContaining(en.realTermsFrom('Jan 2025')), findsOneWidget);
    expect(find.textContaining(en.realTermsDataThrough('Sep 2026')), findsOneWidget);
    await finish(tester);
  });

  testWidgets('with no inflation country the switch is off, with the reason', (tester) async {
    await start(tester, currency: 'XOF');
    expect(find.text(en.realTermsNoCountry), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('realTermsSwitch')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(inflation.calls, isEmpty);
    expect(line(tester).every((v) => (v - 1000).abs() < 0.01), isTrue);
    await finish(tester);
  });

  testWidgets('a country with no figures turns the switch off once that is known, with the reason', (tester) async {
    await start(tester, answers: {'EGY': InflationSeries(country: 'EGY', fetchedAt: DateTime.now())});
    await toggle(tester);

    expect(find.text(en.realTermsNoData('Egypt')), findsOneWidget);
    final chip = tester.widget<ChoiceChip>(find.descendant(of: find.byKey(const ValueKey('realTermsSwitch')), matching: find.byType(ChoiceChip)));
    expect(chip.selected, isFalse);
    expect(line(tester).every((v) => (v - 1000).abs() < 0.01), isTrue);
    await finish(tester);
  });

  testWidgets('uses the chosen country\'s inflation even when the base currency is another country\'s', (tester) async {
    // Dollars, deflated by Egypt's prices: the help says so.
    await start(tester, currency: 'USD', inflationCountry: 'EGY');
    await toggle(tester);
    expect(inflation.calls, [('EGY', false)]);
    expect(line(tester).first, greaterThan(1500));
    await finish(tester);
  });

  testWidgets('tapping the switch does not open the balance sheet', (tester) async {
    await start(tester);
    await toggle(tester);
    expect(find.text(en.realTermsDataThrough('Sep 2026')), findsOneWidget);
    expect(find.byType(HomeScreen), findsOneWidget);
    await finish(tester);
  });
}
