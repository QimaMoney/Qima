import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qima/blocs/app_blocs.dart';
import 'package:qima/l10n/app_localizations.dart';
import 'package:qima/models/inflation.dart';
import 'package:qima/screens/inflation_screen.dart';
import 'package:qima/services/inflation_repository.dart';
import 'package:qima/services/preferences.dart';
import 'package:qima/theme/app_theme.dart';
import 'package:qima/theme/inflation_labels.dart';
import 'package:qima/theme/price_chart.dart';
import 'package:qima/widgets/period_bars.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/app_blocs.dart';
import '../helpers/inflation_fakes.dart';
import '../helpers/money_provider.dart';

/// A percentage as the app writes it: isolated left to right.
String pct(String number) => '\u2066$number%\u2069';

void main() {
  late AppLocalizations en;

  setUpAll(() async {
    en = await AppLocalizations.delegate.load(const Locale('en'));
  });

  Future<AppBlocs> blocsWith(InflationRepository repository, {String currency = 'EGP'}) async {
    SharedPreferences.setMockInitialValues({});
    final blocs = AppBlocs(inflationRepository: repository);
    await blocs.settings.load(await Preferences.create());
    blocs.seed(initialized: true, baseCurrency: currency);
    return blocs;
  }

  Widget harness(AppBlocs blocs, {Locale locale = const Locale('en'), Brightness brightness = Brightness.dark}) => MultiBlocProvider(
        providers: [...blocs.providers, testMoneyProvider(blocs)],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildTheme(brightness),
          home: const InflationScreen(),
        ),
      );

  void size(WidgetTester tester, [Size s = const Size(400, 1600)]) {
    tester.view.physicalSize = s;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('shows a spinner while the figures load, then the latest rate with its period and age', (tester) async {
    size(tester);
    final gate = Completer<void>();
    final repository = FakeInflationRepository({'EGY': monthlySeries()})..gate = gate;
    final blocs = await blocsWith(repository);
    await tester.pumpWidget(harness(blocs));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text(pct('26.8')), findsWidgets);
    expect(tester.widget<Text>(find.byKey(const ValueKey('inflationLatestRate'))).data, pct('26.8'));
    // Named as what it is: a yearly rate, this month against the same one a year before.
    expect(find.text(en.inflationAnnualRateVs('Sep 2026', 'Sep 2025')), findsOneWidget);
    // Sep 2026 ended on 1 Oct 2026: two months or so before this test's clock.
    expect(find.byKey(const ValueKey('inflationAge')), findsOneWidget);
    expect(repository.calls, [('EGY', false)]);
  });

  testWidgets('lists every period with its rate and its change from the one before', (tester) async {
    size(tester);
    final blocs = await blocsWith(FakeInflationRepository({'EGY': monthlySeries()}));
    await tester.pumpWidget(harness(blocs));
    await tester.pumpAndSettle();

    final row = find.byKey(const ValueKey('inflationRow.2026-M09'));
    await tester.scrollUntilVisible(row, 300);
    expect(find.descendant(of: row, matching: find.text('Sep 2026')), findsOneWidget);
    expect(find.descendant(of: row, matching: find.text(pct('26.8'))), findsOneWidget);
    // 2% a month.
    expect(find.descendant(of: row, matching: find.text(en.inflationChangeFrom('+${pct('2')}', 'Aug 2026'))), findsOneWidget);
  });

  testWidgets('offers only the frequencies the country has, and switches the list', (tester) async {
    size(tester);
    final monthly = monthlySeries();
    // Years the index reaches are also yearly figures; add quarterly levels.
    final series = InflationSeries(
      country: 'EGY',
      index: {
        ...monthly.index,
        for (var year = 2023; year <= 2026; year++)
          for (var q = 1; q <= 4; q++) InflationPeriod.quarter(year, q): 100.0 * (1 + 0.06) * (year * 4 + q - 8092),
      },
      fetchedAt: DateTime.now(),
    );
    final blocs = await blocsWith(FakeInflationRepository({'EGY': series}));
    await tester.pumpWidget(harness(blocs));
    await tester.pumpAndSettle();

    final switcher = find.byKey(const ValueKey('inflationFrequency'));
    expect(switcher, findsOneWidget);
    expect(find.descendant(of: switcher, matching: find.text(en.inflationMonthly)), findsOneWidget);
    expect(find.descendant(of: switcher, matching: find.text(en.inflationQuarterly)), findsOneWidget);
    // No yearly index: yearly figures need two years of rates, not here.
    await tester.tap(find.descendant(of: switcher, matching: find.text(en.inflationQuarterly)));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const ValueKey('inflationRow.2026-Q3')), 300);
    expect(find.byKey(const ValueKey('inflationRow.2026-M09')), findsNothing);
  });

  group('a year no source has a figure for', () {
    // Made-up levels: 2025 has no October, so no yearly level and no rate.
    InflationSeries gapped() => InflationSeries(
          country: 'EGY',
          index: {
            const InflationPeriod.year(2023): 100,
            const InflationPeriod.year(2024): 104,
            for (var m = 1; m <= 12; m++) InflationPeriod.month(2024, m): 100.0 + m,
            for (var m = 1; m <= 12; m++)
              if (m != 10) InflationPeriod.month(2025, m): (100.0 + m) * 1.03,
            for (var m = 1; m <= 9; m++) InflationPeriod.month(2026, m): (100.0 + m) * 1.03 * 1.05,
          },
          fetchedAt: DateTime.now(),
        );

    for (final locale in const [Locale('en'), Locale('ar'), Locale('es'), Locale('fr')]) {
      testWidgets('is shown worked out from its months, marked as such (${locale.languageCode})', (tester) async {
        size(tester, const Size(360, 2400));
        final l10n = await AppLocalizations.delegate.load(locale);
        final blocs = await blocsWith(FakeInflationRepository({'EGY': gapped()}));
        await tester.pumpWidget(harness(blocs, locale: locale));
        await tester.pumpAndSettle();
        await tester.tap(find.descendant(of: find.byKey(const ValueKey('inflationFrequency')), matching: find.text(l10n.inflationYearly)));
        await tester.pumpAndSettle();

        // The headline stays the newest published year, with the estimate under it.
        expect(tester.widget<Text>(find.byKey(const ValueKey('inflationLatestRate'))).data, pct('4'));
        expect(tester.widget<Text>(find.byKey(const ValueKey('inflationEstimateLine'))).data, contains('2025'));
        final bars = tester.widget<PeriodBars>(find.byKey(const ValueKey('inflationBars'))).bars;
        expect([for (final b in bars) b.estimated], [false, true, false]);
        expect(bars[1].value, closeTo(3, 1e-9));
        expect(bars[1].figure((v) => '$v%'), startsWith('≈'));
        expect(bars[2].partial, isTrue);
        final legend = tester.widget<Text>(find.byKey(const ValueKey('inflationEstimateLegend.2025'))).data!;
        expect(legend, contains('11'));
        expect(legend, contains('2025'));
        final row = find.byKey(const ValueKey('inflationRow.2025'));
        await tester.scrollUntilVisible(row, 300);
        expect(find.descendant(of: row, matching: find.textContaining('≈')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  testWidgets('a country with one frequency has no switch', (tester) async {
    size(tester);
    final yearly = InflationSeries(country: 'EGY', annualRates: const {2023: 0.2, 2024: 0.3, 2025: 0.1}, fetchedAt: DateTime.now());
    final blocs = await blocsWith(FakeInflationRepository({'EGY': yearly}));
    await tester.pumpWidget(harness(blocs));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('inflationFrequency')), findsNothing);
    expect(tester.widget<Text>(find.byKey(const ValueKey('inflationLatestRate'))).data, pct('10'));
    expect(find.text(en.inflationRateYear('2025')), findsOneWidget);
  });

  testWidgets('says how much prices rose between two periods, and changes with the pickers', (tester) async {
    size(tester);
    final blocs = await blocsWith(FakeInflationRepository({'EGY': monthlySeries()}));
    await tester.pumpWidget(harness(blocs));
    await tester.pumpAndSettle();

    // Default: from a year before the latest period, to the latest one.
    final sentence = find.byKey(const ValueKey('inflationBetween'));
    await tester.scrollUntilVisible(sentence, 300);
    // Leaves the pickers clear of the app bar.
    await tester.drag(find.byType(ListView).first, const Offset(0, 250));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(sentence).data, en.inflationRoseSince(pct('26.8'), 'Sep 2025'));

    // The start follows the end, a year before it, until it is picked.
    await tester.tap(find.byKey(const ValueKey('inflationToPicker')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sep 2025').last);
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(sentence).data, en.inflationRoseBetween(pct('26.8'), 'Sep 2024', 'Sep 2025'));

    // An end that is not after the start is no comparison.
    await tester.tap(find.byKey(const ValueKey('inflationFromPicker')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sep 2023').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('inflationToPicker')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sep 2023').last);
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(sentence).data, en.inflationPickEarlier);
  });

  testWidgets('years with no index chain their rates and say so', (tester) async {
    size(tester);
    final yearly = InflationSeries(country: 'EGY', annualRates: const {2023: 0.2, 2024: 0.1, 2025: 0.1}, fetchedAt: DateTime.now());
    final blocs = await blocsWith(FakeInflationRepository({'EGY': yearly}));
    await tester.pumpWidget(harness(blocs));
    await tester.pumpAndSettle();

    final sentence = find.byKey(const ValueKey('inflationBetween'));
    await tester.scrollUntilVisible(sentence, 300);
    // From 2024 to 2025: one year at 10%.
    expect(tester.widget<Text>(sentence).data, en.inflationRoseSince(pct('10'), '2024'));
    expect(find.text(en.inflationChained), findsOneWidget);
  });

  testWidgets('draws the rate history with the app\'s chart and its range control', (tester) async {
    size(tester);
    final blocs = await blocsWith(FakeInflationRepository({'EGY': monthlySeries()}));
    await tester.pumpWidget(harness(blocs));
    await tester.pumpAndSettle();

    expect(find.byType(PriceChartView), findsOneWidget);
    final chart = tester.widget<PriceChartView>(find.byType(PriceChartView));
    expect(chart.showsRelativeChange, isFalse);
    expect(chart.points.every((p) => (p.value - 26.8).abs() < 0.05), isTrue);
    final before = chart.points.length;
    // 1Y shows fewer points than the 5Y it opens on.
    await tester.tap(find.text('1Y'));
    await tester.pumpAndSettle();
    expect(tester.widget<PriceChartView>(find.byType(PriceChartView)).points.length, lessThan(before));
  });

  testWidgets('a country the sources have nothing for says so', (tester) async {
    size(tester);
    final blocs = await blocsWith(FakeInflationRepository());
    await tester.pumpWidget(harness(blocs));
    await tester.pumpAndSettle();

    expect(find.text(en.inflationEmptyTitle('Egypt')), findsOneWidget);
    expect(find.text(en.inflationEmptyMessage), findsOneWidget);
    expect(find.byType(PriceChartView), findsNothing);
  });

  testWidgets('with nothing saved and no answer it offers a retry, and the retry asks again', (tester) async {
    size(tester);
    final repository = _Failing();
    final blocs = await blocsWith(repository);
    await tester.pumpWidget(harness(blocs));
    await tester.pumpAndSettle();

    expect(find.text(en.inflationErrorTitle), findsOneWidget);
    repository.up = true;
    await tester.tap(find.text(en.inflationRetry));
    await tester.pumpAndSettle();
    expect(find.text(en.inflationErrorTitle), findsNothing);
    expect(tester.widget<Text>(find.byKey(const ValueKey('inflationLatestRate'))).data, pct('26.8'));
    expect(repository.calls.last, ('EGY', true));
  });

  testWidgets('offline, the saved figures stay, with the date they were saved', (tester) async {
    size(tester);
    final saved = monthlySeries(fetchedAt: DateTime.now().subtract(const Duration(days: 9)));
    final blocs = await blocsWith(FakeInflationRepository({'EGY': saved}));
    await tester.pumpWidget(harness(blocs));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('inflationOffline')), findsOneWidget);
    expect(find.textContaining('Can’t reach the data sources'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const ValueKey('inflationLatestRate'))).data, pct('26.8'));
  });

  testWidgets('a base currency with no country offers the picker instead of a guess', (tester) async {
    size(tester);
    final repository = FakeInflationRepository();
    final blocs = await blocsWith(repository, currency: 'XOF');
    await tester.pumpWidget(harness(blocs));
    await tester.pumpAndSettle();

    expect(find.text(en.inflationNoCountryMessage), findsOneWidget);
    expect(repository.calls, isEmpty);
  });

  testWidgets('changing the country loads that country\'s figures', (tester) async {
    size(tester);
    final repository = FakeInflationRepository({
      'EGY': monthlySeries(),
      'DEU': monthlySeries(country: 'DEU', monthly: 0.001),
    });
    final blocs = await blocsWith(repository);
    await tester.pumpWidget(harness(blocs));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const ValueKey('inflationLatestRate'))).data, pct('26.8'));

    await blocs.settings.setInflationCountry('DEU');
    await tester.pumpAndSettle();
    // 0.1% a month: 1.001 ^ 12 - 1.
    expect(tester.widget<Text>(find.byKey(const ValueKey('inflationLatestRate'))).data, pct('1.2'));
    expect(repository.calls.map((c) => c.$1), ['EGY', 'DEU']);
  });

  testWidgets('credits the IMF and the World Bank, and the credits open from the source line', (tester) async {
    size(tester);
    final blocs = await blocsWith(FakeInflationRepository({'EGY': monthlySeries()}));
    await tester.pumpWidget(harness(blocs));
    await tester.pumpAndSettle();

    expect(find.text(en.inflationSourceLine), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('inflationSource')));
    await tester.pumpAndSettle();
    expect(find.text(en.inflationCreditsImf), findsOneWidget);
    expect(find.text(en.inflationCreditsWorldBank), findsOneWidget);
    expect(find.textContaining('CC BY 4.0'), findsOneWidget);
    expect(find.text(en.inflationCreditsChanges), findsOneWidget);
    expect(find.text(en.inflationCreditsNoEndorsement), findsOneWidget);
  });

  testWidgets('has a help button with the inflation topic', (tester) async {
    size(tester);
    final blocs = await blocsWith(FakeInflationRepository({'EGY': monthlySeries()}));
    await tester.pumpWidget(harness(blocs));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.help_outline));
    await tester.pumpAndSettle();
    expect(find.text(en.helpInflationSummary), findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    for (final locale in const [Locale('en'), Locale('ar'), Locale('es'), Locale('fr')]) {
      testWidgets('lays out without overflow in $locale, ${brightness.name}, on a narrow phone', (tester) async {
        size(tester, const Size(320, 700));
        final blocs = await blocsWith(FakeInflationRepository({'EGY': monthlySeries()}));
        await tester.pumpWidget(harness(blocs, locale: locale, brightness: brightness));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(find.byKey(const ValueKey('inflationRow.2026-M09')), 400);
        expect(tester.takeException(), isNull);
        expect(Directionality.of(tester.element(find.byType(InflationScreen))), locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr);
      });
    }
  }

  test('a figure\'s age counts whole 30-day months from the end of its period', () {
    const september = InflationPeriod.month(2026, 9);
    expect(inflationAgeInMonths(september, DateTime(2026, 10, 15)), 0);
    expect(inflationAgeInMonths(september, DateTime(2026, 11, 29)), 1);
    expect(inflationAgeInMonths(september, DateTime(2027, 1, 1)), 3);
    expect(inflationAgeInMonths(september, DateTime(2026, 9, 30)), 0, reason: 'a period still under way is not old');
    expect(inflationAgeInMonths(const InflationPeriod.year(2025), DateTime(2026, 11, 29)), 11);
  });

  group('the year under way and the bars', () {
    // Months through Sep 2026 at 2% a month, and yearly rates up to 2025.
    InflationSeries both() => monthlySeries(annualRates: const {2023: 0.2, 2024: 0.3, 2025: 0.1});

    testWidgets('the big rate says how far this year has come, on every tab', (tester) async {
      size(tester);
      final blocs = await blocsWith(FakeInflationRepository({'EGY': both()}));
      await tester.pumpWidget(harness(blocs));
      await tester.pumpAndSettle();

      // Nine months at 2%: 1.02 ^ 9 - 1 = 19.5%.
      final line = en.inflationYtdLine('2026', 'Jan 2026', 'Sep 2026', '+${pct('19.5')}');
      expect(tester.widget<Text>(find.byKey(const ValueKey('inflationYtd'))).data, line);
      // Months are a line; nothing is drawn as bars.
      expect(find.byType(PeriodBars), findsNothing);
      expect(find.byType(PriceChartView), findsOneWidget);
    });

    testWidgets('years are bars, with this year so far as a lighter last bar and the first row', (tester) async {
      size(tester);
      final blocs = await blocsWith(FakeInflationRepository({'EGY': both()}));
      await tester.pumpWidget(harness(blocs));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byKey(const ValueKey('inflationFrequency')), matching: find.text(en.inflationYearly)));
      await tester.pumpAndSettle();

      expect(find.text(en.inflationRateYear('2025')), findsOneWidget);
      // A year's figure is not "11 months old": it is the last full year.
      expect(tester.widget<Text>(find.byKey(const ValueKey('inflationAge'))).data, en.inflationLatestFullYear);
      expect(tester.widget<Text>(find.byKey(const ValueKey('inflationYtd'))).data, isNotNull);

      final bars = tester.widget<PeriodBars>(find.byType(PeriodBars)).bars;
      expect([for (final b in bars) b.label], ['2023', '2024', '2025', en.inflationYtdRow('2026')]);
      expect([for (final b in bars) b.partial], [false, false, false, true]);
      expect(bars.last.value, closeTo(19.5, 0.05));
      expect(find.byType(PriceChartView), findsNothing);
      expect(tester.widget<Text>(find.byKey(const ValueKey('inflationYtdLegend'))).data, en.inflationYtdLegend('2026', 'Jan 2026', 'Sep 2026'));

      // A tap names the bar under it: the second of four is 2024.
      final box = tester.getRect(find.byKey(const ValueKey('inflationBars')));
      await tester.tapAt(Offset(box.left + box.width * 0.375, box.center.dy));
      await tester.pump();
      expect(tester.widget<Text>(find.byKey(const ValueKey('periodBarsPicked'))).data, '2024  ${pct('30')}');

      final row = find.byKey(const ValueKey('inflationYtdRow'));
      await tester.scrollUntilVisible(row, 300);
      expect(find.descendant(of: row, matching: find.text(en.inflationYtdRow('2026'))), findsOneWidget);
      expect(find.descendant(of: row, matching: find.text(en.inflationYtdSpan('Jan 2026', 'Sep 2026'))), findsOneWidget);
      expect(tester.getTopLeft(row).dy, lessThan(tester.getTopLeft(find.byKey(const ValueKey('inflationRow.2025'))).dy));
    });

    testWidgets('a year that has its own figure has no "so far"', (tester) async {
      size(tester);
      final done = monthlySeries(annualRates: const {2024: 0.3, 2025: 0.1, 2026: 0.2});
      final blocs = await blocsWith(FakeInflationRepository({'EGY': done}));
      await tester.pumpWidget(harness(blocs));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('inflationYtd')), findsNothing);
    });

    testWidgets('the bars and the new lines fit in Arabic on a narrow phone', (tester) async {
      size(tester, const Size(320, 1600));
      final blocs = await blocsWith(FakeInflationRepository({'EGY': both()}));
      await tester.pumpWidget(harness(blocs, locale: const Locale('ar')));
      await tester.pumpAndSettle();
      final ar = await AppLocalizations.delegate.load(const Locale('ar'));
      await tester.tap(find.descendant(of: find.byKey(const ValueKey('inflationFrequency')), matching: find.text(ar.inflationYearly)));
      await tester.pumpAndSettle();
      expect(find.byType(PeriodBars), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

/// Neither source answers until [up].
class _Failing extends FakeInflationRepository {
  bool up = false;

  @override
  Future<InflationSeries> series(String country, {bool refresh = false}) async {
    if (up) return super.series(country, refresh: refresh).then((_) => monthlySeries(country: country));
    calls.add((country, refresh));
    return InflationSeries(country: country, fetchedAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true));
  }
}
