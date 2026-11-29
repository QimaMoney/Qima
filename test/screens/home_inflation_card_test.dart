import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qima/blocs/app_blocs.dart';
import 'package:qima/blocs/money_cubit.dart';
import 'package:qima/l10n/app_localizations.dart';
import 'package:qima/models/fx_history.dart';
import 'package:qima/models/asset.dart';
import 'package:qima/models/money.dart';
import 'package:qima/models/inflation.dart';
import 'package:qima/models/money_settings.dart';
import 'package:qima/models/quote.dart';
import 'package:qima/screens/inflation_screen.dart';
import 'package:qima/screens/money/home_screen.dart';
import 'package:qima/services/local_file_store.dart';
import 'package:qima/services/preferences.dart';
import 'package:qima/services/price_repository.dart';
import 'package:qima/theme/app_theme.dart';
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

String pct(String number) => '\u2066$number%\u2069';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppBlocs blocs;
  late MoneyCubit money;
  late FakeInflationRepository inflation;

  Future<void> start(WidgetTester tester, {Set<MoneyFeature> features = const {MoneyFeature.inflation}, String currency = 'EGP', Map<String, InflationSeries>? answers}) async {
    await tester.runAsync(() async {
      LocalFileStore.overrideDirectoryForTesting(await Directory.systemTemp.createTemp('qima_home_inflation'));
      SharedPreferences.setMockInitialValues({});
      inflation = FakeInflationRepository(answers ?? {'EGY': monthlySeries(), 'SAU': monthlySeries(country: 'SAU', monthly: 0.002)});
      blocs = AppBlocs(repository: _OfflineRepository(), inflationRepository: inflation);
      final preferences = await Preferences.create();
      await blocs.settings.load(preferences);
      await blocs.zakat.load(preferences);
      money = MoneyCubit(store: blocs.sync.bookStore, baseCurrency: () => blocs.settings.state.baseCurrency, rates: () => blocs.market.state.rates);
      await money.load();
      await money.markWhatsNewSeen();
      await money.setFeatures(features);
    });
    blocs.seed(initialized: true, baseCurrency: currency, rates: FXRates(base: 'USD', rates: const {'USD': 1}, updatedAt: DateTime(2026)));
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

  testWidgets('Home shows the latest rate of the base currency\'s country, and the card opens the screen', (tester) async {
    await start(tester);
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));

    expect(find.byKey(const ValueKey('inflationCard')), findsOneWidget);
    final row = find.byKey(const ValueKey('inflationCardRow'));
    expect(find.descendant(of: row, matching: find.text(pct('26.8'))), findsOneWidget);
    expect(find.descendant(of: row, matching: find.text('Egypt · ${l10n.inflationRateTo('Sep 2026')}')), findsOneWidget);
    expect(inflation.calls, [('EGY', false)]);

    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byType(InflationScreen), findsOneWidget);
    await finish(tester);
  });

  testWidgets('the card follows the inflation country chosen in Settings', (tester) async {
    await start(tester);
    final row = find.byKey(const ValueKey('inflationCardRow'));
    expect(find.descendant(of: row, matching: find.text(pct('26.8'))), findsOneWidget);

    await tester.runAsync(() => blocs.settings.setInflationCountry('SAU'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    // 0.2% a month: 1.002 ^ 12 - 1.
    expect(find.descendant(of: row, matching: find.text(pct('2.4'))), findsOneWidget);
    expect(find.descendant(of: row, matching: find.textContaining('Saudi Arabia')), findsOneWidget);
    await finish(tester);
  });

  testWidgets('without the feature there is no card and nothing is downloaded', (tester) async {
    await start(tester, features: const {});
    expect(find.byKey(const ValueKey('inflationCard')), findsNothing);
    expect(inflation.calls, isEmpty);
    await finish(tester);
  });

  testWidgets('a card the person hid stays hidden, and comes back when they show it', (tester) async {
    await start(tester);
    await tester.runAsync(() => money.setCardHidden(HomeCard.inflation, true));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('inflationCard')), findsNothing);

    await tester.runAsync(() => money.setCardHidden(HomeCard.inflation, false));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('inflationCard')), findsOneWidget);
    await finish(tester);
  });

  testWidgets('the card keeps the person\'s order, and survives a restart of the settings', (tester) async {
    await start(tester);
    await tester.runAsync(() => money.moveCard(HomeCard.inflation, 0));
    await tester.pump(const Duration(milliseconds: 100));
    expect(money.state.settings.visibleCards.first, HomeCard.inflation);
    final saved = money.state.settings.toJson();
    expect(MoneySettings.fromJson(saved).visibleCards.first, HomeCard.inflation);
    await finish(tester);
  });

  testWidgets('with nothing for the country the card shows a dash and says why', (tester) async {
    await start(tester, answers: {'EGY': InflationSeries(country: 'EGY', fetchedAt: DateTime.now())});
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    final row = find.byKey(const ValueKey('inflationCardRow'));
    expect(find.descendant(of: row, matching: find.text('—')), findsOneWidget);
    expect(find.descendant(of: row, matching: find.text(l10n.inflationEmptyTitle('Egypt'))), findsOneWidget);
    await finish(tester);
  });

  testWidgets('a base currency with no country asks for a pick and downloads nothing', (tester) async {
    await start(tester, currency: 'XOF');
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l10n.inflationCountryNotChosen), findsOneWidget);
    expect(inflation.calls, isEmpty);
    await finish(tester);
  });
}
