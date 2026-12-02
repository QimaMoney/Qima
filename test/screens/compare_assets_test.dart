import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qima/blocs/app_blocs.dart';
import 'package:qima/l10n/app_localizations.dart';
import 'package:qima/models/asset.dart';
import 'package:qima/models/chart_range.dart';
import 'package:qima/models/fx_history.dart';
import 'package:qima/models/instrument_catalog.dart';
import 'package:qima/models/money.dart';
import 'package:qima/models/quote.dart';
import 'package:qima/models/watch_card.dart';
import 'package:qima/screens/instrument_detail_screen.dart';
import 'package:qima/theme/app_theme.dart';

import '../helpers/app_blocs.dart';
import '../helpers/money_provider.dart';

/// Text containing [s] once the direction isolates around figures are gone.
Finder _text(String s) => find.byWidgetPredicate(
      (w) => w is Text && (w.data ?? '').replaceAll(RegExp('[\u2066-\u2069]'), '').contains(s),
    );

/// Comparing a price with other assets from the asset screen: any asset can
/// be picked, up to three at once, and each can be taken away on its own.
void main() {
  final gold = InstrumentCatalog.instrument('metal.XAU')!;
  final silver = InstrumentCatalog.instrument('metal.XAG')!;
  final btc = InstrumentCatalog.instrument('crypto.BTC')!;
  final platinum = InstrumentCatalog.instrument('metal.XPT')!;

  // One moment for every series, as one refresh would stamp them.
  final now = DateTime.now();

  /// Prices 40 and 20 days ago and now, so a month's chart needs no download.
  QuoteSeries series(Instrument instrument, List<double> prices) {
    return QuoteSeries(instrumentID: instrument.id, quotes: [
      Quote(instrumentID: instrument.id, timestamp: now.subtract(const Duration(days: 40)), canonicalUSD: prices[0]),
      Quote(instrumentID: instrument.id, timestamp: now.subtract(const Duration(days: 20)), canonicalUSD: prices[1]),
      Quote(instrumentID: instrument.id, timestamp: now, canonicalUSD: prices[2]),
    ]);
  }

  Future<void> pumpDetail(WidgetTester tester) async {
    // Tall enough that the chart and the row under it are built.
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final blocs = AppBlocs();
    blocs.seed(
      initialized: true,
      cards: [
        WatchCard(id: 'c1', instrumentID: gold.id, currency: 'USD', unit: PriceUnit.troyOunce),
        WatchCard(id: 'c2', instrumentID: silver.id, currency: 'USD', unit: PriceUnit.troyOunce),
        WatchCard(id: 'c3', instrumentID: btc.id, currency: 'USD', unit: PriceUnit.each),
      ],
      seriesByID: {
        gold.id: series(gold, [1800, 1900, 2000]),
        silver.id: series(silver, [18, 20, 25]),
        btc.id: series(btc, [70000, 60000, 54000]),
        platinum.id: series(platinum, [900, 1000, 1000]),
      },
      rates: FXRates(base: 'USD', rates: const {'USD': 1}, updatedAt: now),
      fxHistory: FXHistory.empty,
      baseCurrency: 'USD',
      preferredChartRange: ChartRange.month1,
    );
    await tester.pumpWidget(MultiBlocProvider(
      providers: [...blocs.providers, testMoneyProvider(blocs)],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildTheme(Brightness.light),
        home: InstrumentDetailScreen(card: WatchCard(id: 'c1', instrumentID: gold.id, currency: 'USD', unit: PriceUnit.troyOunce)),
      ),
    ));
    await tester.pump();
  }

  Future<void> openPicker(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('compareAdd')));
    await tester.pumpAndSettle();
  }

  Future<void> pick(WidgetTester tester, String name) async {
    await openPicker(tester);
    await tester.tap(find.widgetWithText(ListTile, name));
    await tester.pumpAndSettle();
  }

  testWidgets('the picker leads with the yardsticks, then what the person watches', (tester) async {
    await pumpDetail(tester);
    await openPicker(tester);

    expect(find.text('SUGGESTED'), findsOneWidget);
    expect(find.text('YOUR ASSETS'), findsOneWidget);
    // Gold is the chart itself, and the dollar never moves in dollars.
    expect(find.widgetWithText(ListTile, 'Gold'), findsNothing);
    expect(find.widgetWithText(ListTile, 'US Dollar'), findsNothing);
    final sp500 = tester.getTopLeft(find.widgetWithText(ListTile, 'S&P 500').first);
    final yours = tester.getTopLeft(find.text('YOUR ASSETS'));
    final silverRow = tester.getTopLeft(find.widgetWithText(ListTile, 'Silver'));
    expect(sp500.dy, lessThan(yours.dy));
    expect(yours.dy, lessThan(silverRow.dy));
  });

  testWidgets('searching the picker finds an asset that is not on the watchlist', (tester) async {
    await pumpDetail(tester);
    await openPicker(tester);
    await tester.enterText(find.byType(TextField), 'plat');
    await tester.pump();
    expect(find.text('SUGGESTED'), findsNothing);
    await tester.tap(find.widgetWithText(ListTile, 'Platinum'));
    await tester.pumpAndSettle();
    // 1000 against 1000 over the month the chart shows.
    expect(_text('Platinum +0%'), findsOneWidget);
  });

  testWidgets('a picked asset shows its change over the range and is not offered twice', (tester) async {
    await pumpDetail(tester);
    await pick(tester, 'Silver');
    // 25 against 20, where the month's chart starts.
    expect(_text('Silver +25%'), findsOneWidget);

    await openPicker(tester);
    expect(find.widgetWithText(ListTile, 'Silver'), findsNothing);
  });

  testWidgets('three assets can be compared at once, and each removed on its own', (tester) async {
    await pumpDetail(tester);
    await pick(tester, 'Silver');
    await pick(tester, 'Bitcoin');
    expect(find.byKey(const ValueKey('compareAdd')), findsOneWidget);
    await pick(tester, 'Platinum');

    expect(_text('Silver +25%'), findsOneWidget);
    expect(_text('Bitcoin -10%'), findsOneWidget);
    expect(_text('Platinum +0%'), findsOneWidget);
    expect(find.byKey(const ValueKey('compareAdd')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('compare-1')));
    await tester.pump();
    expect(_text('Bitcoin'), findsNothing);
    expect(_text('Silver +25%'), findsOneWidget);
    expect(_text('Platinum +0%'), findsOneWidget);
    expect(find.byKey(const ValueKey('compareAdd')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
